// SPDX-License-Identifier: MIT
/*
 * enc_stream — lean zero-copy single-stream encoder client for the GXL
 * HCodec port (P85: productize the measured 85.3 fps flat-content floor).
 *
 * Zero-copy design (no ffmpeg, no memcpy):
 *   - 5 DMA buffers are allocated on the encoder OUTPUT queue (MMAP),
 *     filled in place and exported with VIDIOC_EXPBUF.
 *   - OUTPUT queue (memory MMAP): buffers 0..1 are the recycled source
 *     ring — re-queued in place after each encode, never copied.
 *   - CAPTURE queue (memory DMABUF): IMPORTS buffers 2..4 via
 *     VIDIOC_QBUF plane fd — the bitstream lands directly in buffers a
 *     downstream consumer (decoder/recorder) can take over the same
 *     dma-buf with zero copies. Disjoint source/dest buffers avoid any
 *     aliasing between the NV12 source and the H264 output.
 *   - DQBUF is busy-polled (O_NONBLOCK spin) — no poll()/wakeup latency.
 *   - content modes: flat (screen-like gray), screen (gray + solid
 *     "windows"), noise (per-pixel LCG — worst case for ME).
 *
 * usage: enc_stream W H NFRAMES flat|screen|noise [dump.h264]
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <errno.h>
#include <time.h>
#include <unistd.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <linux/videodev2.h>

#define CK(expr) do { int _r = (expr); if (_r < 0) { \
	perror(#expr); exit(1); } } while (0)

#define NOUT 16
#define NCAP 3
#define NSRC (NOUT + NCAP)
#define SPIN_TIMEOUT_S 10.0

static double now_s(void)
{
	struct timespec ts;

	clock_gettime(CLOCK_MONOTONIC, &ts);
	return ts.tv_sec + ts.tv_nsec / 1e9;
}

static int cmp_d(const void *a, const void *b)
{
	double x = *(const double *)a, y = *(const double *)b;

	return (x > y) - (x < y);
}

static void xio(int fd, unsigned long req, void *arg)
{
	CK(ioctl(fd, req, arg));
}

/* MMAP + EXPBUF a queue */
static void mmap_export(int fd, int type, int first, int count, int *fds,
			size_t *lens, void **maps)
{
	struct v4l2_requestbuffers reqb;
	struct v4l2_exportbuffer exp;
	struct v4l2_buffer buf;
	struct v4l2_plane pl;
	int i;

	memset(&reqb, 0, sizeof(reqb));
	reqb.type = type;
	reqb.memory = V4L2_MEMORY_MMAP;
	reqb.count = count;
	xio(fd, VIDIOC_REQBUFS, &reqb);
	if ((int)reqb.count < count) {
		fprintf(stderr, "REQBUFS gave %u, wanted %d\n",
			reqb.count, count);
		exit(1);
	}
	for (i = 0; i < count; i++) {
		memset(&buf, 0, sizeof(buf));
		memset(&pl, 0, sizeof(pl));
		buf.type = type;
		buf.memory = V4L2_MEMORY_MMAP;
		buf.index = i;
		buf.m.planes = &pl;
		buf.length = 1;
		xio(fd, VIDIOC_QUERYBUF, &buf);
		lens[first + i] = pl.length;
		maps[first + i] = mmap(NULL, pl.length, PROT_READ | PROT_WRITE,
				       MAP_SHARED, fd, pl.m.mem_offset);
		if (maps[first + i] == MAP_FAILED) {
			perror("mmap");
			exit(1);
		}
		memset(&exp, 0, sizeof(exp));
		exp.type = type;
		exp.index = i;
		exp.plane = 0;
		exp.flags = O_CLOEXEC;
		xio(fd, VIDIOC_EXPBUF, &exp);
		fds[first + i] = exp.fd;
	}
}

static void qbuf_dma(int fd, int type, int index, int dmafd, size_t bytesused)
{
	struct v4l2_buffer buf;
	struct v4l2_plane pl;

	memset(&buf, 0, sizeof(buf));
	memset(&pl, 0, sizeof(pl));
	buf.type = type;
	buf.memory = V4L2_MEMORY_DMABUF;
	buf.index = index;
	buf.m.planes = &pl;
	buf.length = 1;
	pl.m.fd = dmafd;
	pl.bytesused = bytesused;
	CK(ioctl(fd, VIDIOC_QBUF, &buf));
}

static void qbuf_mmap(int fd, int type, int index, size_t bytesused)
{
	struct v4l2_buffer buf;
	struct v4l2_plane pl;

	memset(&buf, 0, sizeof(buf));
	memset(&pl, 0, sizeof(pl));
	buf.type = type;
	buf.memory = V4L2_MEMORY_MMAP;
	buf.index = index;
	buf.m.planes = &pl;
	buf.length = 1;
	pl.bytesused = bytesused;
	CK(ioctl(fd, VIDIOC_QBUF, &buf));
}

/* DQBUF busy-poll; returns spin iterations */
static long dqbuf_spin(int fd, int type, int memory,
		       struct v4l2_buffer *buf, struct v4l2_plane *pl)
{
	double t0 = now_s();
	long spins = 0;

