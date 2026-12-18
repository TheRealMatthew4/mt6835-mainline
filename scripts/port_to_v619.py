#!/usr/bin/env python3
"""
Port MT6835 GPL clock and pinctrl drivers + dt-bindings into mainline Linux v6.19.
"""
import os
import re
from collections import defaultdict

ROOT = "$HOME/mt6835-mainline"
REF = os.path.join(ROOT, "gpl-reference")
LINUX = os.path.join(ROOT, "linux")


def write_file(path: str, content: str):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(content)
    print(f"Wrote {path} ({len(content)} bytes)")


def port_headers():
    # 1. Clock dt-bindings header
    clk_h = open(os.path.join(REF, "mt6835-clk.h")).read()
    write_file(os.path.join(LINUX, "include/dt-bindings/clock/mediatek,mt6835-clk.h"), clk_h)

    # 2. Pinctrl dt-bindings header
    pin_h = open(os.path.join(REF, "mt6835-pinfunc.h")).read()
    write_file(os.path.join(LINUX, "include/dt-bindings/pinctrl/mt6835-pinfunc.h"), pin_h)


def generate_pinctrl_mtk_mt6835_h():
    pin_h = open(os.path.join(REF, "mt6835-pinfunc.h")).read()
    pins = defaultdict(list)
    pat = re.compile(r'#define\s+PINMUX_GPIO(\d+)__FUNC_([A-Za-z0-9_]+)\s+\(MTK_PIN_NO\(\1\)\s*\|\s*(\d+)\)')
    for m in pat.finditer(pin_h):
        pin_no = int(m.group(1))
        func_name = m.group(2)
        func_idx = int(m.group(3))
        pins[pin_no].append((func_idx, func_name))

    assert len(pins) == 193, f"Expected 193 pins (0..192), got {len(pins)}"

    out = [
        "/* SPDX-License-Identifier: GPL-2.0 */",
        "/*",
        " * Copyright (C) 2022 MediaTek Inc.",
        " * Generated from dt-bindings/pinctrl/mt6835-pinfunc.h for mainline pinctrl-paris.",
        " */",
        "#ifndef __PINCTRL_MTK_MT6835_H",
        "#define __PINCTRL_MTK_MT6835_H",
        "",
        '#include "pinctrl-paris.h"',
        "",
        "static const struct mtk_pin_desc mtk_pins_mt6835[] = {",
    ]
    for p in range(193):
        funcs = sorted(pins[p], key=lambda x: x[0])
        out.append("\tMTK_PIN(")
        out.append(f'\t\t{p}, "GPIO{p}",')
        out.append(f"\t\tMTK_EINT_FUNCTION(0, {p}),")
        out.append("\t\tDRV_GRP4,")
        for idx, (f_idx, f_name) in enumerate(funcs):
            comma = "," if idx < len(funcs) - 1 else ""
            out.append(f'\t\tMTK_FUNCTION({f_idx}, "{f_name}"){comma}')
        out.append("\t),")
    out.append("};")
    out.append("")
    out.append("#endif /* __PINCTRL_MTK_MT6835_H */")
    out.append("")
    write_file(os.path.join(LINUX, "drivers/pinctrl/mediatek/pinctrl-mtk-mt6835.h"), "\n".join(out))


