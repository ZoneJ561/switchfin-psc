# PSC port status

| Area | Status |
| --- | --- |
| Upstream source and Borealis/lunasvg submodules | Cloned |
| AutoBleem toolchain and App format | Audited from `autobleem-build` and `autobleem-main` |
| PSC diagnostic CMake target | Cross compiled successfully in AutoBleem build image; ARM ELF check passed in [Actions run 46116489997](https://github.com/ZoneJ561/switchfin-psc/actions/runs/46116489997) |
| SDL/GLES/controller on hardware | Probe displayed a blue fullscreen frame. AutoBleem log reports PowerVR Rogue GE8300 and OpenGL ES 3.2. D-pad, face buttons, Select and Start reached SDL. L1/R1 arrived as SDL buttons 9/10; L2/R2 as trigger axes 4/5. Circle exited to the launcher. |
| Switchfin UI and text input | Not ported |
| MPV/FFmpeg and Jellyfin playback | Not ported |
| Installable Switchfin ZIP | Not available |

The development PC lacks Docker and CMake. GitHub Actions completed the official-image cross build and package. Console behavior remains unverified.
