# Change log

Development has moved to Linux 7.4: https://github.com/TheRealMatthew4/mt6835-linux-7.4

## 2027-01-01 (CPU overclocking on 7.4)
- Turbo (2.7 GHz) and Ultra (2.9 GHz) passed their stress tests on Linux 7.4: 30 minutes with all cores busy, and 10 minutes with the GPU busy too while switching between all four modes. No wrong result, no crash. One phone. A long game on 7.4 is still to be tried.
- Added the tests (`cpuoc/octest3.sh`, `octest4.sh`, `gpucheck.py`, `pyverify.py`) and their logs. They expect `cpustress`, `pyverify.py`, `gpucheck.py` and `scripts/vegas-gpu-stress.py` in `/root` on the phone, and its `vegas-gpu-turbo-ctl`. An unstable overclock can freeze or restart the phone.

## 2027-01-01 (a night asleep)
- README: one whole night asleep on Linux 7.4 with cellular on: 57 % to 53 % in 10 hours 50 minutes (9:12 PM to 8:02 AM), about 0.4 % an hour, asleep 98.9 % of the time, in 21 sleeps with none failed, no restart and no kernel errors. One phone, one night, and the battery only reports whole percents.

## 2026-12-31 (CPU overclocking)
- Corrected the speeds: Turbo is 2.7 GHz and Ultra 2.9 GHz. The README still named 2.9 and 2.95 GHz, and 2.95 GHz was unstable. Not stress tested on 7.4 yet.

## 2026-12-31 (low battery)
- README: starting from fully off worked once; the low battery shutdown is on the list until a real run down.

## 2026-12-31 (eSIM and camera)
- README: the open list now says what works with eSIMs, and that the camera has no autofocus on 7.4.

## 2026-12-31 (status)
- README: the top now lists what works on Linux 7.4 and credits Haipeng Lin's MT6835 port. A new list says what is broken, unproven or missing. For a short time today the README called the phone fully functional; that was too strong.
- Added the fingerprint reader and emergency alerts to the table.
- The list no longer names the crash while reading the battery: it was fixed on 2026-12-24. The crash during start-up (seen once, 2026-12-24) was fixed on 2026-12-31 in `mt6835-linux-7.4`.
- Updated what is known about the crash on the first wake, and the longest sleep so far.

## 2026-12-29 (USB)
- README: on 7.4 a USB drive survives sleep, and a USB keyboard works.

## 2026-12-28 (FM radio, GPS)
- README: FM radio works on 7.4, and GPS found its position there.
- README: FM radio plays in stereo on 7.4.

## 2026-12-28 (charging)
- README: 30 W fast charging works on 7.4 as an experiment. The 7.4 kernel now charges the battery to its full 4.5 V.

## 2026-12-28 (USB drives)
- README: added USB drives, which work on 7.4. The fix for the crash when plugging one in is in mt6835-linux-7.4.
- The 7.4 kernel now includes FUSE, which Flatpak apps use to open files you pick.

## 2026-12-27 (modem starting)
- README: the note that the modem sometimes fails to start now says what protects against it, that all 52 logged starts on December 26–27 came up, and that starting from fully off is untested.

## 2026-12-27 (mobile data)
- Mobile data on 7.4: fixed page stalls and timeouts (driver change in mt6835-linux-7.4). Uploads are still slow.

## 2026-12-27
- Sleep with cellular on, 7.4: mobile data no longer wakes the phone, and it goes back to sleep after the modem's own wakes. A text and a call each woke it. Tested in sleeps of up to 10 minutes; battery drain not measured.
- README: says at the top that current work is on Linux 7.4.

## 2026-12-26 (video encoding)
- README: hardware video encoding and camera video recording now work on 7.4 (tried on one phone, recordings of a dark scene only).

## 2026-12-26
- README: hardware video decoding and 9 V charging now work on 7.4 (tried on one phone); video encoding does not yet.
- Linux 7.4 port status: most of the phone works, and deep sleep works, kinda. What is still unfinished or unproven is listed in the README; the fingerprint reader comes last.
- Cellular on 7.4: calls, texts and mobile data work both ways on Metro by T-Mobile (texts 2026-12-24, data and calls 2026-12-25), still buggy. Drivers are in mt6835-linux-7.4; apps, service and modem-setup in vegas-arch-linux.
- README: status, cellular and sleep sections brought up to date.

## 2026-12-23
- Licence files and notices; vendor firmware and its disassembly removed from the tree.
- Headphone jack working; deep sleep on 6.19 blocked on the display.

## 2026-12-22
- Camera: main, wide and front cameras, zoom, faster processing, colour tuning, webcam and Quick Settings controls.
- CPU overclocking documented (2.9 GHz).
- Display suspend and resume work; documentation.

## 2026-12-19 to 2026-12-20
- Camera bring-up investigation and diagnostics.
