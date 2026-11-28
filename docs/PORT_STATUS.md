# PSC port status

| Area | Status |
| --- | --- |
| Upstream source and Borealis/lunasvg submodules | Cloned |
| AutoBleem toolchain and App format | Audited from `autobleem-build` and `autobleem-main` |
| PSC diagnostic CMake target | Cross compiled successfully in AutoBleem build image; ARM ELF check passed in [Actions run 46116489997](https://github.com/ZoneJ561/switchfin-psc/actions/runs/46116489997) |
| SDL/GLES/controller on hardware | Probe displayed a blue fullscreen frame. AutoBleem log reports PowerVR Rogue GE8300 and OpenGL ES 3.2. D-pad, face buttons, Select and Start reached SDL. L1/R1 arrived as SDL buttons 9/10; L2/R2 as trigger axes 4/5. Circle exited to the launcher. |
| Switchfin UI and text input | Console launch, controller navigation, and Jellyfin login confirmed |
| MPV/FFmpeg and Jellyfin playback | 480p and 720p server transcodes have played with audio. An 8 Mbps request decoded 1920x800 and 1920x1080 H.264 video in software. The user confirmed selected subtitles appeared. The current private build defaults to the tested 5 Mbps 720p option and logs dropped frames, cache, render time, and window swap time. At 5 Mbps, a 1280x720 stream held about 60 UI FPS with nearly flat drop counts. An 8 Mbps 1920x1080 stream also held about 60 UI FPS after startup, but an HLS segment timed out and cache stayed lower. PSC FFmpeg was built without V4L2 M2M, VAAPI, VDPAU, or MediaCodec hardware decoding. |
| Installable Switchfin ZIP | Built locally for private testing; not released |

GitHub Actions cross compiled the full client using the official AutoBleem image. A local WSL/Podman build produced a private test package. Console runs confirmed launch, Jellyfin login, 480p/720p playback, audio, and visible subtitles after selection. The original X for OK and Circle for Back mapping is restored. After the swap timing correction, a console run held about 61 UI FPS with stable frame drops at 1920x800. Later 720p tests held 60–61 UI FPS with only 1–2 dropped frames. The remaining priority is image quality.
