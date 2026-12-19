// SPDX-License-Identifier: GPL-2.0
/* Debug: debugfs/regdump/ctl ("hexaddr hexlen"), then read debugfs/regdump/dump. */
#include <linux/debugfs.h>
#include <linux/io.h>
#include <linux/module.h>
#include <linux/seq_file.h>
#include <linux/uaccess.h>

static u64 addr, len = 0x100;
static struct dentry *dir;

static int dump_show(struct seq_file *s, void *v)
{
	u64 i;

	if (addr >= 0x40000000ULL) {
		u32 *r = memremap(addr, len, MEMREMAP_WB);

		if (!r)
			return -ENOMEM;
		for (i = 0; i < len; i += 4)
			seq_printf(s, "%08llx: %08x\n", addr + i, r[i / 4]);
		memunmap(r);
		return 0;
	} else {
		void __iomem *p = ioremap(addr, len);

		if (!p)
			return -ENOMEM;
		for (i = 0; i < len; i += 4)
			seq_printf(s, "%08llx: %08x\n", addr + i, readl(p + i));
		iounmap(p);
	}
	return 0;
}
DEFINE_SHOW_ATTRIBUTE(dump);

static ssize_t ctl_write(struct file *f, const char __user *u, size_t n, loff_t *o)
{
	char b[64] = {};
	unsigned long long a, l;

	if (n >= sizeof(b) || copy_from_user(b, u, n))
		return -EINVAL;
	if (sscanf(b, "%llx %llx", &a, &l) != 2)
		return -EINVAL;
	addr = a;
	len = l;
	return n;
}
static const struct file_operations ctl_fops = { .write = ctl_write, .owner = THIS_MODULE };

static int __init rd_init(void)
{
	dir = debugfs_create_dir("regdump", NULL);
	debugfs_create_file("ctl", 0200, dir, NULL, &ctl_fops);
	debugfs_create_file("dump", 0400, dir, NULL, &dump_fops);
	return 0;
}
static void __exit rd_exit(void) { debugfs_remove_recursive(dir); }
module_init(rd_init);
module_exit(rd_exit);
MODULE_DESCRIPTION("register dump helper");
MODULE_LICENSE("GPL");
