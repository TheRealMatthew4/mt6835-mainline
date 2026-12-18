// SPDX-License-Identifier: GPL-2.0
/* one-shot: read (and optionally write) one 32-bit word of MCUPM CSRAM (0x0011bc00) */
#include <linux/io.h>
#include <linux/module.h>
static uint off = 0x130;
module_param(off, uint, 0444);
static uint val;
module_param(val, uint, 0444);
static int __init p_init(void)
{
	void __iomem *b;
	u32 old;

	if (off >= 0x1400 || (off & 3))
		return -EINVAL;
	b = ioremap(0x0011bc00, 0x1400);
	if (!b)
		return -ENOMEM;
	old = readl(b + off);
	if (val)
		writel(val, b + off);
	pr_info("csrampoke: +0x%03x old=%08x (%u MHz %u0 uV) now=%08x\n", off, old,
		old & 0xfff, (old >> 12) & 0x1ffff, readl(b + off));
	iounmap(b);
	return -EAGAIN;
}
module_init(p_init);
MODULE_LICENSE("GPL");
