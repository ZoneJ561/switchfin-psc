# SWITCHFIN FOR AUTOBLEEM 2
Ported By God1yNigga on Instagram
Support: https://venmo.com/u/godlynigga

Original Switchfin by dragonflylee.

This build is still being tested on the console and the ZIP has not been published on GitHub.

Install: Extract the ZIP at the root of an AutoBleem 2 USB drive so the app is at `Apps/switchfin/`. Safely eject the drive, connect it to the console, and launch Switchfin from AutoBleem 2's Apps menu. A Jellyfin server and network connection are required.

## PlayStation Classic controls

| Button | Menus | Video playback |
| --- | --- | --- |
| D-pad | Move focus | Navigate visible controls |
| Cross (X) | Confirm | Play/pause or activate focused control |
| Circle | Back/cancel | Hide controls, then leave playback |
| Square | Context action | Quality, audio, and subtitle settings |
| Triangle | Context action | Show/hide player controls |
| L1 / R1 | Previous/next tab | Seek backward/forward |
| Select | — | Show/hide playback profile |
| R2 + D-pad Up/Down | — | Adjust volume |

Playback defaults to 720p high (5 Mbps). Select other quality presets with Square during playback. 1080p (6 or 8 Mbps) uses software decoding and is experimental. Actual quality depends on the source and Jellyfin server. Select subtitle and audio tracks in the same settings menu.

The app stores its configuration on the USB drive. It checks this fork's GitHub releases for newer AutoBleem 2 builds, but updates must be downloaded on a PC and extracted to the USB drive. If playback fails, reconnect the drive to a PC and share `System/Logs/AB_err.txt` along with what happened.

## Console test checklist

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
