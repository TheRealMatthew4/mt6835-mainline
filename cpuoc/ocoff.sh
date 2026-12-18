#!/bin/sh
# Offset-method OC test: ocoff.sh <secs> <bl_mhz> <big_offset_steps>
secs=$1; bl=$2; off=$3
L=/root/ocoff.log; O=/sys/kernel/vegas_cpuoc; P=/sys/devices/system/cpu/cpufreq
R=/sys/kernel/debug/regulator/regulator_summary
[ -d $O ] || insmod /root/vegas_cpuoc.ko
g() { grep " mt6377_$1 " $R | tr -s " " | cut -d" " -f7; }
tmax() { m=0; for z in /sys/class/thermal/thermal_zone*; do t=$(cat $z/temp); [ $t -gt $m ] && m=$t; done; echo $m; }
eem() { insmod /root/eemoff.ko send=1 cmd=11 a0=1 a1=$1 2>/dev/null; }
restore() { [ $(cut -d' ' -f1 $O/bl_mhz) -gt 2410 ] && echo 2400 > $O/bl_mhz; sleep 0.2; eem 0; for p in $P/policy*; do echo schedutil > $p/scaling_governor; done; }
for p in $P/policy*; do echo performance > $p/scaling_governor; cat $p/cpuinfo_max_freq > $p/scaling_max_freq; done
sleep 1
eem $off; sleep 0.5
echo "$(date +%T) START ${secs}s bl=$bl off=$off idle vbig=$(g vbuck1) sram=$(g vsram_proc1)" >> $L; sync
echo $bl > $O/bl_mhz || { echo "$(date +%T) set failed" >> $L; restore; exit 1; }
echo "$(date +%T)   clock now $(cat $O/bl_mhz)" >> $L; sync
/root/cpustress $secs 0 0 1 2 3 4 5 6 7 > /tmp/oc.out 2>&1 &
pid=$!; hot=0; n=0
while kill -0 $pid 2>/dev/null; do
  sleep 5; n=$((n+1)); t=$(tmax)
  [ $t -gt 80000 ] && { hot=$t; kill $pid; }
  [ $((n % 2)) -eq 0 ] && { echo "$(date +%T)   t=$t bl=$(cut -c1-4 $O/bl_mhz) vbig=$(g vbuck1) sram=$(g vsram_proc1)" >> $L; sync; }
done
wait $pid
echo "$(date +%T) END bl=$bl off=$off: $(tail -1 /tmp/oc.out) maxtemp=$(tmax) hot=$hot" >> $L; sync
restore
echo "$(date +%T) restored vbig=$(g vbuck1)" >> $L; sync
