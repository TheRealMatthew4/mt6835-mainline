// SPDX-License-Identifier: GPL-2.0
/* one-shot: dump MCUPM CSRAM (0x0011bc00, 0x1400) to the kernel log as hex words */
#include <linux/io.h>
#include <linux/module.h>
static int __init d_init(void)
{
	void __iomem *b = ioremap(0x0011bc00, 0x1400);
	int i;

	if (!b)
		return -ENOMEM;
	for (i = 0; i < 0x1400; i += 32)
		pr_info("CS %04x: %08x %08x %08x %08x %08x %08x %08x %08x\n", i,
			readl(b + i), readl(b + i + 4), readl(b + i + 8), readl(b + i + 12),
			readl(b + i + 16), readl(b + i + 20), readl(b + i + 24), readl(b + i + 28));
	iounmap(b);
	return -EAGAIN;		/* never stays loaded */
}
module_init(d_init);
MODULE_LICENSE("GPL");
