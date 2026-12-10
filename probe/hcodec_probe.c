// SPDX-License-Identifier: GPL-2.0
/*
 * gxl-hcodec-probe — Phase-0 existence probe for the Amlogic HCodec AVC
 * encoder block on meson-gxl (S905L2). READ-mostly; the only writes are:
 *   - HHI_MPEG_CLK_CNTL vdec clock gate (saved & restored on exit)
 *   - with do_init=1: DOS_SW_RESET1 / DOS_MEM_PD_HCODEC / DOS_GEN_CTRL0
 *     init-style pulses (same sequence the vendor avc_poweron uses)
 *   - with skip_wtest=0: one scratch write/readback on an HCODEC reg
 * If the block is fused off or unpowered, reads can hang the bus -> the 60 s
 * on-board watchdog recovers the board.
 */
#include <linux/module.h>
#include <linux/moduleparam.h>
#include <linux/io.h>
#include <linux/of.h>
#include <linux/of_address.h>
#include <linux/regmap.h>
#include <linux/mfd/syscon.h>
#include <linux/delay.h>

#define DOS_HCODEC_OFF	0x4000	/* HCODEC word 0x1000 == DOS base + 0x4000 */

/* DOS word indices (vendor encoding: byte = idx << 2) */
#define DOS_GEN_CTRL0		0x3f02
#define DOS_SW_RESET1		0x3f07
#define DOS_MEM_PD_HCODEC	0x3f32

/* HCODEC word indices (absolute DOS-word numbering as in hcodec_regs.h) */
#define W_MFDIN0_CRST		0x1010
#define W_MFDIN1_CTRL		0x1011
#define W_MFDIN2_STAT		0x1012
#define W_MBX_SEL		0x1045
#define W_MBOX2_IRQ		0x1078
#define W_MBOX2_MASK		0x107a
#define W_MBOX2_FIQ_SEL		0x107b
#define W_MC_STATUS0		0x1909
#define W_MC_STATUS1		0x190a

/* AO RTI byte offsets (mainline vdec_1.c / gxbb-aoclk.c ground truth) */
#define AO_PWR_CNTL0		0x10	/* AO_RTI_PWR_CNTL_REG0 */
#define AO_GEN_PWR_SLEEP0	0xe8
#define AO_GEN_PWR_ISO0		0xec
/* HHI byte offsets (meson8b.c: HHI_MPEG_CLK_CNTL=0x174, HHI_VDEC_CLK_CNTL=0x1e0) */
#define HHI_VDEC_CLK		0x1e0

static void __iomem *dos;
static struct regmap *hhi, *ao;
static u32 saved_mpeg_clk, saved_vdec_clk, saved_div3;
static bool clk_saved, vclk_saved, div3_saved, dos_mapped;

static bool do_init;
module_param(do_init, bool, 0444);
MODULE_PARM_DESC(do_init, "run HCODEC power-on/reset sequence");
static bool skip_wtest;
module_param(skip_wtest, bool, 0444);
static bool skip_hc;
module_param(skip_hc, bool, 0444);
MODULE_PARM_DESC(skip_hc, "never touch the HCODEC block (state-only probe)");
static int stop_at;
module_param(stop_at, int, 0444);
MODULE_PARM_DESC(stop_at, "do_init: stop after this step (1..6) before resuming");
static int clk_mode = 3;
module_param(clk_mode, int, 0444);
MODULE_PARM_DESC(clk_mode, "1=mux only, 2=gate only, 3=full HDEC_L6");
static bool order_ao_first;
module_param(order_ao_first, bool, 0444);
MODULE_PARM_DESC(order_ao_first, "release AO sleep+ISO before enabling hcodec clock");

#define HR(i)	readl(dos + ((i) << 2))
#define HW(i, v)	writel((v), dos + ((i) << 2))

static void dump_block(const char *tag, u32 widx, int n)
{
	int i;

	for (i = 0; i < n; i += 4)
		pr_info("hcodec-probe: %s +%04x: %08x %08x %08x %08x\n", tag,
			(widx + i) << 2, HR(widx + i), HR(widx + i + 1),
			HR(widx + i + 2), HR(widx + i + 3));
}

