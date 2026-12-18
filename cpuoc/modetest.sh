#!/bin/sh
L=/root/modetest.log; O=/sys/kernel/vegas_cpuoc; P=/sys/devices/system/cpu/cpufreq
st() { echo "$(date +%T) $1 big=$(cut -d' ' -f1 $O/bl_mhz 2>/dev/null) uv=$(cut -d' ' -f1 $O/bl_uv 2>/dev/null) little=$(cut -d' ' -f1 $O/ll_mhz 2>/dev/null) gov=$(cat $P/policy6/scaling_governor) boost=$(cat /run/vegas-cpu-boost 2>/dev/null || echo -) dot=$(runuser -u alarm -- vegas-perf-dot | cut -d'"' -f8) t=$(cat /sys/class/thermal/thermal_zone*/temp | sort -n | tail -1)" >> $L; sync; }
m() { runuser -u alarm -- /usr/local/bin/vegas-gpu-turbo $1 >/dev/null 2>&1; sleep 1; st "$2 $1"; }
echo "=== modetest $(date) $(uname -v | cut -c1-4)" >> $L
for x in saver ultra saver turbo ultra turbo normal ultra saver normal; do m $x idle; done
/root/cpustress 70 6 0 1 2 3 4 5 6 7 > /tmp/mt.out 2>&1 & pid=$!
sleep 2; for x in turbo ultra normal ultra saver ultra turbo saver normal turbo ultra normal; do m $x load; done
wait $pid; echo "$(date +%T) load phase: $(tail -1 /tmp/mt.out)" >> $L; sync
m ultra soak
/root/cpustress 600 6 0 1 2 3 4 5 6 7 > /tmp/mt.out 2>&1 & pid=$!
while kill -0 $pid 2>/dev/null; do sleep 60; st soak; done
wait $pid; echo "$(date +%T) soak: $(tail -1 /tmp/mt.out)" >> $L
m normal end; journalctl -t vegas-perf --since -15min -o cat | tail -5 >> $L; echo "=== done" >> $L; sync
