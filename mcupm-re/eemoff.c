// SPDX-License-Identifier: GPL-2.0
/*
 * One-shot: send MCUPM EEMSN command over mailbox 7 (IPI channel 7).
 * msg = { cmd, arg0, arg1, arg2 } at mbox7 base + 0; trigger = BIT(7) in the shared
 * set register (layout from stock mcupm.ko mcupm_mbox_pin_send[7]).
 * send=0: only dump state.  cmd 11 = OFFSET write (arg0 = det id, arg1 = signed steps).
 */
#include <linux/delay.h>
#include <linux/io.h>
#include <linux/module.h>
static int send;
module_param(send, int, 0444);
static uint cmd = 11;
module_param(cmd, uint, 0444);
static int a0, a1, a2;
module_param(a0, int, 0444);
module_param(a1, int, 0444);
module_param(a2, int, 0444);
#define MBOX7	0x0c55ff60
#define SET	0x0c562004
#define SENDST	0x0c562000
#define CLR	0x0c560074
#define RECVST	0x0c560078
static void dump(const char *t, void __iomem *mb, void __iomem *st, void __iomem *rs)
{
	pr_info("eemoff %s: sendst=%08x recvst=%08x mb7[0..7]=%08x %08x %08x %08x %08x %08x %08x %08x\n",
		t, readl(st), readl(rs), readl(mb), readl(mb + 4), readl(mb + 8), readl(mb + 12),
		readl(mb + 16), readl(mb + 20), readl(mb + 24), readl(mb + 28));
}
static int __init e_init(void)
{
	void __iomem *mb = ioremap(MBOX7, 0xa0), *set = ioremap(SET, 4),
		     *st = ioremap(SENDST, 4), *rs = ioremap(RECVST, 4);
	int i;

	void __iomem *clr = ioremap(CLR, 4);

	if (!mb || !set || !st || !rs || !clr)
		return -ENOMEM;
	if (cmd == 11 && (a1 < -30 || a1 > 30))	/* stock /proc/eem/eem_offset range */
		return -ERANGE;
	dump("before", mb, st, rs);
	if (send) {
		if (readl(st) & BIT(7)) {
			pr_info("eemoff: mailbox 7 busy, not sending\n");
		} else {
			writel(cmd, mb);
			writel(a0, mb + 4);
			writel(a1, mb + 8);
			writel(a2, mb + 12);
			wmb();
			writel(BIT(7), set);
			for (i = 0; i < 100 && (readl(st) & BIT(7)); i++)
				udelay(100);
			for (i = 0; i < 200 && !(readl(rs) & BIT(7)); i++)
				udelay(100);
			pr_info("eemoff: sent cmd %u (%d,%d,%d), ack after ~%d00us = %d\n", cmd, a0, a1, a2,
				i, (int)readl(mb + 0x50));
			writel(BIT(7), clr);	/* consume the ack like mtk_mbox_polling() */
			dump("after", mb, st, rs);
		}
	}
	iounmap(clr); iounmap(mb); iounmap(set); iounmap(st); iounmap(rs);
	return -EAGAIN;
}
module_init(e_init);
MODULE_LICENSE("GPL");
