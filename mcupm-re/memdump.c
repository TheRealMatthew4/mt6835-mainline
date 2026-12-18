// SPDX-License-Identifier: GPL-2.0
/* one-shot: expose MCUPM reserved DRAM (0x7fe70000, 1 MiB) at /sys/kernel/debug/mcupm_dram (read-only) */
#include <linux/debugfs.h>
#include <linux/io.h>
#include <linux/module.h>
static void *mem;
static struct debugfs_blob_wrapper blob;
static struct dentry *d;
static int __init m_init(void)
{
	mem = memremap(0x7fe70000, 0x100000, MEMREMAP_WC);
	if (!mem)
		return -ENOMEM;
	blob.data = mem;
	blob.size = 0x100000;
	d = debugfs_create_blob("mcupm_dram", 0400, NULL, &blob);
	return 0;
}
static void __exit m_exit(void)
{
	debugfs_remove(d);
	memunmap(mem);
}
module_init(m_init);
module_exit(m_exit);
MODULE_LICENSE("GPL");
