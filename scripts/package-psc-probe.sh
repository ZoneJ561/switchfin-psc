#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
binary="$root/build_psc_probe/app/platform/psc/switchfin-psc-probe"
test -f "$binary" || { echo "Build the probe first" >&2; exit 1; }
"${PSC_READELF:-/opt/psc/bin/armv8-sony-linux-gnueabihf-readelf}" -h "$binary" | grep -q 'Machine:.*ARM'
stage="$root/build_psc_probe/package/Apps/switchfin-psc-probe"
mkdir -p "$stage/bin/psc"
rm -f "$stage/run.sh" # remove a stale file from an earlier probe package
cp "$binary" "$stage/bin/psc/switchfin-psc-probe"
cp "$root/app/platform/psc/app.ini" "$stage/app.ini"
cp "$root/resources/icon/icon.jpg" "$stage/icon.jpg"
cp "$root/docs/TESTING_PSC.md" "$stage/readme.txt"
chmod +x "$stage/bin/psc/switchfin-psc-probe"
python3 - "$root/build_psc_probe/package" "$root/build_psc_probe/Switchfin-PSC-Probe.zip" <<'PY'
from pathlib import Path
import sys
import zipfile
base, output = map(Path, sys.argv[1:])
with zipfile.ZipFile(output, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
    for path in sorted(base.rglob('*')):
        if path.is_file():
            info = zipfile.ZipInfo(str(path.relative_to(base)).replace('\\', '/'))
            info.external_attr = (0o100755 if path.name == 'switchfin-psc-probe' else 0o100644) << 16
            archive.writestr(info, path.read_bytes(), compress_type=zipfile.ZIP_DEFLATED)
print(output)
PY
