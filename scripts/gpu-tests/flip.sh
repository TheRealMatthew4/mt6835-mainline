#!/bin/sh
# DVFS torture: change the GPU clock every 0.5 s while it is busy
D=/sys/class/devfreq/13000000.gpu; n=0
end=$(( $(date +%s) + $1 ))
while [ $(date +%s) -lt $end ]; do
  for f in 1700000000 700000000 1500000000 390000000 1100000000 1600000000; do
    echo 390000000 > $D/min_freq; echo $f > $D/max_freq; echo $f > $D/min_freq; n=$((n+1)); sleep 0.5
  done
done
echo "flips=$n"
