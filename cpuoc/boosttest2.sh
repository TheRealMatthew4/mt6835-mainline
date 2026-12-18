#!/bin/sh
L=/root/boosttest2.log; P=/sys/devices/system/cpu/cpufreq; O=/sys/kernel/vegas_cpuoc
echo 1 > /sys/module/mediatek_cpufreq_hw/parameters/boost_trace
s() { echo "$(date +%T) $1 cur=$(cat $P/policy6/scaling_cur_freq) hw=$(cat $P/policy6/cpuinfo_cur_freq) uv=$(grep " mt6377_vbuck1 " /sys/kernel/debug/regulator/regulator_summary | tr -s " " | cut -d" " -f7) gov=$(cat $P/policy6/scaling_governor)" >> $L; sync; }
echo "=== boosttest2 $(date)" >> $L
echo 1 > $P/boost; echo ${MAXF:-3000000} > $P/policy6/scaling_max_freq
echo "boost=$(cat $P/boost) max=$(cat $P/policy6/scaling_max_freq)" >> $L
for i in 1 2 3; do sleep 1; s idle; done
/root/cpustress 20 0 6 7 > /tmp/b2.out 2>&1 &
for i in $(seq 20); do sleep 1; s load; done
wait; echo "steady: $(tail -1 /tmp/b2.out)" >> $L
for i in 1 2 3 4; do sleep 1; s after; done
e=0; for i in $(seq 30); do /root/cpustress 1 0 6 7 > /tmp/b2.out 2>&1 || e=$((e+1)); s "burst$i"; sleep 1; done
echo "bursts: 30 done, failed=$e" >> $L
echo 0 > $P/boost; sleep 1; s "boost off"
echo "=== done" >> $L; sync
