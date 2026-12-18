// SPDX-License-Identifier: GPL-2.0
/*
 * vegas_cpuoc - experimental CPU clock override for MT6835 (Moto G Power 2026).
 *
 * MCUPM firmware owns CPU DVFS; Linux only picks levels from its table. This
 * module reads the CPU PLLs directly and can re-program a PLL above the table
 * while cpufreq is pinned at the top level, and raise the CPU rails within
 * user-approved ceilings (big 900 mV, little 875 mV; SRAM kept core + 100 mV,
 * at most 1000 mV). SRAM goes up before the core rail and down after it.
 *
 * /sys/kernel/vegas_cpuoc/{ll,bl,cci}_mhz   read: rate decoded from the PLL registers
 *                                          write: new rate (MHz), bounded by MAX_MHZ
 * /sys/kernel/vegas_cpuoc/{bl,ll}_uv        read/write core rail microvolts
 */
#include <linux/delay.h>
#include <linux/io.h>
#include <linux/kobject.h>
#include <linux/module.h>
#include <linux/regulator/consumer.h>
#include <linux/sysfs.h>

#define APMIXED_BASE	0x1000c000
#define FIN_MHZ		26

struct pll { const char *name; u32 con1; unsigned int max_mhz, stock_mhz; };
static const struct pll plls[] = {
	{ "ll",  0x20c, 2400, 2000 },		/* little A55, stock max 2000 */
	{ "bl",  0x21c, 3400, 2400 },		/* big A76, stock max 2400 */
	{ "cci", 0x23c, 1800, 1540 },
};

static void __iomem *apm;

struct rail { const char *name, *core, *sram; unsigned int max_uv; struct regulator *c, *s; };
static struct rail rails[] = {
	{ "bl", "mt6377_vbuck1", "mt6377_vsram_proc1", 900000 },	/* big A76: stock 800 mV max */
	{ "ll", "mt6377_vbuck4", "mt6377_vsram_proc2", 875000 },	/* little A55: stock 775 mV max */
};
#define SRAM_GAP_UV	100000
#define SRAM_MAX_UV	1000000

static struct rail *find_rail(const char *attr)
{
	int i;

	for (i = 0; i < ARRAY_SIZE(rails); i++)
		if (!strncmp(attr, rails[i].name, 2))
			return &rails[i];
	return NULL;
}

static int rail_set(struct rail *r, unsigned int uv)
{
	int cur = regulator_get_voltage(r->c), ret;
	unsigned int sram = min(max(uv + SRAM_GAP_UV, 750000U), (unsigned int)SRAM_MAX_UV);

	if (uv < 550000 || uv > r->max_uv)
		return -EINVAL;
	if (uv >= cur) {	/* up: SRAM first */
		ret = regulator_set_voltage(r->s, sram, sram);
		if (!ret)
			ret = regulator_set_voltage(r->c, uv, uv);
	} else {		/* down: core first */
		ret = regulator_set_voltage(r->c, uv, uv);
		if (!ret)
			ret = regulator_set_voltage(r->s, sram, sram);
	}
	udelay(100);
	return ret;
}

static ssize_t uv_show(struct kobject *k, struct kobj_attribute *a, char *buf)
{
	struct rail *r = find_rail(a->attr.name);

	return sysfs_emit(buf, "%d sram=%d\n", regulator_get_voltage(r->c), regulator_get_voltage(r->s));
}

static ssize_t uv_store(struct kobject *k, struct kobj_attribute *a, const char *buf, size_t n)
{
	unsigned int uv;
	int ret = kstrtouint(buf, 10, &uv);

	if (ret)
		return ret;
	ret = rail_set(find_rail(a->attr.name), uv);
	return ret ? ret : n;
}
static struct kobject *kobj;

static unsigned int pll_mhz(const struct pll *p)
{
	u32 v = readl(apm + p->con1);
	u32 pcw = v & GENMASK(21, 0);
	u32 postdiv = 1U << ((v >> 24) & 7);

	/* Fout = 26 MHz * pcw / 2^14 / postdiv */
	return (u32)(((u64)FIN_MHZ * pcw) >> 14) / postdiv;
}