static int __init probe_init(void)
{
	struct device_node *np;
	struct resource res;
	u32 v;
	int ret;

	pr_info("hcodec-probe: start (do_init=%d skip_wtest=%d)\n", do_init, skip_wtest);

	np = of_find_compatible_node(NULL, NULL, "amlogic,gx-vdec");
	if (!np) { pr_err("hcodec-probe: no gx-vdec node\n"); return -ENODEV; }
	ret = of_address_to_resource(np, 0, &res);
	of_node_put(np);
	if (ret) { pr_err("hcodec-probe: dos res fail %d\n", ret); return ret; }
	pr_info("hcodec-probe: DOS %pR\n", &res);

	dos = ioremap(res.start, resource_size(&res));
	if (!dos) return -ENOMEM;
	dos_mapped = true;

	hhi = syscon_regmap_lookup_by_compatible("amlogic,meson-gx-hhi-sysctrl");
	if (IS_ERR(hhi)) { pr_err("hcodec-probe: no hhi\n"); return PTR_ERR(hhi); }
	ao = syscon_regmap_lookup_by_compatible("amlogic,meson-gx-ao-sysctrl");
	if (IS_ERR(ao)) { pr_err("hcodec-probe: no ao\n"); return PTR_ERR(ao); }

	/* 1) clock state */
	regmap_read(hhi, 0x174, &saved_mpeg_clk);
	clk_saved = true;
	pr_info("hcodec-probe: HHI_MPEG_CLK_CNTL(0x174) = %08x\n", saved_mpeg_clk);
	regmap_read(hhi, 0x1e0, &v);
	pr_info("hcodec-probe: HHI_VDEC_CLK_CNTL(0x1e0) = %08x\n", v);
	regmap_read(hhi, 0x294, &v);
	pr_info("hcodec-probe: HHI_MPLL_CNTL6(0x294)  = %08x (fclk_div3 gate bit28=%d)\n",
		v, !!(v & BIT(28)));

	/* 2) AO power/iso state (GXL HCODEC bits [1:0] sleep, [5:4] iso per vendor) */
	regmap_read(ao, AO_PWR_CNTL0, &v);
	pr_info("hcodec-probe: AO_PWR_CNTL0  = %08x\n", v);
	regmap_read(ao, AO_GEN_PWR_SLEEP0, &v);
	pr_info("hcodec-probe: AO_SLEEP0     = %08x\n", v);
	regmap_read(ao, AO_GEN_PWR_ISO0, &v);
	pr_info("hcodec-probe: AO_ISO0       = %08x\n", v);

	/* 3) DOS-side reset/power state */
	pr_info("hcodec-probe: DOS_GEN_CTRL0     = %08x\n", HR(DOS_GEN_CTRL0));
	pr_info("hcodec-probe: DOS_SW_RESET1     = %08x\n", HR(DOS_SW_RESET1));
	pr_info("hcodec-probe: DOS_MEM_PD_HCODEC = %08x\n", HR(DOS_MEM_PD_HCODEC));

	/* 4) power-up BEFORE any HCODEC access */
	if (do_init) {
		u32 a;

		pr_info("hcodec-probe: power-on (order=%s clk_mode=%d)\n",
			order_ao_first ? "ao-first" : "vendor", clk_mode);

		/* fclk_div3 gate (HHI_MPLL_CNTL6 bit28) — HDEC_L6 mux parent */
		regmap_read(hhi, 0x294, &saved_div3);
		div3_saved = true;
		if (!(saved_div3 & BIT(28)))
			regmap_write(hhi, 0x294, saved_div3 | BIT(28));
		udelay(10);
		pr_info("hcodec-probe: step0 fclk_div3 gate was %08x\n", saved_div3);

		if (!order_ao_first) {
			/* vendor step 1: HDEC_L6 clock enable */
			regmap_read(hhi, 0x1e0, &saved_vdec_clk);
			vclk_saved = true;
			regmap_write(hhi, 0x1e0, (clk_mode & 1 ? 1u << 25 : 0u) |
					     (clk_mode & 2 ? 1u << 24 : 0u) |
					     (0xffff & saved_vdec_clk));
			udelay(10);
			pr_info("hcodec-probe: step1 vdec-clk ok (0x1e0 was %08x)\n", saved_vdec_clk);
			if (stop_at == 1) goto post;
		}

		/* AO sleep release */
		regmap_read(ao, AO_PWR_CNTL0, &a);
		regmap_write(ao, AO_PWR_CNTL0, a & ~0x18);
		udelay(10);
		regmap_read(ao, AO_GEN_PWR_SLEEP0, &a);
		regmap_write(ao, AO_GEN_PWR_SLEEP0, a & ~0x3);	/* GXL HCODEC: clear [1:0] */
		udelay(10);
		pr_info("hcodec-probe: step2 ao-sleep ok\n");
		if (order_ao_first && stop_at == 2) goto post;

		if (order_ao_first) {
			/* ISO release EARLY (before clock) in this variant */
			regmap_read(ao, AO_GEN_PWR_ISO0, &a);
			regmap_write(ao, AO_GEN_PWR_ISO0, a & ~0x30);
			udelay(10);
			/* HDEC_L6 clock enable */
			regmap_read(hhi, 0x1e0, &saved_vdec_clk);
			vclk_saved = true;
			regmap_write(hhi, 0x1e0, (clk_mode & 1 ? 1u << 25 : 0u) |
					     (clk_mode & 2 ? 1u << 24 : 0u) |
					     (0xffff & saved_vdec_clk));
			udelay(10);
			pr_info("hcodec-probe: step2b iso-early+clock ok\n");
			if (stop_at == 3) goto post;
		}

		/* DOS_SW_RESET1 pulse */
		HW(DOS_SW_RESET1, 0xffffffff);
		HW(DOS_SW_RESET1, 0);
		pr_info("hcodec-probe: step3 sw-reset1 ok\n");
		if (stop_at == 4) goto post;
		/* DOS internal gating + mem power-up */
		HW(0x3f01, (HR(0x3f01) & ~0x7fff000u) | 0x7fff000u);
		HW(DOS_MEM_PD_HCODEC, 0x0);
		pr_info("hcodec-probe: step4 mem-pd ok\n");
		if (stop_at == 5) goto post;
		if (!order_ao_first) {
			/* vendor step 5: ISO release + gen ctrl toggle */
			regmap_read(ao, AO_GEN_PWR_ISO0, &a);
			regmap_write(ao, AO_GEN_PWR_ISO0, a & ~0x30);
			udelay(10);
		}
		HW(DOS_GEN_CTRL0, HR(DOS_GEN_CTRL0) | 0x1);
		HW(DOS_GEN_CTRL0, HR(DOS_GEN_CTRL0) & 0xfffffffe);
		pr_info("hcodec-probe: step5 iso ok\n");
post:
		pr_info("hcodec-probe: post-init 0x1e0=%08x CNTL0=%08x SLEEP=%08x ISO=%08x MEMPD=%08x\n",
			({u32 t; regmap_read(hhi, 0x1e0, &t); t; }),
			({u32 t; regmap_read(ao, AO_PWR_CNTL0, &t); t; }),
			({u32 t; regmap_read(ao, AO_GEN_PWR_SLEEP0, &t); t; }),
			({u32 t; regmap_read(ao, AO_GEN_PWR_ISO0, &t); t; }),
			HR(DOS_MEM_PD_HCODEC));
	}

	if (skip_hc) {
		pr_info("hcodec-probe: HCODEC access skipped\n");
		return 0;
	}

	/* 5) raw HCODEC block — first read is the bus-liveness moment */
	pr_info("hcodec-probe: probing HCODEC block at DOS+0x%x ...\n", DOS_HCODEC_OFF);
	pr_info("hcodec-probe: first-read MFDIN2_STAT=%08x\n", HR(W_MFDIN2_STAT));
	dump_block("hc-0x4000", 0x1000, 32);
	pr_info("hcodec-probe: MFDIN CTRL=%08x STAT=%08x\n", HR(W_MFDIN1_CTRL), HR(W_MFDIN2_STAT));
	pr_info("hcodec-probe: MBX_SEL=%08x MBOX2 irq=%08x mask=%08x fiqsel=%08x\n",
		HR(W_MBX_SEL), HR(W_MBOX2_IRQ), HR(W_MBOX2_MASK), HR(W_MBOX2_FIQ_SEL));
	pr_info("hcodec-probe: MC_STATUS0=%08x MC_STATUS1=%08x\n",
		HR(W_MC_STATUS0), HR(W_MC_STATUS1));
	if (do_init)
		dump_block("hc-post", 0x1000, 16);

	if (!skip_wtest) {
		u32 orig = HR(W_MFDIN1_CTRL), pat = 0x5a5a00f0;

		HW(W_MFDIN1_CTRL, pat);
		v = HR(W_MFDIN1_CTRL);
		HW(W_MFDIN1_CTRL, orig);
		pr_info("hcodec-probe: write-test MFDIN_CTRL: wrote %08x read %08x orig %08x -> %s\n",
			pat, v, orig, v == pat ? "RW OK" : "no match");
	}

	pr_info("hcodec-probe: done\n");
	return 0;
}

static void __exit probe_exit(void)
{
	if (vclk_saved)
		regmap_write(hhi, 0x1e0, saved_vdec_clk);
	if (div3_saved)
		regmap_write(hhi, 0x294, saved_div3);
	if (dos_mapped)
		iounmap(dos);
	pr_info("hcodec-probe: unloaded\n");
}

module_init(probe_init);
module_exit(probe_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Phase-0 HCodec existence probe for GXL");
