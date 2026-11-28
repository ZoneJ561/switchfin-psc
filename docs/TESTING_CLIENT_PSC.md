# Switchfin PlayStation Classic test build

Original Switchfin by dragonflylee. PlayStation Classic port by @God1yNigga.

This is an unpublished AutoBleem 2 test build. Copy the `Apps/switchfin` folder from the ZIP to the root of the AutoBleem USB drive, then launch Switchfin from AutoBleem's Apps menu. Keep the existing probe installed separately if you want it for controller checks.

Test in this order:

1. Launch the app and check the original controller mapping: X confirms and Circle goes back. Hold Start and Select to return to AutoBleem if necessary.
2. Add a Jellyfin server and confirm login and library browsing.
3. Play a high resolution source at the default 720p high (5 Mbps) preset. Compare it with 1080p (6 or 8 Mbps). Note visible stutter and check picture clarity and audio, then pause and seek. The 1080p presets are experimental software decoding choices.
4. Open player settings with the controller, select a subtitle track, and check whether it appears after the server transcode restarts.
5. Play at least 30 minutes. Check audio sync, seeking forward and back, pause/resume, and subtitle visibility after a seek.
6. Confirm playback progress and resume position after closing and reopening a title. Check automatic next episode if available.
7. Disconnect and reconnect networking during playback. Check that the app reports failure and can recover without freezing.
8. Exit Switchfin to AutoBleem and check that the controller remains usable. Reopen Switchfin and confirm login is retained.

If the app fails or playback misbehaves, reconnect the USB drive to the PC and share `System/Logs/AB_err.txt`, along with what you did just before the problem. Do not publish this build until console testing is complete.
