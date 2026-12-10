// SPDX-License-Identifier: MIT
/*
 * enc_floor — minimal V4L2 m2m encode-floor probe for the GXL HCodec port.
 *
 * P10x protocol (ROADMAP): measure the RAW hardware block floor with no
 * ffmpeg, no pixel copies: buffers are filled ONCE and re-queued in place.
 * The only timed call is the blocking DQBUF on the capture queue, i.e.
 * submit->completion as seen by a zero-overhead client.
 *
 * E1: depth 1  -> serialized per-frame hardware time.
 * E2: depth 2/4 -> concurrency probe: if the mailbox pipelines, the capture
 *     dequeue interval shrinks vs depth 1; if it serializes, it does not.
 * E3: same harness at 1080p/720p/480p/240p -> time = fixed + slope*MB fit.
 *
 * usage: enc_floor W H DEPTH NFRAMES [dump.h264]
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

static void xioctl_cap(int fd, unsigned long req, void *arg)
{
	CK(ioctl(fd, req, arg));
}

int main(int argc, char **argv)
{
	int fd, i, w, h, depth, nframes, dump = (argc > 5);
	struct v4l2_format fmt;
	struct v4l2_requestbuffers reqb;
	struct v4l2_capability cap;
	struct v4l2_streamparm sp;
	struct v4l2_buffer buf;
	struct v4l2_plane pl;
	void *out_map[8], *cap_map[8];
	size_t out_sz[8], cap_sz[8];
	double *dt;
	int dfd = 1;

	if (argc < 5 || sscanf(argv[1], "%d", &w) != 1 ||
	    sscanf(argv[2], "%d", &h) != 1 ||
	    sscanf(argv[3], "%d", &depth) != 1 ||
	    sscanf(argv[4], "%d", &nframes) != 1 ||
	    depth < 1 || depth > 8 || nframes < 10) {
		fprintf(stderr, "usage: %s W H DEPTH NFRAMES [dump.h264]\n", argv[0]);
		return 2;
	}

	fd = open("/dev/video1", O_RDWR);
	if (fd < 0) { perror("open /dev/video1"); return 1; }

	xioctl_cap(fd, VIDIOC_QUERYCAP, &cap);
	if (!(cap.capabilities & V4L2_CAP_VIDEO_M2M_MPLANE)) {
		fprintf(stderr, "not an m2m mplane device (caps 0x%x)\n",
			cap.capabilities);
		return 1;
	}

	/* OUTPUT: contiguous NV12 (single plane on this mplane device) */
	memset(&fmt, 0, sizeof(fmt));
	fmt.type = V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE;
	fmt.fmt.pix_mp.pixelformat = V4L2_PIX_FMT_NV12;
	fmt.fmt.pix_mp.width = w;
	fmt.fmt.pix_mp.height = h;
	fmt.fmt.pix_mp.num_planes = 1;
	xioctl_cap(fd, VIDIOC_S_FMT, &fmt);
	printf("OUT coded %ux%u plane0=%u\n", fmt.fmt.pix_mp.width,
	       fmt.fmt.pix_mp.height, fmt.fmt.pix_mp.plane_fmt[0].sizeimage);

	memset(&reqb, 0, sizeof(reqb));
	reqb.type = V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE;
	reqb.memory = V4L2_MEMORY_MMAP;
	reqb.count = depth;
	xioctl_cap(fd, VIDIOC_REQBUFS, &reqb);

	for (i = 0; i < (int)reqb.count; i++) {
		memset(&buf, 0, sizeof(buf));
		memset(&pl, 0, sizeof(pl));
		buf.type = V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE;
		buf.memory = V4L2_MEMORY_MMAP;
		buf.index = i;
		buf.bytesused = 0;
		buf.m.planes = &pl;
		buf.length = 1;
		xioctl_cap(fd, VIDIOC_QUERYBUF, &buf);
		out_sz[i] = pl.length;
		out_map[i] = mmap(NULL, pl.length, PROT_READ | PROT_WRITE,
				  MAP_SHARED, fd, pl.m.mem_offset);
		if (out_map[i] == MAP_FAILED) { perror("mmap out"); return 1; }
		memset(out_map[i], 0x80, pl.length);	/* flat gray, filled ONCE */
	}

	/* CAPTURE: H264 Annex-B */
	memset(&fmt, 0, sizeof(fmt));
	fmt.type = V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE;
	fmt.fmt.pix_mp.pixelformat = V4L2_PIX_FMT_H264;
	fmt.fmt.pix_mp.width = fmt.fmt.pix_mp.height = 0;
	fmt.fmt.pix_mp.num_planes = 1;
	xioctl_cap(fd, VIDIOC_S_FMT, &fmt);

	memset(&reqb, 0, sizeof(reqb));
	reqb.type = V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE;
	reqb.memory = V4L2_MEMORY_MMAP;
	reqb.count = depth + 1;
	xioctl_cap(fd, VIDIOC_REQBUFS, &reqb);

	for (i = 0; i < (int)reqb.count; i++) {
		memset(&buf, 0, sizeof(buf));
		memset(&pl, 0, sizeof(pl));
		buf.type = V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE;
		buf.memory = V4L2_MEMORY_MMAP;
		buf.index = i;
		buf.bytesused = 0;
		buf.m.planes = &pl;
		buf.length = 1;
		xioctl_cap(fd, VIDIOC_QUERYBUF, &buf);
		cap_sz[i] = pl.length;
		cap_map[i] = mmap(NULL, pl.length, PROT_READ | PROT_WRITE,
				  MAP_SHARED, fd, pl.m.mem_offset);
		if (cap_map[i] == MAP_FAILED) { perror("mmap cap"); return 1; }
	}

	memset(&sp, 0, sizeof(sp));
	sp.type = V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE;
	sp.parm.output.capability = V4L2_CAP_TIMEPERFRAME;
	sp.parm.output.timeperframe.numerator = 1;
	sp.parm.output.timeperframe.denominator = 30;
	xioctl_cap(fd, VIDIOC_S_PARM, &sp);

	xioctl_cap(fd, VIDIOC_STREAMON, &(int){ V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE });
	xioctl_cap(fd, VIDIOC_STREAMON, &(int){ V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE });

	/* prime: queue all capture + depth output buffers */
	for (i = 0; i < (int)reqb.count; i++) {
		memset(&buf, 0, sizeof(buf));
		memset(&pl, 0, sizeof(pl));
		buf.type = V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE;
		buf.memory = V4L2_MEMORY_MMAP;
		buf.index = i;
		buf.m.planes = &pl;
		buf.length = 1;
		xioctl_cap(fd, VIDIOC_QBUF, &buf);
	}
	for (i = 0; i < (int)reqb.count - 1 && i < depth; i++) {
		memset(&buf, 0, sizeof(buf));
		memset(&pl, 0, sizeof(pl));
		buf.type = V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE;
		buf.memory = V4L2_MEMORY_MMAP;
		buf.index = i;
		buf.m.planes = &pl;
		buf.length = 1;
		pl.bytesused = out_sz[i];
		xioctl_cap(fd, VIDIOC_QBUF, &buf);
	}

	dt = calloc(nframes, sizeof(*dt));
	if (dump) {
		dfd = open(argv[5], O_WRONLY | O_CREAT | O_TRUNC, 0644);
		if (dfd < 0) { perror("dump"); return 1; }
	}

	int oi = 0, ci = 0;
	double t_start = now_s();
	for (i = 0; i < nframes; i++) {
		double t0 = now_s();
		memset(&buf, 0, sizeof(buf));
		memset(&pl, 0, sizeof(pl));
		buf.type = V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE;
		buf.memory = V4L2_MEMORY_MMAP;
		buf.m.planes = &pl;
		buf.length = 1;
		CK(ioctl(fd, VIDIOC_DQBUF, &buf));
		dt[i] = now_s() - t0;
		if (dump)
			write(dfd, cap_map[buf.index], pl.bytesused);

		/* re-queue capture, recycle the SAME output buffer (no memcpy) */
		memset(&pl, 0, sizeof(pl));
		pl.bytesused = 0;
		buf.m.planes = &pl;
		buf.length = 1;
		CK(ioctl(fd, VIDIOC_QBUF, &buf));

		memset(&buf, 0, sizeof(buf));
		memset(&pl, 0, sizeof(pl));
		buf.type = V4L2_BUF_TYPE_VIDEO_OUTPUT_MPLANE;
		buf.memory = V4L2_MEMORY_MMAP;
		buf.m.planes = &pl;
		buf.length = 1;
		CK(ioctl(fd, VIDIOC_DQBUF, &buf));
		pl.bytesused = out_sz[buf.index];
		buf.m.planes = &pl;
		buf.length = 1;
		CK(ioctl(fd, VIDIOC_QBUF, &buf));
		(void)oi; (void)ci;
	}
	double total = now_s() - t_start;

	/* stats over frames 20..n (skip warmup) */
	int m = nframes - 20;
	qsort(dt + 20, m, sizeof(double), cmp_d);
	double sum = 0;
	for (i = 20; i < nframes; i++)
		sum += dt[i];
	printf("RESULT W=%d H=%d depth=%d frames=%d "
	       "mean_ms=%.3f median_ms=%.3f p10=%.3f p90=%.3f min=%.3f max=%.3f "
	       "steady_fps=%.2f wall_total_s=%.2f\n",
	       w, h, depth, nframes,
	       1000.0 * sum / m, 1000.0 * dt[20 + m / 2],
	       1000.0 * dt[20 + m / 10], 1000.0 * dt[20 + 9 * m / 10],
	       1000.0 * dt[20], 1000.0 * dt[nframes - 1],
	       m / (total - (dt[0] + dt[1] + dt[2])), total);
	return 0;
}
