#!/bin/sh
# Does MCUPM leave the CPU rails/PLLs alone once cpufreq-hw is unbound (ENABLE=0)?
L=/root/handsoff.log; P=/sys/devices/system/cpu/cpufreq; O=/sys/kernel/vegas_cpuoc
R=/sys/kernel/debug/regulator/regulator_summary
v() { grep " $1 " $R | tr -s ' ' | cut -d' ' -f7; }
s() { echo "$(date +%T) $1 big=$(cut -d' ' -f1 $O/bl_mhz) little=$(cut -d' ' -f1 $O/ll_mhz) cci=$(cut -d' ' -f1 $O/cci_mhz) vbig=$(v mt6377_vbuck1) vsram1=$(v mt6377_vsram_proc1) vlittle=$(v mt6377_vbuck4) vsram2=$(v mt6377_vsram_proc2) t=$(cat /sys/class/thermal/thermal_zone*/temp | sort -n | tail -1)" >> $L; sync; }
echo "=== handsoff $(date)" >> $L
insmod /lib/modules/6.19.0-dirty/extra/vegas_cpuoc.ko 2>/dev/null
for p in policy0 policy6; do echo performance > $P/$p/scaling_governor; done; sleep 2
s "before unbind"
echo 11bc10.performance-controller > /sys/bus/platform/drivers/mtk-cpufreq-hw/unbind && echo "unbound: $(ls $P 2>/dev/null | tr '\n' ' ')" >> $L
for i in $(seq 15); do sleep 2; s idle; done
/root/cpustress 90 6 0 1 2 3 4 5 6 7 > /tmp/ho.out 2>&1 & pid=$!
while kill -0 $pid 2>/dev/null; do sleep 3; s load; done
echo "$(date +%T) stress: $(tail -1 /tmp/ho.out)" >> $L
for i in 1 2 3 4 5; do sleep 2; s after; done
echo "=== done (reboot to restore cpufreq)" >> $L; sync
