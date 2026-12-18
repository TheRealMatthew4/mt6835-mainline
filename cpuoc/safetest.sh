#!/bin/sh
# safetest.sh <safe 0|1> : retune big PLL idle, then under load
L=/root/safetest.log; O=/sys/kernel/vegas_cpuoc; P=/sys/devices/system/cpu/cpufreq
lsmod | grep -q vegas_cpuoc || insmod /lib/modules/6.19.0-dirty/extra/vegas_cpuoc.ko
echo $1 > /sys/module/vegas_cpuoc/parameters/safe
for p in policy0 policy6; do echo performance > $P/$p/scaling_governor; cat $P/$p/cpuinfo_max_freq > $P/$p/scaling_max_freq; done
sleep 1.5
echo "=== safetest safe=$1 $(date) mux: $(cat $O/mux)" >> $L; sync
toggle() { n=0; end=$(( $(date +%s) + $2 )); while [ $(date +%s) -lt $end ]; do echo $1 > $O/bl_mhz || { echo "set $1 failed" >> $L; break; }; sleep 0.2; echo 2400 > $O/bl_mhz; sleep 0.2; n=$((n+2)); [ $((n % 40)) -eq 0 ] && { echo "$(date +%T)   $n switches ok" >> $L; sync; }; done; echo "$(date +%T) $3: $n switches, now $(cut -d' ' -f1 $O/bl_mhz) mux $(cat $O/mux)" >> $L; sync; }
i=0; while [ $i -lt 25 ]; do echo 2500 > $O/bl_mhz; echo 2400 > $O/bl_mhz; i=$((i+1)); done
echo "$(date +%T) A idle: 50 switches ok, bl=$(cut -d' ' -f1 $O/bl_mhz)" >> $L; sync
/root/cpustress 40 0 6 7 > /tmp/st.out 2>&1 & pid=$!
sleep 2; toggle 2500 35 "B load 2400<->2500"
wait $pid; echo "$(date +%T) B stress: $(tail -1 /tmp/st.out)" >> $L; sync
/root/cpustress 40 0 6 7 > /tmp/st.out 2>&1 & pid=$!
sleep 2; toggle 2700 35 "C load 2400<->2700"
wait $pid; echo "$(date +%T) C stress: $(tail -1 /tmp/st.out)" >> $L; sync
echo 2400 > $O/bl_mhz; for p in policy0 policy6; do echo schedutil > $P/$p/scaling_governor; done
echo "$(date +%T) DONE" >> $L; sync
