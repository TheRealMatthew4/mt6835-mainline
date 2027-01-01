#!/bin/bash
# octest4.sh <seconds>: all cores and the GPU busy while the mode changes every 8 seconds between all four (kernel 7.4).
# cpustress and pyverify compare every result with one made at factory speed.
L=/root/octest4.log; O=/sys/kernel/vegas_cpuoc; CTL=vegas-gpu-turbo-ctl
say() { echo "$(date '+%-I:%M:%S %p') $*" >> $L; sync; }
hot() { m=0; for z in /sys/class/thermal/thermal_zone*; do case $(cat $z/type) in cpu*|soc*|gpu*) v=$(cat $z/temp 2>/dev/null); [ "${v:-0}" -gt $m ] && m=$v;; esac; done; echo $((m/1000)); }
charge() { cat /sys/class/power_supply/battery/capacity 2>/dev/null || cat /sys/class/power_supply/*/capacity | head -1; }
stop() { kill $(jobs -p) 2>/dev/null; $CTL normal >/dev/null 2>&1; rm -f /run/vegas-nosleep; }
trap 'say "stopped from outside"; stop; exit 1' TERM INT
touch /run/vegas-nosleep
dumps=$(ls /var/lib/systemd/coredump | wc -l); oops=$(dmesg | grep -ciE "oops|BUG:|internal error|undefined instruction"); t0=$(date +%s)
secs=$1; seq=(turbo ultra normal ultra saver ultra turbo saver normal turbo saver ultra normal); sw=0; top=0; bad=""
echo "=== $(date) $(uname -rv) battery $(charge) %, $(hot) C, plan $*" >> $L
$CTL turbo >/dev/null 2>&1; sleep 3
say "turbo: big=$(cut -d' ' -f1 $O/bl_mhz) MHz $(cut -d' ' -f1 $O/bl_uv) uV offset=$(cat /run/vegas-cpu-offset) guard=$(systemctl is-active vegas-cpu-guard)"
/root/cpustress $secs 0 0 1 2 3 4 5 6 7 > /tmp/oc-math.out 2>&1 & p1=$!
python3 /root/pyverify.py $secs 0 6 > /tmp/oc-py6.out 2>&1 & p2=$!
python3 /root/pyverify.py $secs 1 7 > /tmp/oc-py7.out 2>&1 & p3=$!
python3 /root/gpucheck.py $secs > /tmp/oc-gpu.out 2>&1 & p4=$!
want=turbo; next=0
while kill -0 $p1 2>/dev/null; do
  n=$(($(date +%s)-t0)); w=${seq[$(((n/8)%${#seq[@]}))]}
  [ $n -ge $((secs-6)) ] && w=$want
  if [ $w != $want ]; then $CTL $w >/dev/null 2>&1; want=$w; sw=$((sw+1)); fi
  t=$(hot); [ $t -gt $top ] && top=$t
  if [ $n -ge $next ]; then next=$((n+30)); say "  $((n/60))m$((n%60))s $want big=$(cut -c1-4 $O/bl_mhz) uv=$(cut -c1-6 $O/bl_uv) ll=$(cut -c1-4 $O/ll_mhz) gpu=$(($(cat /sys/class/devfreq/13000000.gpu/cur_freq)/1000000)) ${t}C battery=$(charge) switches=$sw"; fi
  [ $t -ge 90 ] && { bad="too hot, $t C"; break; }
  [ $(charge) -lt 25 ] && { bad="battery low"; break; }
  [ "$($CTL get)" != $want ] && { bad="the guard ended the overclock"; break; }
  sleep 2
done
[ -n "$bad" ] && { say "ENDED EARLY: $bad"; kill $p1 $p2 $p3 $p4 2>/dev/null; }
wait
say "math: $(tail -1 /tmp/oc-math.out)"; say "py6: $(tail -1 /tmp/oc-py6.out) | py7: $(tail -1 /tmp/oc-py7.out)"
say "$(tail -1 /tmp/oc-gpu.out)"; say "switches=$sw hottest=${top}C new dumps=$(($(ls /var/lib/systemd/coredump | wc -l)-dumps)) kernel errors=$(($(dmesg | grep -ciE "oops|BUG:|internal error|undefined instruction")-oops)) battery $(charge) %"
journalctl -t vegas-perf --since "@$t0" --no-pager -o cat | sort | uniq -c | sort -rn | head -6 >> $L
stop; sleep 3; say "=== done: mode $($CTL get), big=$(cut -c1-4 $O/bl_mhz) governor $(cat /sys/devices/system/cpu/cpufreq/policy6/scaling_governor)"