static int pll_write(const struct pll *p, unsigned int mhz)
{
	u32 v = readl(apm + p->con1);
	u32 postdiv_sh = (v >> 24) & 7;
	u64 pcw;

	if (mhz < 500 || mhz > p->max_mhz)
		return -EINVAL;
	pcw = ((u64)mhz << postdiv_sh << 14) / FIN_MHZ;
	if (pcw > GENMASK(21, 0))
		return -ERANGE;
	/* PCW_CHG (bit 31) latches the new value; PLL relocks within ~20 us */
	writel((v & ~GENMASK(21, 0)) | (u32)pcw | BIT(31), apm + p->con1);
	udelay(30);
	return 0;
}

/* walk in 50 MHz steps: a large single PCW jump can glitch the CPU clock */
static int pll_set(const struct pll *p, unsigned int mhz)
{
	unsigned int cur = pll_mhz(p);
	int ret = 0;

	if (mhz < 500 || mhz > p->max_mhz)
		return -EINVAL;
	/*
	 * Only overclock from MCUPM's top level: below it the rail sits at a lower
	 * voltage, and raising the PLL there undervolts the cluster.
	 */
	if (mhz > p->stock_mhz && cur + 10 < p->stock_mhz)
		return -EBUSY;
	while (!ret && cur != mhz) {
		cur = mhz > cur ? min(cur + 50, mhz) : max(cur - 50, mhz);
		ret = pll_write(p, cur);
		udelay(50);
	}
	return ret;
}

static const struct pll *find(const char *name)
{
	int i;

	for (i = 0; i < ARRAY_SIZE(plls); i++)
		if (!strncmp(name, plls[i].name, strlen(plls[i].name)) && name[strlen(plls[i].name)] == '_')
			return &plls[i];
	return NULL;
}

static ssize_t mhz_show(struct kobject *k, struct kobj_attribute *a, char *buf)
{
	const struct pll *p = find(a->attr.name);

	return sysfs_emit(buf, "%u raw=0x%08x\n", pll_mhz(p), readl(apm + p->con1));
}

static ssize_t mhz_store(struct kobject *k, struct kobj_attribute *a, const char *buf, size_t n)
{
	const struct pll *p = find(a->attr.name);
	unsigned int mhz;
	int ret = kstrtouint(buf, 10, &mhz);

	if (ret)
		return ret;
	ret = pll_set(p, mhz);
	return ret ? ret : n;
}

static struct kobj_attribute a_ll = __ATTR(ll_mhz, 0644, mhz_show, mhz_store);
static struct kobj_attribute a_bl = __ATTR(bl_mhz, 0644, mhz_show, mhz_store);
static struct kobj_attribute a_cci = __ATTR(cci_mhz, 0644, mhz_show, mhz_store);
static struct kobj_attribute a_bluv = __ATTR(bl_uv, 0644, uv_show, uv_store);
static struct kobj_attribute a_lluv = __ATTR(ll_uv, 0644, uv_show, uv_store);
static struct attribute *attrs[] = { &a_ll.attr, &a_bl.attr, &a_cci.attr, &a_bluv.attr, &a_lluv.attr, NULL };
static const struct attribute_group grp = { .attrs = attrs };

static int __init cpuoc_init(void)
{
	int ret;

	int i;

	for (i = 0; i < ARRAY_SIZE(rails); i++) {
		rails[i].c = regulator_get(NULL, rails[i].core);
		rails[i].s = regulator_get(NULL, rails[i].sram);
		if (IS_ERR(rails[i].c) || IS_ERR(rails[i].s))
			return -EPROBE_DEFER;
	}
	apm = ioremap(APMIXED_BASE, 0x1000);
	if (!apm)
		return -ENOMEM;
	kobj = kobject_create_and_add("vegas_cpuoc", kernel_kobj);
	if (!kobj) {
		iounmap(apm);
		return -ENOMEM;
	}
	ret = sysfs_create_group(kobj, &grp);
	if (ret) {
		kobject_put(kobj);
		iounmap(apm);
	}
	return ret;
}

static void __exit cpuoc_exit(void)
{
	int i;

	for (i = 0; i < ARRAY_SIZE(rails); i++) {
		regulator_put(rails[i].c);
		regulator_put(rails[i].s);
	}
	kobject_put(kobj);
	iounmap(apm);
}

module_init(cpuoc_init);
module_exit(cpuoc_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Experimental MT6835 CPU PLL override");
