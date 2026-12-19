// Debug helper: dump PMIC registers over SPMI (read-only) so they can be compared with the 5.15 vendor kernel.
#include <linux/module.h>
#include <linux/spmi.h>
#include <linux/device.h>
#include <linux/seq_file.h>
#include <linux/debugfs.h>
#include <linux/slab.h>
#include <linux/of.h>
#include <linux/of_platform.h>
#include <linux/platform_device.h>

static struct dentry *dir;
static struct spmi_controller *ctrl;
static struct spmi_device *devs[16];

static int find_ctrl_cb(struct device *d, void *data)
{
	if (!ctrl)
		ctrl = container_of(d, struct spmi_controller, dev);
	return 0;
}

static struct spmi_device *get_dev(int sid)
{
	char nm[8];
	struct device *d;

	snprintf(nm, sizeof(nm), "%d-%02x", ctrl->nr, sid);
	d = device_find_child_by_name(&ctrl->dev, nm);
	return d ? to_spmi_device(d) : NULL;
}

static int dump_show(struct seq_file *m, void *p)
{
	int sid = (long)m->private;
	struct spmi_device *sd = get_dev(sid);
	u8 buf[4];
	int a, i, ret;

	if (!sd)
		return -ENODEV;
	for (a = 0; a < 0x10000; a += 4) {
		ret = spmi_ext_register_readl(sd, a, buf, 4);
		if (ret) {
			seq_printf(m, "# read error %d at %04x\n", ret, a);
			break;
		}
		for (i = 0; i < 4; i++)
			if (buf[i])
				seq_printf(m, "%04x: %02x\n", a + i, buf[i]);
	}
	return 0;
}
DEFINE_SHOW_ATTRIBUTE(dump);

static int __init peek_init(void)
{
	long sid;
	char n[16];

	{
		struct device_node *np = of_find_node_by_path("/soc/spmi@1c804000");
		struct platform_device *pd = np ? of_find_device_by_node(np) : NULL;

		if (!pd)
			return -ENODEV;
		device_for_each_child(&pd->dev, NULL, find_ctrl_cb);
	}
	if (!ctrl)
		return -ENODEV;
	dir = debugfs_create_dir("vegas_peek", NULL);
	for (sid = 0; sid < 16; sid++) {
		snprintf(n, sizeof(n), "sid%ld", sid);
		debugfs_create_file(n, 0400, dir, (void *)sid, &dump_fops);
	}
	return 0;
}
static void __exit peek_exit(void) { debugfs_remove_recursive(dir); }
module_init(peek_init);
module_exit(peek_exit);
MODULE_LICENSE("GPL");
