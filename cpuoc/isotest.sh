#!/bin/sh
# isotest.sh <volt|little|big3000> : one suspect under load, logged step by step
L=/root/isotest.log; O=/sys/kernel/vegas_cpuoc; P=/sys/devices/system/cpu/cpufreq
lsmod | grep -q vegas_cpuoc || insmod /lib/modules/6.19.0-dirty/extra/vegas_cpuoc.ko
echo 1 > /sys/module/vegas_cpuoc/parameters/safe
for p in policy0 policy6; do echo performance > $P/$p/scaling_governor; cat $P/$p/cpuinfo_max_freq > $P/$p/scaling_max_freq; done
sleep 1.5
echo "=== isotest $1 $(date) bl=$(cut -d' ' -f1 $O/bl_mhz) uv=$(cut -d' ' -f1 $O/bl_uv)" >> $L; sync
case $1 in
  volt)    cpus="6 7"; a="echo 900000 > $O/bl_uv"; b="echo 800000 > $O/bl_uv" ;;
  little)  cpus="0 1 2 3 4 5"; a="echo 2300 > $O/ll_mhz"; b="echo 2000 > $O/ll_mhz" ;;
  littleidle) cpus="6 7"; a="echo 2300 > $O/ll_mhz"; b="echo 2000 > $O/ll_mhz" ;;
  bigidle) cpus="0 1 2 3 4 5"; echo 900000 > $O/bl_uv; a="echo 3000 > $O/bl_mhz"; b="echo 2400 > $O/bl_mhz" ;;
  big3000) cpus="6 7"; echo 900000 > $O/bl_uv; a="echo 3000 > $O/bl_mhz"; b="echo 2400 > $O/bl_mhz" ;;
esac
ref=0; case $1 in little|bigidle) ref=6;; esac
/root/cpustress 40 $ref $cpus > /tmp/iso.out 2>&1 & pid=$!
sleep 2; n=0; end=$(( $(date +%s) + 30 ))
while [ $(date +%s) -lt $end ]; do
  eval "$a"; sleep 0.3; eval "$b"; sleep 0.3; n=$((n+2))
  echo "$(date +%T)   $n ok bl=$(cut -d' ' -f1 $O/bl_mhz) uv=$(cut -d' ' -f1 $O/bl_uv) ll=$(cut -d' ' -f1 $O/ll_mhz) lluv=$(cut -d' ' -f1 $O/ll_uv) cci=$(cut -d' ' -f1 $O/cci_mhz)" >> $L; sync
done
wait $pid; echo "$(date +%T) $1 RESULT: $n changes, $(tail -1 /tmp/iso.out)" >> $L
echo 2400 > $O/bl_mhz; echo 2000 > $O/ll_mhz; echo 800000 > $O/bl_uv
for p in policy0 policy6; do echo schedutil > $P/$p/scaling_governor; done
echo "$(date +%T) DONE" >> $L; sync
