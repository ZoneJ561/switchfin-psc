#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
if [[ ! -x /opt/psc/bin/armv8-sony-linux-gnueabihf-g++ ]]; then
    echo "Run this inside ghcr.io/autobleem2/autobleem-build:develop with the checkout mounted." >&2
    exit 1
fi
cmake -S "$root" -B "$root/build_psc" -DPLATFORM_PSC=ON \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE="$root/cmake/toolchains/psc.cmake"
cmake --build "$root/build_psc" --parallel
binary="$root/build_psc/app/platform/psc/switchfin-psc-probe"
readelf=/opt/psc/bin/armv8-sony-linux-gnueabihf-readelf
"$readelf" -h "$binary" | grep -q 'Machine:.*ARM'
"$readelf" -l "$binary" | grep -q 'Requesting program interpreter: /lib/ld-linux-armhf.so.3'
/opt/ab/tools/check_psc_binary.sh "$binary" /opt/psc
"$readelf" -d "$binary" | grep NEEDED
echo "PSC diagnostic built: $binary"
