# Phone tests to do together (6.19 mainline, build 40)

1. Battery unplug: unplug ~10 s, plug back in. Check status flips Charging -> Discharging -> Charging, % stays sane, nothing shuts down.
2. Battery over time: use it unplugged for a while; % should drop smoothly (no jumps, no stuck value). Check lock screen and Settings also show %.
3. Bluetooth headphones/speaker: pair (or reconnect the 5.15-paired device), play audio, check sound and controls.
4. Bluetooth other device (phone/keyboard/mouse if handy): pair and use.
5. Wi-Fi + Bluetooth together: stream Bluetooth audio while downloading over Wi-Fi; check neither drops out.
6. Wi-Fi roaming/reconnect: switch Wi-Fi off and on in Quick Settings; walk out of range and back.
7. Volume-down button: press it (mapping still untested on 6.19).
8. Touch + display after the latest builds: unlock, swipe, open the app drawer, rotate.
9. Restart from the power menu: confirm the phone comes back on Wi-Fi with Bluetooth on (no cable).
10. Long run: leave it on for an hour+ unplugged, then check it's still reachable and nothing restarted.
11. Bluetooth hands-free (headset mic): pair a headset, switch it to the call/headset profile, use the mic in a voice/video app. Watch for: no sound at all in that mode (would mean MediaTek sends call audio over a separate wire, which needs more work).
12. Bluetooth tethering: use another phone's internet over Bluetooth (PAN client), and try sharing this phone's internet to a laptop (NAP; may need setup).
13. LE Audio earbuds, if you have any (newer ones only).
14. Bluetooth keyboard/mouse (BLE keyboards now supported via uhid).

### GPU speed modes (added 2026-12-18)
15. Quick Settings GPU button: press through GPU Normal -> Turbo (yellow) -> Ultra Turbo (red) -> Battery Saver (green) -> Normal. Check label and colour each time, and that Settings > System > GPU Speed shows the same mode.
16. Use the phone normally in Turbo and in Ultra Turbo (games, scrolling, video). Any glitch, freeze or "GPU problem detected" notification -> tell Claude (details in /var/log/vegas-gpu-faults.log).
17. Camera Quick Settings button: Off -> Front -> Rear -> Off (green while on). Needs the camera working first.
18. PASSED 2026-12-18 (build 85): 30 min at 1500 MHz (13846 iterations, 0 errors, 0 faults, max 61 C) and 30 min at 1700 MHz (14287 iterations, 0 errors, 0 faults, max 64 C). Throughput only rose 7.7 -> 7.9 it/s, so 1700 gives little over 1500 in this test. Original plan: Full GPU soak on build 63+: 30 min at 1500 MHz and 30 min at 1700 MHz (/root/soak.sh). Verify real clock with tm.py before and after (~57 ms @1100, ~44 ms @1500; ~158 ms means stuck at 364 MHz). Also a GPU power-off/on burst test.

