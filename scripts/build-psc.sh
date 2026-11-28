#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
mode="${1:-client}"
if [[ "$mode" != client && "$mode" != probe ]]; then
    echo "usage: $0 [client|probe]" >&2
    exit 2
fi
if [[ ! -x /opt/psc/bin/armv8-sony-linux-gnueabihf-g++ ]]; then
    echo "Run this inside ghcr.io/autobleem2/autobleem-build:develop with the checkout mounted." >&2
    exit 1
fi
patch="$root/app/platform/psc/borealis-input-hints.patch"
if ! git -C "$root/library/borealis" apply --reverse --check "$patch" 2>/dev/null; then
    git -C "$root/library/borealis" apply --check "$patch"
    git -C "$root/library/borealis" apply "$patch"
fi
probe=OFF
if [[ "$mode" == probe ]]; then probe=ON; fi
if [[ "$mode" == client ]]; then
    bash "$root/scripts/build-psc-dependencies.sh"
fi
cmake -S "$root" -B "$root/build_psc_$mode" -DPLATFORM_PSC=ON -DPSC_PROBE="$probe" \
    -DPSC_DEPS_PREFIX="$root/build_psc_deps/prefix" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE="$root/cmake/toolchains/psc.cmake"
cmake --build "$root/build_psc_$mode" --parallel 4
binary="$root/build_psc_$mode/app/platform/psc/switchfin-psc-probe"
if [[ "$mode" == client ]]; then
    binary="$root/build_psc_client/Switchfin"
fi
readelf=/opt/psc/bin/armv8-sony-linux-gnueabihf-readelf
"$readelf" -h "$binary" | grep -q 'Machine:.*ARM'
"$readelf" -l "$binary" | grep -q 'Requesting program interpreter: /lib/ld-linux-armhf.so.3'
/opt/ab/tools/check_psc_binary.sh "$binary" /opt/psc
"$readelf" -d "$binary" | grep NEEDED
echo "PSC $mode built: $binary"
