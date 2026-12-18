#!/bin/sh
# Big-core clock ladder at stock voltage: cpuladder.sh <bl|ll> <secs> <MHz>...
which=$1; secs=$2; shift 2
L=/root/cpuoc.log; O=/sys/kernel/vegas_cpuoc; P=/sys/devices/system/cpu/cpufreq
[ -d $O ] || insmod /root/vegas_cpuoc.ko
if [ $which = bl ]; then cpus="6 7"; ref=0; zone=cpu-big; stock=2400; else cpus="0 1 2 3 4 5"; ref=6; zone=cpu-little; stock=2000; fi
tmax() { m=0; for z in /sys/class/thermal/thermal_zone*; do case $(cat $z/type) in $zone*) t=$(cat $z/temp); [ $t -gt $m ] && m=$t;; esac; done; echo $m; }
for p in $P/policy*; do echo performance > $p/scaling_governor; cat $p/cpuinfo_max_freq > $p/scaling_max_freq; done
sleep 1
[ -n "$UV" ] && { echo $UV > $O/${which}_uv || { echo "$(date +%T) uv $UV refused" >> $L; exit 1; }; }
for f in "$@"; do
  echo $f > $O/${which}_mhz || { echo "$(date +%T) $which $f: set failed" >> $L; break; }
  echo "$(date +%T) $which START $f MHz ($(cat $O/${which}_mhz)) uv=$(cat $O/${which}_uv 2>/dev/null)" >> $L; sync
  /root/cpustress $secs $ref $cpus > /tmp/cs.out 2>&1 &
  pid=$!; hot=0
  while kill -0 $pid 2>/dev/null; do t=$(tmax); [ $t -gt 80000 ] && { hot=$t; kill $pid; }; sleep 2; done
  wait $pid; rc=$?
  echo "$(date +%T) $which END $f MHz: $(tail -1 /tmp/cs.out) maxtemp=$(tmax) hot=$hot still=$(cat $O/${which}_mhz) uv=$(cat $O/${which}_uv 2>/dev/null)" >> $L; sync
  [ $rc -ne 0 -o $hot -ne 0 ] && break
done
echo $stock > $O/${which}_mhz
[ -n "$UV" ] && { [ $which = bl ] && echo 800000 > $O/bl_uv || echo 775000 > $O/ll_uv; }
for p in $P/policy*; do echo schedutil > $p/scaling_governor; done
echo "$(date +%T) $which LADDER_DONE (restored $(cat $O/${which}_mhz))" >> $L; sync