	memset(buf, 0, sizeof(*buf));
	memset(pl, 0, sizeof(*pl));
	buf->type = type;
	buf->memory = memory;
	buf->m.planes = pl;
	buf->length = 1;
	while (ioctl(fd, VIDIOC_DQBUF, buf) < 0) {
		if (errno != EAGAIN) {
			perror("DQBUF");
			exit(1);
		}
		if (++spins > 10 && now_s() - t0 > SPIN_TIMEOUT_S) {
			fprintf(stderr, "DQBUF spin timeout\n");
			exit(1);
		}
	}
	return spins;
}

static void fill_content(void *p, size_t len, int w, int h, int mode)
{
	unsigned char *d = p;
	size_t ysz = (size_t)w * h;
	size_t i;

	switch (mode) {
	case -1: /* file: already filled by reader */
		break;
	case 0: /* flat */
		memset(d, 0x80, len);
		break;
	case 1: { /* screen-like: gray + solid "windows" */
		int y;

		memset(d, 0x80, len);
		for (y = 40; y < 360 && y < h; y++)
			memset(d + (size_t)y * w + 60, 0x20, 520);
		for (y = 420; y < 700 && y < h; y++)
			memset(d + (size_t)y * w + 900, 0xE0, 400);
		for (y = 760; y < 1000 && y < h; y++)
			memset(d + (size_t)y * w + 200, 0x60, 700);
		break;
	}
	default: /* noise: LCG over luma, neutral chroma */
	{
		unsigned int s = 12345u;

		for (i = 0; i < ysz; i++) {
			s = s * 1103515245u + 12345u;
			d[i] = (unsigned char)(s >> 16);
		}
		memset(d + ysz, 0x80, len - ysz);
		break;
	}
	}
}

