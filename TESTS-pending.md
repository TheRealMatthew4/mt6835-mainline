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
