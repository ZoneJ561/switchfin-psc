# PlayStation Classic development

The PlayStation Classic client targets AutoBleem 2 and its 32-bit ARM hard-float toolchain (`armv8-sony-linux-gnueabihf`). AutoBleem provides SDL2, EGL, and GLESv2. The package includes the PSC media libraries and app resources but uses AutoBleem's shared SDL2.

## Build

Clone this fork with submodules, then use the [AutoBleem build environment](https://github.com/autobleem2/autobleem-build) to run:

```sh
bash scripts/build-psc.sh client
bash scripts/package-psc-client.sh
```

The package is written to `build_psc_client/Switchfin-PSC-AutoBleem2.zip`. Extract it at the root of an AutoBleem 2 USB drive. The separate diagnostic target is built with `bash scripts/build-psc.sh probe`.

## Upstream changes and releases

Bring changes from [the original Switchfin repository](https://github.com/dragonflylee/switchfin) into this fork, resolve any PSC conflicts, build the client, and verify it on the console. Publish a new release from this fork with a version tag newer than the installed app and an asset named exactly `Switchfin-PSC-AutoBleem2.zip`. The app checks that release on launch. Releases from the upstream repository are not used as PSC updates.

The first PSC release uses version `0.9.7` and tag `v0.9.7-psc`. Future releases should increase the PSC version in `CMakeLists.txt` and use a matching newer tag. The release ZIP contains only the app folder; saved Jellyfin configuration remains on the user's USB drive.
