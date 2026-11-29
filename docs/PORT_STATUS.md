# PSC port status

| Area | Status |
| --- | --- |
| Upstream source and Borealis/lunasvg submodules | Cloned |
| AutoBleem toolchain and App format | Audited from `autobleem-build` and `autobleem-main` |
| PSC diagnostic CMake target | Cross compiled successfully in AutoBleem build image; ARM ELF check passed in [Actions run 46116489997](https://github.com/ZoneJ561/switchfin-psc/actions/runs/46116489997) |
| SDL/GLES/controller on hardware | Probe displayed a blue fullscreen frame. AutoBleem log reports PowerVR Rogue GE8300 and OpenGL ES 3.2. D-pad, face buttons, Select and Start reached SDL. L1/R1 arrived as SDL buttons 9/10; L2/R2 as trigger axes 4/5. Circle exited to the launcher. |
| Switchfin UI and text input | Console launch, controller navigation, and Jellyfin login confirmed |
| MPV/FFmpeg and Jellyfin playback | The user confirmed the 5 Mbps 720p default played smoothly and looked good. Audio and selected subtitles appeared. Playback continued for more than 30 minutes without interruption, multiple consecutive episodes played as expected, and resume playback worked. An 8 Mbps request decoded 1920x800 and 1920x1080 H.264 video in software and held about 60 UI FPS after startup, but an HLS segment timed out and cache stayed lower. Network interruption recovery was skipped at the user's request. PSC FFmpeg was built without V4L2 M2M, VAAPI, VDPAU, or MediaCodec hardware decoding. |
| Update check | The PSC client checks this fork's GitHub latest release asynchronously on each launch and offers an update only when the release has `Switchfin-PSC-AutoBleem2.zip` and a newer version tag. The console shows the release link; installation is manual from a PC. This path has not been tested against a published release yet. |
| Installable Switchfin ZIP | Built locally for private testing; not released |

GitHub Actions cross compiled the full client using the official AutoBleem image. A local WSL/Podman build produced a private test package. Console runs confirmed launch, Jellyfin login, 480p/720p playback, audio, visible subtitles after selection, good picture quality at the new 5 Mbps default, a playback session longer than 30 minutes, consecutive episode playback, and resume playback. The original X for OK and Circle for Back mapping is restored. Network interruption recovery was not tested at the user's request. The ZIP remains local pending a publishing decision.
