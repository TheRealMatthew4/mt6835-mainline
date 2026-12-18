#!/bin/sh
for f in 1800 1850 1900 1950 2000; do
  python3 /root/vegas-gpu-stress.py $f 180 >/dev/null 2>&1 || { echo "STOP at $f rc=$?" >> /root/gpustress.log; break; }
done
echo LADDER_DONE >> /root/gpustress.log