def port_pinctrl_mt6835_c():
    src = open(os.path.join(REF, "pinctrl-mt6835.c")).read()

    # Keep everything up to mt6835_eh_pin_pinmux_list (all pin range tables & pull_type intact!)
    marker_eh_range = "static const struct mtk_pin_field_calc mt6835_pin_eh_range[]"
    marker_rsel = "static const struct mtk_pin_field_calc mt6835_pin_rsel_range[]"
    marker_eh_list = "static const struct mtk_eh_pin_pinmux mt6835_eh_pin_pinmux_list[]"

    # Remove unused mt6835_pin_eh_range (downstream-only PINCTRL_PIN_REG_DRV_EH) to avoid unused-variable warning
    i1 = src.index(marker_eh_range)
    i2 = src.index(marker_rsel)
    src = src[:i1] + src[i2:]

    # Replace everything from mt6835_eh_pin_pinmux_list to EOF with clean v6.19 pinctrl-paris boilerplate
    i3 = src.index(marker_eh_list)
    head = src[:i3]

    # Add linux/platform_device.h and linux/pm.h includes cleanly
    head = head.replace(
        "#include <linux/module.h>",
        "#include <linux/module.h>\n#include <linux/of.h>\n#include <linux/platform_device.h>\n#include <linux/pm.h>",
    )

    tail = """static const char * const mt6835_pinctrl_register_base_names[] = {
	"gpio",
	"iocfg_lm",
	"iocfg_rb",
	"iocfg_bl",
	"iocfg_bm",
	"iocfg_br",
	"iocfg_lt",
	"iocfg_rm",
	"iocfg_rt",
};

static const struct mtk_pin_reg_calc mt6835_reg_cals[PINCTRL_PIN_REG_MAX] = {
	[PINCTRL_PIN_REG_MODE] = MTK_RANGE(mt6835_pin_mode_range),
	[PINCTRL_PIN_REG_DIR] = MTK_RANGE(mt6835_pin_dir_range),
	[PINCTRL_PIN_REG_DI] = MTK_RANGE(mt6835_pin_di_range),
	[PINCTRL_PIN_REG_DO] = MTK_RANGE(mt6835_pin_do_range),
	[PINCTRL_PIN_REG_SR] = MTK_RANGE(mt6835_pin_dir_range),
	[PINCTRL_PIN_REG_SMT] = MTK_RANGE(mt6835_pin_smt_range),
	[PINCTRL_PIN_REG_IES] = MTK_RANGE(mt6835_pin_ies_range),
	[PINCTRL_PIN_REG_PU] = MTK_RANGE(mt6835_pin_pu_range),
	[PINCTRL_PIN_REG_PD] = MTK_RANGE(mt6835_pin_pd_range),
	[PINCTRL_PIN_REG_DRV] = MTK_RANGE(mt6835_pin_drv_range),
	[PINCTRL_PIN_REG_PUPD] = MTK_RANGE(mt6835_pin_pupd_range),
	[PINCTRL_PIN_REG_R0] = MTK_RANGE(mt6835_pin_r0_range),
	[PINCTRL_PIN_REG_R1] = MTK_RANGE(mt6835_pin_r1_range),
	[PINCTRL_PIN_REG_RSEL] = MTK_RANGE(mt6835_pin_rsel_range),
};

static const struct mtk_pin_soc mt6835_data = {
	.reg_cal = mt6835_reg_cals,
	.pins = mtk_pins_mt6835,
	.npins = ARRAY_SIZE(mtk_pins_mt6835),
	.ngrps = ARRAY_SIZE(mtk_pins_mt6835),
	.nfuncs = 8,
	.gpio_m = 0,
	.base_names = mt6835_pinctrl_register_base_names,
	.nbase_names = ARRAY_SIZE(mt6835_pinctrl_register_base_names),
	.pull_type = mt6835_pull_type,
	.bias_set_combo = mtk_pinconf_bias_set_combo,
	.bias_get_combo = mtk_pinconf_bias_get_combo,
	.adv_drive_get = mtk_pinconf_adv_drive_get_raw,
	.adv_drive_set = mtk_pinconf_adv_drive_set_raw,
};

static const struct of_device_id mt6835_pinctrl_of_match[] = {
	{ .compatible = "mediatek,mt6835-pinctrl", .data = &mt6835_data },
	{ }
};
MODULE_DEVICE_TABLE(of, mt6835_pinctrl_of_match);

static struct platform_driver mt6835_pinctrl_driver = {
	.driver = {
		.name = "mt6835-pinctrl",
		.of_match_table = mt6835_pinctrl_of_match,
		.pm = pm_sleep_ptr(&mtk_paris_pinctrl_pm_ops),
	},
	.probe = mtk_paris_pinctrl_probe,
};

static int __init mt6835_pinctrl_init(void)
{
	return platform_driver_register(&mt6835_pinctrl_driver);
}
arch_initcall(mt6835_pinctrl_init);

MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("MediaTek MT6835 Pinctrl Driver");
"""
    write_file(os.path.join(LINUX, "drivers/pinctrl/mediatek/pinctrl-mt6835.c"), head + tail)


