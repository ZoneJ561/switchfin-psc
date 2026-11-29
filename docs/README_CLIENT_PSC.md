# SWITCHFIN FOR AUTOBLEEM 2
Ported By God1yNigga on Instagram
Support: https://venmo.com/u/godlynigga

Switchfin for PS Classic is a Jellyfin client for the PlayStation Classic. It runs from an AutoBleem 2 USB drive and uses the original PlayStation Classic controller.

## Install

Download `Switchfin-PSC-AutoBleem2.zip` from https://github.com/ZoneJ561/switchfin-psc/releases/latest. Extract it at the root of the AutoBleem 2 USB drive so the app is at `Apps/switchfin/`. Safely eject the drive, connect it to the console, and launch Switchfin from AutoBleem's Apps menu. A Jellyfin server and network connection are required.

## Controls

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

## Playback

Playback defaults to 720p high (5 Mbps). Press Square during playback to choose a different quality, audio track, or subtitle track. The 1080p (6 or 8 Mbps) options use software decoding and may buffer depending on the video, server, and network. Actual output quality depends on the source and Jellyfin server.

## Updates and help

The app checks this fork's latest GitHub release when it launches. If an update is available, download the new ZIP on a PC and extract it to the AutoBleem 2 USB drive. The app stores its configuration on the USB drive. If playback fails, reconnect the drive to a PC and check `System/Logs/AB_err.txt`.