## Come back later: in-kernel CPU boost (option 3) — user asked to revisit
19. **Kernel-driven big-core boost** (schedutil picks 2500-3000 MHz itself, no pinning).
    Code is committed but switched off: `linux/drivers/cpufreq/mediatek-cpufreq-hw.c`
    (commit 69da249dc), DT properties removed from the vegas DTS until it is stable.
    Status 2026-12-18: works for seconds at a time, then hangs at the mcusys mux switch
    back to ARMPLL_BL during schedutil transitions (trace with boost_trace=1; the
    hang is visible in /sys/fs/pstore/console-ramoops-0). Leading suspect: MCUPM uses
    the same mux/PLL for its own transitions. Ideas: FHCTL hopping instead of mux,
    hold MCUPM off the big cluster entirely, compare with vendor cpuhvfs sequence.
    Option 1 (pin the big cores at the overclock from userspace) ALSO failed: under
    all-core load MCUPM rewrote the big rail to its own value (850 -> 787.5 mV at
    2.7 GHz) and the phone hung. So MCUPM must be kept off the big rail for ANY CPU
    overclock. Next idea: give Linux full CPU DVFS (mainline mediatek-cpufreq with
    our own OPP table, clk-mt6835-mcu mux driver, cpufreq-hw REG_FREQ_ENABLE=0 so MCUPM
    stops), checking first that MCUPM really leaves the rails alone then (before
    build 64 it left the big cores untouched at 1.1 GHz). Little/CCI shared rail needs
    the CCI devfreq coupling like MT8186. CPU overclock is OFF until then (CPU_OC = {}
    in vegas-gpu-turbo-ctl); Turbo/Ultra overclock the GPU only.
    2026-12-18 follow-up: (a) with cpufreq-hw unbound (ENABLE=0) MCUPM leaves the
    clocks alone but its SVS/EEM still rewrites the rails with temperature (big
    800 -> 787.5 mV above ~48 C, back below ~45 C; little 775 -> 768.75) = table
    voltage + temperature offset, so any voltage Linux sets gets replaced.
    (b) Editing the published LUT in CSRAM (+0x130 big top entry to 850 mV) has no
    effect: MCUPM uses a private table. No SVS control exists in stock Android
    either. Remaining routes: reverse-engineer the MCUPM IPI protocol (closed), or
    touch the PMIC's DVS control (risky). Parked.
    SOLVED 2026-12-18: MCUPM EEMSN IPI cmd 11 (per-cluster offset, mcupm-re/NOTES.md).
    Turbo = big 2700 MHz +12 steps, Ultra = 2900 MHz +16; 30-min stress 0 errors (2950 MHz was unstable)
    each; 8 mode switches under full load clean. 3000 needs ~900 mV loaded (+19, 919 mV
    idle) = above the 900 mV ceiling; not enabled. Kernel-driven boost (no pinning) still
    open for later.

## Later list (features, not tests)
- NEXT (user, 2026-12-18): hardware video decoding on mainline so YouTube plays smoothly (MediaTek vcodec for MT6835; browsers already have the V4L2 helpers, which switch on when /dev/dma_heap/system and a decoder exist).
- DONE 2026-12-18 (user confirmed it drains correctly after unplugging): battery gauge showed 85% at Full. The in-kernel gauge algorithm had no charger-full step (Android's userspace fuelgauged did it). Added fgr_chr_full_handler (patches/battery-gauge-charger-full.patch, applied to battery-port/src/mtk_battery_algo.c): on charger Full with vbat >= 4250 mV it re-anchors SOC at 100% (DOD0 0, coulomb counter reset, UI SOC 100). Module at /usr/local/lib/vegas-battery/6.19.0-dirty/ (backup .bak-20261218-full). Reads 100% after reboot. TO TEST: unplug; the % should fall smoothly from 100 with no jump or stuck value.
- LATER (user, 2026-12-18): USB-C Power Delivery for 30 W TurboPower (stock spec). Chip is an Awinic AW35615 at i2c-2 0x22 (answers on the bus; FUSB302-style, mainline fusb302 + tcpm is the likely route). Stock DT sink PDO says 5 V/2 A but Motorola sells it as 30 W, so their charger stack asks for more. Today: 5 V only, about 15 W max.
- Wired headphones: HP output (MT6377 HP path + AFE downlink) and plug/button detection (port mt6377-accdet). Tabled 2026-12-18: the user has no wired headphones and doesn't use them. Low priority.
- Off-mode charging screen: DONE 2026-12-18 (build 86). The kernel exposes LK's boot mode (/sys/kernel/vegas_bootmode, 8 = charger); vegas-charger shows the battery level. The user tested all three paths: charger boot shows the screen, Start phone opens the desktop, unplugging powers off and the phone stays off.
  bootloader boots Linux (no Android "charger" mode). Show a battery/charging screen
  instead of a full boot (found 2026-12-18 during the 113.5 C critical-shutdown test).

- Speakers (build 81): PASSED 2026-12-18. The user heard the left/right/both chime through PipeWire.
- Microphones (build 83): PASSED 2026-12-18. Loopback test, then the user recorded their voice in the voice recorder app and played it back.
- Earpiece (build 85): PASSED 2026-12-18. The user heard a clean 440 Hz tone (loud at volume 256). Muted for media (volume 1023) until the call path exists.