def port_clk_simple_file(src_name: str, dst_name: str, drv_name: str, desc_str: str):
    src = open(os.path.join(REF, src_name)).read()

    # Update header include to mainline dt-bindings path & drop of_device.h
    src = src.replace("#include <linux/of_device.h>\n", "#include <linux/of.h>\n")
    src = src.replace("#include <dt-bindings/clock/mt6835-clk.h>",
                      "#include <dt-bindings/clock/mediatek,mt6835-clk.h>")

    # Remove MT_CCF_BRINGUP / INV_OFS / INV_BIT unused defines
    src = re.sub(r'#define MT_CCF_BRINGUP.*\n', '', src)
    src = re.sub(r'/\* Regular Number Definition \*/\n#define INV_OFS.*\n#define INV_BIT.*\n', '', src)

    # Replace .num_clks = CLK_*_NR_CLK with ARRAY_SIZE(<clks_name>) so mtk_clk_simple_probe sizes exact array
    src = re.sub(
        r'(\.clks\s*=\s*([a-z0-9_]+),\s*\n\s*\.num_clks\s*=\s*)CLK_[A-Z0-9_]+_NR_CLK,',
        r'\1ARRAY_SIZE(\2),',
        src,
    )

    # Replace probe function and platform_driver tail cleanly
    m = re.search(r'static const struct of_device_id\s+([a-z0-9_]+)\[\]\s*=\s*\{.*?\};', src, re.S)
    assert m, f"of_device_id not found in {src_name}"
    of_table_end = m.end()
    of_table_name = m.group(1)

    body = src[:of_table_end]
    tail = f"""
MODULE_DEVICE_TABLE(of, {of_table_name});

static struct platform_driver {drv_name}_drv = {{
	.probe = mtk_clk_simple_probe,
	.remove = mtk_clk_simple_remove,
	.driver = {{
		.name = "{drv_name.replace('_', '-')}",
		.of_match_table = {of_table_name},
	}},
}};
module_platform_driver({drv_name}_drv);

MODULE_DESCRIPTION("{desc_str}");
MODULE_LICENSE("GPL");
"""
    write_file(os.path.join(LINUX, "drivers/clk/mediatek", dst_name), body + tail)


