#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
binary="$root/build_psc_client/Switchfin"
prefix="$root/build_psc_deps/prefix"
stage="$root/build_psc_client/package/Apps/switchfin"
test -f "$binary" || { echo "Build the PSC client first" >&2; exit 1; }
test -f "$prefix/lib/libmpv.so" || { echo "Build PSC media libraries first" >&2; exit 1; }
rm -rf "$stage"
mkdir -p "$stage/bin/psc" "$stage/lib/psc"
cp "$binary" "$stage/bin/psc/Switchfin"
cp "$root/app/platform/psc/client-app.ini" "$stage/app.ini"
cp "$root/resources/icon/psc-icon.jpg" "$stage/icon.jpg"
mkdir -p "$stage/resources"
cp -a "$root/resources/." "$stage/resources/"
cp "$root/resources/icon/psc-icon.png" "$stage/resources/icon/icon.png"
cp "$root/docs/TESTING_CLIENT_PSC.md" "$stage/readme.txt"
cp "$root/LICENSE" "$stage/LICENSE"
for library in "$prefix"/lib/*.so*; do
    test -f "$library" || continue
    cp -L "$library" "$stage/lib/psc/$(basename "$library")"
done
chmod +x "$stage/bin/psc/Switchfin"
python3 - "$root/build_psc_client/package" "$root/build_psc_client/Switchfin-PSC-AutoBleem2.zip" <<'PY'
from pathlib import Path
import sys
import zipfile
base, output = map(Path, sys.argv[1:])
with zipfile.ZipFile(output, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
    for path in sorted(base.rglob('*')):
        if path.is_file():
            info = zipfile.ZipInfo(str(path.relative_to(base)).replace('\\', '/'))
            info.external_attr = (0o100755 if path.name == 'Switchfin' else 0o100644) << 16
            archive.writestr(info, path.read_bytes(), compress_type=zipfile.ZIP_DEFLATED)
print(output)
PY
