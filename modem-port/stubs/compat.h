/* Force-included into every modem-port file: secure-monitor call ids and small mainline compat shims. */
#ifndef VEGAS_MODEM_COMPAT_H
#define VEGAS_MODEM_COMPAT_H
#include <linux/arm-smccc.h>
#include <linux/version.h>
#include <linux/mm.h>
#include <linux/module.h>
#ifndef MTK_SIP_SMC_CMD
#define MTK_SIP_SMC_CMD(fn_id) ARM_SMCCC_CALL_VAL(ARM_SMCCC_FAST_CALL, ARM_SMCCC_SMC_64, ARM_SMCCC_OWNER_SIP, fn_id)
#endif
#define MTK_SIP_KERNEL_CCCI_CONTROL MTK_SIP_SMC_CMD(0x505) /* read from the 5.15 vendor ccci_md_all.ko: 0xC2000505 */
#define MTK_SIP_KERNEL_GET_RND MTK_SIP_SMC_CMD(0x20B)
#include <linux/sched/clock.h>
#include <linux/ktime.h>
#include <linux/hrtimer.h>
#include <linux/preempt.h>
#define local_clock() ktime_get_ns()
#define in_irq() in_hardirq()
#define mrdump_mini_add_extra_file(a, b, c, d) (0)
#define register_syscore_ops(x) do { } while (0)
#define gpio_set_debounce(a, b) (0)
#include <linux/vmalloc.h>
#include <linux/timer.h>
#include <linux/skbuff.h>
#define del_timer(t) timer_delete(t)
#define del_timer_sync(t) timer_delete_sync(t)
#define __skb_frag_set_page(f, p) skb_frag_fill_netmem_desc(f, page_to_netmem(p), 0, 0)
#endif