def port_clk_mt6835_c():
    src = open(os.path.join(REF, "clk-mt6835.c")).read()

    # Replace header includes
    old_inc = """#include <linux/clk.h>
#include <linux/delay.h>
#include <linux/mfd/syscon.h>
#include <linux/module.h>
#include <linux/of.h>
#include <linux/of_address.h>
#include <linux/of_device.h>
#include <linux/platform_device.h>
#include <linux/slab.h>

#include "clk-mtk.h"
#include "clk-mux.h"
#include "clk-gate.h"

#include <dt-bindings/clock/mt6835-clk.h>"""

    new_inc = """#include <linux/clk-provider.h>
#include <linux/module.h>
#include <linux/of.h>
#include <linux/platform_device.h>

#include "clk-gate.h"
#include "clk-mtk.h"
#include "clk-mux.h"
#include "clk-pll.h"

#include <dt-bindings/clock/mediatek,mt6835-clk.h>"""
    assert old_inc in src, "Expected include block not found in clk-mt6835.c"
    src = src.replace(old_inc, new_inc)

    # Set MT_CCF_BRINGUP to 0 and keep PLL/MUX disable flags clean
    src = src.replace("#define MT_CCF_BRINGUP\t\t1", "#define MT_CCF_BRINGUP\t\t0")

    # Replace MUX_CLR_SET(...) with MUX_CLR_SET_UPD(..., -1, -1) (v6.19 clk-mux.c skips upd when upd_shift < 0)
    src = re.sub(
        r'MUX_CLR_SET\(([^;]+?),\s*1/\*\s*width\s*\*/\)',
        r'MUX_CLR_SET_UPD(\1, 1/* width */, -1, -1)',
        src,
    )

    # Replace everything from "enum subsys_id" onward with clean v6.19 apmixed + topckgen + vlp_cksys code
    idx_subsys = src.index("enum subsys_id {")
    idx_plls_start = src.index("static const struct mtk_pll_data apmixed_plls[] = {")
    idx_plls_end = src.index("static int clk_mt6835_pll_registration(")

    prefix = src[:idx_subsys]
    plls_array = src[idx_plls_start:idx_plls_end]

    mid_and_tail = """#define MT6835_PLL_FMAX\t\t(3800UL * MHZ)
#define MT6835_PLL_FMIN\t\t(1500UL * MHZ)
#define MT6835_INTEGER_BITS\t8

#define PLL(_id, _name, _reg, _en_reg, _en_mask, _pll_en_bit,\t\t\\
\t\t\t_pwr_reg, _flags, _rst_bar_mask,\t\t\\
\t\t\t_pd_reg, _pd_shift, _tuner_reg,\t\t\t\\
\t\t\t_tuner_en_reg, _tuner_en_bit,\t\t\t\\
\t\t\t_pcw_reg, _pcw_shift, _pcwbits) {\t\t\\
\t\t.id = _id,\t\t\t\t\t\t\\
\t\t.name = _name,\t\t\t\t\t\t\\
\t\t.reg = _reg,\t\t\t\t\t\t\\
\t\t.en_reg = _en_reg,\t\t\t\t\t\\
\t\t.en_mask = _en_mask,\t\t\t\t\t\\
\t\t.pll_en_bit = _pll_en_bit,\t\t\t\t\\
\t\t.pwr_reg = _pwr_reg,\t\t\t\t\t\\
\t\t.flags = _flags,\t\t\t\t\t\\
\t\t.rst_bar_mask = _rst_bar_mask,\t\t\t\t\\
\t\t.fmax = MT6835_PLL_FMAX,\t\t\t\t\\
\t\t.fmin = MT6835_PLL_FMIN,\t\t\t\t\\
\t\t.pd_reg = _pd_reg,\t\t\t\t\t\\
\t\t.pd_shift = _pd_shift,\t\t\t\t\t\\
\t\t.tuner_reg = _tuner_reg,\t\t\t\t\\
\t\t.tuner_en_reg = _tuner_en_reg,\t\t\t\t\\
\t\t.tuner_en_bit = _tuner_en_bit,\t\t\t\t\\
\t\t.pcw_reg = _pcw_reg,\t\t\t\t\t\\
\t\t.pcw_shift = _pcw_shift,\t\t\t\t\\
\t\t.pcwbits = _pcwbits,\t\t\t\t\t\\
\t\t.pcwibits = MT6835_INTEGER_BITS,\t\t\t\\
\t}

""" + plls_array + """static const struct mtk_clk_desc topck_desc = {
	.factor_clks = top_divs,
	.num_factor_clks = ARRAY_SIZE(top_divs),
	.mux_clks = top_muxes,
	.num_mux_clks = ARRAY_SIZE(top_muxes),
	.composite_clks = top_composites,
	.num_composite_clks = ARRAY_SIZE(top_composites),
	.clk_lock = &mt6835_clk_lock,
};

static const struct mtk_clk_desc vlp_ck_desc = {
	.mux_clks = vlp_ck_muxes,
	.num_mux_clks = ARRAY_SIZE(vlp_ck_muxes),
	.clk_lock = &mt6835_clk_lock,
};

static int clk_mt6835_apmixed_probe(struct platform_device *pdev)
{
	struct clk_hw_onecell_data *clk_data;
	struct device_node *node = pdev->dev.of_node;
	int r;

	clk_data = mtk_alloc_clk_data(ARRAY_SIZE(apmixed_plls));
	if (!clk_data)
		return -ENOMEM;

	r = mtk_clk_register_plls(node, apmixed_plls, ARRAY_SIZE(apmixed_plls),
				  clk_data);
	if (r)
		goto free_apmixed_data;

	r = of_clk_add_hw_provider(node, of_clk_hw_onecell_get, clk_data);
	if (r)
		goto unregister_plls;

	platform_set_drvdata(pdev, clk_data);
	return 0;

unregister_plls:
	mtk_clk_unregister_plls(apmixed_plls, ARRAY_SIZE(apmixed_plls), clk_data);
free_apmixed_data:
	mtk_free_clk_data(clk_data);
	return r;
}

static void clk_mt6835_apmixed_remove(struct platform_device *pdev)
{
	struct device_node *node = pdev->dev.of_node;
	struct clk_hw_onecell_data *clk_data = platform_get_drvdata(pdev);

	of_clk_del_provider(node);
	mtk_clk_unregister_plls(apmixed_plls, ARRAY_SIZE(apmixed_plls), clk_data);
	mtk_free_clk_data(clk_data);
}

static const struct of_device_id of_match_clk_mt6835_apmixed[] = {
	{ .compatible = "mediatek,mt6835-apmixedsys" },
	{ /* sentinel */ }
};
MODULE_DEVICE_TABLE(of, of_match_clk_mt6835_apmixed);

static struct platform_driver clk_mt6835_apmixed_drv = {
	.probe = clk_mt6835_apmixed_probe,
	.remove = clk_mt6835_apmixed_remove,
	.driver = {
		.name = "clk-mt6835-apmixed",
		.of_match_table = of_match_clk_mt6835_apmixed,
	},
};

static const struct of_device_id of_match_clk_mt6835_top[] = {
	{ .compatible = "mediatek,mt6835-topckgen", .data = &topck_desc },
	{ .compatible = "mediatek,mt6835-vlp_cksys", .data = &vlp_ck_desc },
	{ /* sentinel */ }
};
MODULE_DEVICE_TABLE(of, of_match_clk_mt6835_top);

static struct platform_driver clk_mt6835_top_drv = {
	.probe = mtk_clk_simple_probe,
	.remove = mtk_clk_simple_remove,
	.driver = {
		.name = "clk-mt6835-top",
		.of_match_table = of_match_clk_mt6835_top,
	},
};

static struct platform_driver * const clk_mt6835_drivers[] = {
	&clk_mt6835_apmixed_drv,
	&clk_mt6835_top_drv,
};

static int __init clk_mt6835_init(void)
{
	return platform_register_drivers(clk_mt6835_drivers,
					 ARRAY_SIZE(clk_mt6835_drivers));
}

static void __exit clk_mt6835_exit(void)
{
	platform_unregister_drivers(clk_mt6835_drivers,
				    ARRAY_SIZE(clk_mt6835_drivers));
}

module_init(clk_mt6835_init);
module_exit(clk_mt6835_exit);

MODULE_DESCRIPTION("MediaTek MT6835 apmixedsys, topckgen, and vlp_cksys clock driver");
MODULE_LICENSE("GPL");
"""
    write_file(os.path.join(LINUX, "drivers/clk/mediatek/clk-mt6835.c"), prefix + mid_and_tail)