int main(int argc, char **argv)
{
	int fd, i, w, h, nframes, mode, dump = (argc > 5);
	struct v4l2_format fmt;
	struct v4l2_requestbuffers reqb;
	struct v4l2_buffer buf;
	struct v4l2_plane pl;
	struct v4l2_streamparm sp;
	int src_fd[NSRC];
	size_t src_len[NSRC];
	void *src_map[NSRC];
	size_t frame_sz, cap_szimg, file_fsz = 0;
	int ffd = -1;
	long fnext = 0;
	double *dt;
	long spin_cap = 0, spin_out = 0;
	int dfd = 1;

	if (argc < 5 || sscanf(argv[1], "%d", &w) != 1 ||
	    sscanf(argv[2], "%d", &h) != 1 ||
	    sscanf(argv[3], "%d", &nframes) != 1 || nframes < 10) {
		fprintf(stderr, "usage: %s W H NFRAMES flat|screen|noise [dump.h264]\n",
			argv[0]);
		return 2;
	}
	if (!strcmp(argv[4], "flat"))
		mode = 0;
	else if (!strcmp(argv[4], "screen"))
		mode = 1;
	else if (!strcmp(argv[4], "noise"))
		mode = 2;
	else if (!strncmp(argv[4], "file:", 5))
		mode = -1;
	else {
		fprintf(stderr, "bad content mode\n");
		return 2;
	}

	fd = open("/dev/video1", O_RDWR);
	if (fd < 0) {
		perror("open /dev/video1");
		return 1;
	}
	/* ENC_QP=NN: constant-QP override (kills RC; tests QP lever zero-copy) */
	{
		const char *qs = getenv("ENC_QP");
		if (qs) {
			struct v4l2_control c;
			int qp = atoi(qs);
			c.id = V4L2_CID_MPEG_VIDEO_FRAME_RC_ENABLE; c.value = 0;
			if (ioctl(fd, VIDIOC_S_CTRL, &c)) perror("rc-off");
			c.id = V4L2_CID_MPEG_VIDEO_H264_I_FRAME_QP; c.value = qp;
			if (ioctl(fd, VIDIOC_S_CTRL, &c)) perror("qp-i");
			c.id = V4L2_CID_MPEG_VIDEO_H264_P_FRAME_QP; c.value = qp;
			if (ioctl(fd, VIDIOC_S_CTRL, &c)) perror("qp-p");
			printf("const-QP %d set\n", qp);
		}
	}
	CK(fcntl(fd, F_SETFL, O_NONBLOCK));	/* busy-poll mode */

	memset(&fmt, 0, sizeof(fmt));
	fmt.type = V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE;
	fmt.fmt.pix_mp.pixelformat = V4L2_PIX_FMT_NV12;
	fmt.fmt.pix_mp.width = w;
	fmt.fmt.pix_mp.height = h;
	fmt.fmt.pix_mp.num_planes = 1;
	xio(fd, VIDIOC_S_FMT, &fmt);
	frame_sz = fmt.fmt.pix_mp.plane_fmt[0].sizeimage;
	printf("OUT coded %ux%u sizeimage=%zu\n", fmt.fmt.pix_mp.width,
	       fmt.fmt.pix_mp.height, frame_sz);

	/* OUTPUT queue: MMAP NSRC buffers, export them all */
	mmap_export(fd, V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE, 0, NSRC,
		    src_fd, src_len, src_map);
	printf("EXPBUF: %d source bufs (len %zu) fd %d..%d\n",
	       NSRC, src_len[0], src_fd[0], src_fd[NSRC - 1]);
	if (mode == -1) {
		file_fsz = (size_t)w * h * 3 / 2;
		ffd = open(argv[4] + 5, O_RDONLY);
		if (ffd < 0) {
			perror("open content file");
			return 1;
		}
		printf("file content: %s frame=%zu\n", argv[4] + 5, file_fsz);
	}
	for (i = 0; i < NOUT; i++) {
		if (mode == -1) {
			ssize_t got = read(ffd, src_map[i], file_fsz);

			if (got != (ssize_t)file_fsz) {
				lseek(ffd, 0, SEEK_SET);
				fnext = 0;
				got = read(ffd, src_map[i], file_fsz);
			}
			if (got != (ssize_t)file_fsz) {
				fprintf(stderr, "short read, need >=1 frame\n");
				return 1;
			}
			fnext++;
		} else {
			fill_content(src_map[i], src_len[i], w, h, mode);
		}
	}

	memset(&fmt, 0, sizeof(fmt));
	fmt.type = V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE;
	fmt.fmt.pix_mp.pixelformat = V4L2_PIX_FMT_H264;
	fmt.fmt.pix_mp.num_planes = 1;
	xio(fd, VIDIOC_S_FMT, &fmt);
	cap_szimg = fmt.fmt.pix_mp.plane_fmt[0].sizeimage;
	printf("CAP sizeimage=%zu\n", cap_szimg);
	if (src_len[NOUT] < cap_szimg) {
		fprintf(stderr, "imported buf %zu < cap sizeimage %zu\n",
			src_len[NOUT], cap_szimg);
		return 1;
	}

	/* CAPTURE queue: DMABUF import of src buffers NOUT..NSRC-1 */
	memset(&reqb, 0, sizeof(reqb));
	reqb.type = V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE;
	reqb.memory = V4L2_MEMORY_DMABUF;
	reqb.count = NCAP;
	xio(fd, VIDIOC_REQBUFS, &reqb);
	printf("CAPTURE queue: DMABUF IMPORT OK (%d bufs)\n", reqb.count);

	memset(&sp, 0, sizeof(sp));
	sp.type = V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE;
	sp.parm.output.capability = V4L2_CAP_TIMEPERFRAME;
	sp.parm.output.timeperframe.numerator = 1;
	sp.parm.output.timeperframe.denominator = 30;
	xio(fd, VIDIOC_S_PARM, &sp);

	xio(fd, VIDIOC_STREAMON,
	    &(int){ V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE });
	xio(fd, VIDIOC_STREAMON,
	    &(int){ V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE });

	/* prime: capture via imported dmabuf fds, output via MMAP */
	for (i = 0; i < NCAP; i++)
		qbuf_dma(fd, V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE, i,
			 src_fd[NOUT + i], 0);
	for (i = 0; i < NOUT; i++)
		qbuf_mmap(fd, V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE, i, frame_sz);

	dt = calloc(nframes, sizeof(*dt));
	if (dump) {
		dfd = open(argv[5], O_WRONLY | O_CREAT | O_TRUNC, 0644);
		if (dfd < 0) {
			perror("dump");
			return 1;
		}
	}

	double t_start = now_s();
	for (i = 0; i < nframes; i++) {
		double t0 = now_s();

		spin_cap += dqbuf_spin(fd, V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE,
				       V4L2_MEMORY_DMABUF, &buf, &pl);
		dt[i] = now_s() - t0;
		if (dump)
			write(dfd, src_map[NOUT + buf.index], pl.bytesused);
		qbuf_dma(fd, V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE, buf.index,
			 src_fd[NOUT + buf.index], 0);

		spin_out += dqbuf_spin(fd, V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE,
				       V4L2_MEMORY_MMAP, &buf, &pl);
		/* file mode: ring was pre-filled with distinct frames at
		 * setup; recycle as-is (no per-frame re-read) */
		qbuf_mmap(fd, V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE, buf.index,
			  frame_sz);
	}
	double total = now_s() - t_start;

	int m = nframes - 20;

	qsort(dt + 20, m, sizeof(double), cmp_d);
	double sum = 0;
	for (i = 20; i < nframes; i++)
		sum += dt[i];
	printf("RESULT W=%d H=%d content=%s frames=%d "
	       "mean_ms=%.3f median_ms=%.3f p10=%.3f p90=%.3f "
	       "steady_fps=%.2f wall_total_s=%.2f spin_cap=%ld spin_out=%ld\n",
	       w, h, argv[4], nframes,
	       1000.0 * sum / m, 1000.0 * dt[20 + m / 2],
	       1000.0 * dt[20 + m / 10], 1000.0 * dt[20 + 9 * m / 10],
	       m / (total - (dt[0] + dt[1] + dt[2])), total,
	       spin_cap, spin_out);
	return 0;
}
