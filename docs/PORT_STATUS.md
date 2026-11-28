# PSC port status

| Area | Status |
| --- | --- |
| Upstream source and Borealis/lunasvg submodules | Cloned |
| AutoBleem toolchain and App format | Audited from `autobleem-build` and `autobleem-main` |
| PSC diagnostic CMake target | Cross compiled successfully in AutoBleem build image; ARM ELF check passed in [Actions run 46116489997](https://github.com/ZoneJ561/switchfin-psc/actions/runs/46116489997) |
| SDL/GLES/controller on hardware | Probe displayed a blue fullscreen frame. AutoBleem log reports PowerVR Rogue GE8300 and OpenGL ES 3.2. D-pad, face buttons, Select and Start reached SDL. L1/R1 arrived as SDL buttons 9/10; L2/R2 as trigger axes 4/5. Circle exited to the launcher. |
| Switchfin UI and text input | Console launch, controller navigation, and Jellyfin login confirmed |
| MPV/FFmpeg and Jellyfin playback | 480p and 720p server transcodes have played with audio. An 8 Mbps request decoded 1920x800 and 1920x1080 H.264 video in software, but the user reports stutter. The latest private build tries four decoder threads, offers a 5 Mbps 720p fallback, and logs dropped frames and cache duration every 10 seconds. Subtitle burn-in was requested; some HLS segments timed out. Hardware retest pending. |
| Installable Switchfin ZIP | Built locally for private testing; not released |

GitHub Actions cross compiled the full client using the official AutoBleem image. A local WSL/Podman build produced a private test package. Console runs confirmed launch, Jellyfin login, 480p/720p playback, and audio. The original X for OK and Circle for Back mapping is restored. After the swap timing correction, a console run held about 61 UI FPS with stable frame drops for 30 seconds at 1920x800, but one 720p section fell to 11 UI FPS despite 33 seconds of cache. The current private build logs mpv render time and SDL window swap time separately so the next console run can identify the blocking step.
