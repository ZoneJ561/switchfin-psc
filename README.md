# Switchfin For PS Classic

Switchfin for PlayStation Classic is a native Jellyfin client based on [Switchfin](https://github.com/dragonflylee/switchfin). It keeps the familiar Switchfin interface shown below and runs from a USB drive on the Sony PlayStation Classic.

Original Switchfin by [dragonflylee](https://github.com/dragonflylee); PlayStation Classic port by @God1yNigga.

**This port is only for AutoBleem 2 on the PlayStation Classic.** It is not a package for Project Eris, the original AutoBleem release, or other Switchfin platforms.

The port is still in private console testing. The installable ZIP is kept local and is not published on GitHub.

## Tested on the console

- AutoBleem 2 launch, controller navigation, Jellyfin login, and library browsing
- H.264/AAC server transcoding with audio and selected subtitles
- Smooth playback with good picture quality at the default 720p high (5 Mbps) setting
- Optional 1080p (6 or 8 Mbps) software-decoded playback; some streams have had HLS timeouts

See [port status](docs/PORT_STATUS.md) for the current evidence and remaining checks.

## Screenshots

<table>
  <tbody>
    <tr>
      <th>Home</th>
      <th>Library</th>
    </tr>
    <tr>
      <td><img src="images/home.jpg" alt="Home"></td>
      <td><img src="images/library.jpg" alt="Library"></td>
    </tr>
    <tr>
      <th>Search</th>
      <th>Music</th>
    </tr>
    <tr>
      <td><img src="images/search.jpg" alt="Search"></td>
      <td><img src="images/music.jpg" alt="Music"></td>
    </tr>
    <tr>
      <th>Series</th>
      <th>Episode</th>
    </tr>
    <tr>
      <td><img src="images/series.jpg" alt="Series"></td>
      <td><img src="images/episode.jpg" alt="Episode"></td>
    </tr>
  </tbody>
</table>

## PlayStation Classic controls

The original PlayStation Classic controller works without a keyboard, mouse, or analog sticks. These mappings reflect the current build.

| Button | In menus | During video playback |
| --- | --- | --- |
| D-pad | Move focus | Navigate visible player controls |
| Cross (X) | Confirm | Play or pause; activate focused control |
| Circle | Back or cancel | Hide visible controls, then leave playback |
| Square | Context action where available | Open player settings for quality, audio, and subtitles |
| Triangle | Context action where available | Show or hide player controls |
| L1 / R1 | Previous / next tab | Seek backward / forward |
| Select | — | Show or hide the playback profile |
| R2 + D-pad Up / Down | — | Adjust volume |

The footer may show generic gamepad symbols in some screens; the button actions above are the PSC mapping. The PlayStation Classic controller has no analog sticks, so quality and subtitles are available through Square while playing.

## Playback quality

Playback defaults to **720p high at 5 Mbps**, using Jellyfin server transcoding for unsupported or demanding sources. The player also offers 360p (750 Kbps), 480p (1.5 Mbps), 720p (2.5 or 4 Mbps), and experimental 1080p (6 or 8 Mbps) choices. The actual output resolution depends on the source and Jellyfin server. The current PSC build uses software video decoding.

## Install on AutoBleem 2

1. Use a PlayStation Classic USB drive already set up with **AutoBleem 2**.
2. Extract the private `Switchfin-PSC-AutoBleem2.zip` at the USB drive root, producing `Apps/switchfin/`.
3. Safely eject the drive, connect it to the console, and launch Switchfin from AutoBleem 2's Apps menu.

The app runs from USB and stores its configuration there. See the [console test guide](docs/TESTING_CLIENT_PSC.md) for checks and log locations. There is no public ZIP download while console testing is in progress.

The app checks [this fork's releases](https://github.com/ZoneJ561/switchfin-psc/releases) for a newer AutoBleem 2 ZIP. When one is published, the console shows the release URL; install updates by downloading the ZIP on a PC and extracting it to the AutoBleem 2 USB drive.

## Build from source

Clone this repository with its submodules and use the [official AutoBleem 2 build environment](https://github.com/autobleem2/autobleem-build). Inside that environment, run:

```sh
bash scripts/build-psc.sh client
bash scripts/package-psc-client.sh
```

The package script writes `build_psc_client/Switchfin-PSC-AutoBleem2.zip` locally. The PlayStation Classic target is selected with `-DPLATFORM_PSC=ON`; see [PSC development notes](docs/PLAYSTATION_CLASSIC.md). Source is based on upstream Switchfin and retains its [Apache 2.0 license](LICENSE).