def patch_kconfig_and_makefiles():
    # 1. drivers/clk/mediatek/Kconfig
    clk_kc = os.path.join(LINUX, "drivers/clk/mediatek/Kconfig")
    s = open(clk_kc).read()
    if "COMMON_CLK_MT6835" not in s:
        block = """
config COMMON_CLK_MT6835
	tristate "Clock driver for MediaTek MT6835"
	depends on ARCH_MEDIATEK || COMPILE_TEST
	select COMMON_CLK_MEDIATEK
	default ARCH_MEDIATEK
	help
	  This driver supports MediaTek MT6835 basic clocks (apmixedsys,
	  topckgen, and vlp_cksys).

config COMMON_CLK_MT6835_BUS
	tristate "Clock driver for MediaTek MT6835 infracfg_ao"
	depends on COMMON_CLK_MT6835
	default COMMON_CLK_MT6835
	help
	  This driver supports MediaTek MT6835 infracfg_ao clocks.

config COMMON_CLK_MT6835_PERI
	tristate "Clock driver for MediaTek MT6835 pericfg_ao and imp_iic_wrap"
	depends on COMMON_CLK_MT6835
	default COMMON_CLK_MT6835
	help
	  This driver supports MediaTek MT6835 pericfg_ao and I2C wrap clocks.

config COMMON_CLK_MT6835_MMSYS
	tristate "Clock driver for MediaTek MT6835 mmsys and mminfra"
	depends on COMMON_CLK_MT6835
	default COMMON_CLK_MT6835
	help
	  This driver supports MediaTek MT6835 display/mmsys clocks.

endmenu"""
        assert s.rstrip().endswith("endmenu")
        s = s.rstrip()[:-len("endmenu")] + block + "\n"
        write_file(clk_kc, s)

    # 2. drivers/clk/mediatek/Makefile
    clk_mk = os.path.join(LINUX, "drivers/clk/mediatek/Makefile")
    s = open(clk_mk).read()
    if "CONFIG_COMMON_CLK_MT6835" not in s:
        s += """obj-$(CONFIG_COMMON_CLK_MT6835) += clk-mt6835.o
obj-$(CONFIG_COMMON_CLK_MT6835_BUS) += clk-mt6835-bus.o
obj-$(CONFIG_COMMON_CLK_MT6835_PERI) += clk-mt6835-peri.o
obj-$(CONFIG_COMMON_CLK_MT6835_MMSYS) += clk-mt6835-mmsys.o
"""
        write_file(clk_mk, s)

    # 3. drivers/pinctrl/mediatek/Kconfig
    pin_kc = os.path.join(LINUX, "drivers/pinctrl/mediatek/Kconfig")
    s = open(pin_kc).read()
    if "PINCTRL_MT6835" not in s:
        block = """
config PINCTRL_MT6835
	tristate "MediaTek MT6835 pin control"
	depends on OF
	depends on ARM64 || COMPILE_TEST
	default ARM64 && ARCH_MEDIATEK
	select PINCTRL_PARIS
	help
	  Say yes here to support pin control on MediaTek MT6835 SoCs.

endmenu"""
        assert s.rstrip().endswith("endmenu")
        s = s.rstrip()[:-len("endmenu")] + block + "\n"
        write_file(pin_kc, s)

    # 4. drivers/pinctrl/mediatek/Makefile
    pin_mk = os.path.join(LINUX, "drivers/pinctrl/mediatek/Makefile")
    s = open(pin_mk).read()
    if "CONFIG_PINCTRL_MT6835" not in s:
        s += "obj-$(CONFIG_PINCTRL_MT6835)\t\t+= pinctrl-mt6835.o\n"
        write_file(pin_mk, s)


def main():
    port_headers()
    generate_pinctrl_mtk_mt6835_h()
    port_pinctrl_mt6835_c()
    port_clk_mt6835_c()
    port_clk_simple_file("clk-mt6835-bus.c", "clk-mt6835-bus.c", "clk_mt6835_bus",
                         "MediaTek MT6835 infracfg_ao clock driver")
    port_clk_simple_file("clk-mt6835-peri.c", "clk-mt6835-peri.c", "clk_mt6835_peri",
                         "MediaTek MT6835 pericfg_ao and imp_iic_wrap clock driver")
    port_clk_simple_file("clk-mt6835-mmsys.c", "clk-mt6835-mmsys.c", "clk_mt6835_mmsys",
                         "MediaTek MT6835 mmsys and mminfra clock driver")
    patch_kconfig_and_makefiles()
    print("DONE porting clk-mt6835* and pinctrl-mt6835 into Linux v6.19!")


if __name__ == "__main__":
    main()
