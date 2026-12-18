#!/bin/sh
for f in 1500 1700; do
  python3 /root/vegas-gpu-stress.py $f 1800 >/dev/null 2>&1 || { echo "SOAK STOP at $f rc=$?" >> /root/gpustress.log; break; }
done
echo SOAK_DONE >> /root/gpustress.log
