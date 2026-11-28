# PlayStation Classic bring-up

This branch currently builds an **SDL2/OpenGL ES 2 diagnostic**, not the Switchfin client. Do not distribute it as a media player.

The PSC ABI is 32-bit ARM hard-float (`armv8-sony-linux-gnueabihf`). AutoBleem's build image supplies the cross compiler, sysroot, SDL2, EGL, GLESv2 and binary checks. The PSC SDL2 library is shared with AutoBleem and must not be bundled. Sources: [AutoBleem build environment](https://github.com/autobleem2/autobleem-build) and [App authoring guide](https://github.com/autobleem2/autobleem-main/blob/master/docs/authors/apps.md).

On a Linux host with Docker, mount this checkout into `ghcr.io/autobleem2/autobleem-build:develop`, then run `scripts/build-psc.sh probe` for the validated diagnostic. The client target is configured with:

```sh
cmake -S . -B build_psc -DPLATFORM_PSC=ON -DCMAKE_TOOLCHAIN_FILE=cmake/toolchains/psc.cmake
```

The client target still needs its media dependencies built. The probe opens a 1280×720 fullscreen SDL window, requests an ES 2 context, prints GL vendor/renderer/version and controller input to stderr, and exits after 30 seconds or the gamepad B button. AutoBleem's Reset button and held Start+Select return to the launcher when the app uses `VirtualPad=true`.

The full port still requires Borealis PSC support, a working controller-only text input path, MPV/FFmpeg cross builds, Jellyfin transcoding defaults, packaging, and console tests. Do not interpret a diagnostic build as proof that video playback works.
