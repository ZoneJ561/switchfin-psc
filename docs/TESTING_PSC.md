# PSC diagnostic test

This is a graphics and controller probe, not the Switchfin client.

1. Extract `Switchfin-PSC-Probe.zip` at the root of the AutoBleem USB drive. It creates `Apps/switchfin-psc-probe/`.
2. Launch **Switchfin PSC Probe** from AutoBleem's Media Apps group.
3. A dark blue fullscreen image should appear. Press L1, R1, L2 and R2 first, then D-pad, Cross, Square, Triangle, Select and Start. Press Circle last: it exits the probe. The probe also exits by itself after 30 seconds.
4. Return to AutoBleem with the console Reset button or by holding Start+Select for two seconds.
5. Share `System/Logs/AB_err.txt` from the USB drive. AutoBleem's generic `app_run.sh` sends the probe's stderr there. Search for `PSC probe:` to find the GL vendor, renderer, version, controller name and button numbers. No Jellyfin credentials are used.

Report whether the image is 1280×720, whether the controller responds, and whether Reset and Start+Select return to AutoBleem. These are hardware observations; an ARM build alone cannot establish them.
