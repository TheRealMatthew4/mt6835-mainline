#!/bin/sh
# Long all-core test: cpulong.sh <secs> <bl_mhz> <bl_uv> <ll_mhz>
secs=$1; bl=$2; uv=$3; ll=$4
L=/root/cpuoc.log; O=/sys/kernel/vegas_cpuoc; P=/sys/devices/system/cpu/cpufreq
[ -d $O ] || insmod /root/vegas_cpuoc.ko
tmax() { m=0; for z in /sys/class/thermal/thermal_zone*; do t=$(cat $z/temp); [ $t -gt $m ] && m=$t; done; echo $m; }
restore() { echo 2400 > $O/bl_mhz; echo 2000 > $O/ll_mhz; echo 800000 > $O/bl_uv; for p in $P/policy*; do echo schedutil > $p/scaling_governor; done; }
for p in $P/policy*; do echo performance > $p/scaling_governor; cat $p/cpuinfo_max_freq > $p/scaling_max_freq; done
sleep 1
echo $uv > $O/bl_uv && echo $bl > $O/bl_mhz && echo $ll > $O/ll_mhz || { echo "$(date +%T) LONG set failed" >> $L; restore; exit 1; }
echo "$(date +%T) LONG START ${secs}s bl=$(cat $O/bl_mhz) $(cat $O/bl_uv) ll=$(cat $O/ll_mhz)" >> $L; sync
/root/cpustress $secs 6 0 1 2 3 4 5 6 7 > /tmp/cl.out 2>&1 &
pid=$!; hot=0; n=0
while kill -0 $pid 2>/dev/null; do
  sleep 5; n=$((n+1)); t=$(tmax)
  [ $t -gt 80000 ] && { hot=$t; kill $pid; }
  [ $((n % 6)) -eq 0 ] && { echo "$(date +%T)   t=$t bl=$(cut -c1-4 $O/bl_mhz) uv=$(cut -c1-6 $O/bl_uv) ll=$(cut -c1-4 $O/ll_mhz)" >> $L; sync; }
done
wait $pid
echo "$(date +%T) LONG END: $(tail -1 /tmp/cl.out) maxtemp=$(tmax) hot=$hot" >> $L; sync
restore
echo "$(date +%T) LONG restored" >> $L; sync
