#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$root/build_psc_deps"
prefix="$work/prefix"
mkdir -p "$work/src" "$prefix"
triplet=armv8-sony-linux-gnueabihf
test -x "/opt/psc/bin/$triplet-gcc" || { echo "AutoBleem PSC image required" >&2; exit 1; }

fetch() {
    local name="$1" url="$2" tag="$3" revision="$4" path
    path="$work/src/$name"
    if [[ ! -d "$path/.git" ]]; then
        git clone --depth 1 --branch "$tag" "$url" "$path"
    fi
    local actual
    actual="$(git -C "$path" rev-parse HEAD)"
    if [[ "$actual" != "$revision" ]]; then
        echo "$name revision mismatch: $actual != $revision" >&2
        exit 1
    fi
}

if [[ ! -f "$prefix/lib/libssl.a" ]]; then
    fetch openssl https://github.com/openssl/openssl.git openssl-3.5.9 45e844fa2a14ec92d146bd8f5778ac130b6625fb
    pushd "$work/src/openssl" >/dev/null
    CC="/opt/psc/bin/$triplet-gcc" AR="/opt/psc/bin/$triplet-ar" \
      RANLIB="/opt/psc/bin/$triplet-ranlib" \
      ./Configure linux-armv4 no-shared no-tests no-dso no-module no-engine \
      --prefix="$prefix" --openssldir="$prefix/ssl" \
      -march=armv8-a -mfpu=neon-fp-armv8 -mfloat-abi=hard
    make -j4
    make install_sw
    popd >/dev/null
fi

if [[ ! -f "$prefix/lib/libcurl.a" ]]; then
    fetch curl https://github.com/curl/curl.git curl-8_23_0 3163ec065643ba20709f190111f42c3e1fe95273
    cmake -S "$work/src/curl" -B "$work/curl" \
      -DCMAKE_TOOLCHAIN_FILE="$root/cmake/toolchains/psc.cmake" -DPSC_PROBE=ON \
      -DPSC_DEPS_PREFIX="$prefix" -DCMAKE_INSTALL_PREFIX="$prefix" \
      -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF \
      -DBUILD_CURL_EXE=OFF -DBUILD_TESTING=OFF -DCURL_USE_OPENSSL=ON \
      -DOPENSSL_ROOT_DIR="$prefix" -DHTTP_ONLY=ON \
      -DCURL_DISABLE_LDAP=ON -DCURL_DISABLE_LDAPS=ON \
      -DUSE_LIBIDN2=OFF -DUSE_NGHTTP2=OFF -DCURL_BROTLI=OFF -DCURL_ZSTD=OFF \
      -DCURL_USE_LIBPSL=OFF -DCURL_USE_LIBSSH2=OFF
    cmake --build "$work/curl" --parallel 4
    cmake --install "$work/curl"
fi

# mpv uses shared FFmpeg libraries. Build against the PSC's glibc 2.24
# sysroot so the loader can resolve them on the console.
if [[ ! -f "$prefix/lib/libavformat.so" ]]; then
    fetch ffmpeg https://github.com/FFmpeg/FFmpeg.git n6.1.6 f1e3a2bf7a2f2cde936d1ed97f09a26853d20125
    pushd "$work/src/ffmpeg" >/dev/null
    PKG_CONFIG_LIBDIR="$prefix/lib/pkgconfig:/opt/psc/sysroot/usr/lib/pkgconfig:/opt/psc/sysroot/usr/share/pkgconfig" \
      PKG_CONFIG_SYSROOT_DIR= \
      ./configure --prefix="$prefix" --target-os=linux --arch=arm \
      --cross-prefix="/opt/psc/bin/$triplet-" --sysroot=/opt/psc/sysroot \
      --enable-cross-compile --enable-shared --disable-static \
      --disable-programs --disable-doc --disable-debug --disable-autodetect \
      --enable-network --enable-openssl \
      --extra-cflags="-I$prefix/include -march=armv8-a -mfpu=neon-fp-armv8 -mfloat-abi=hard" \
      --extra-ldflags="-L$prefix/lib" --extra-libs="-lssl -lcrypto -lpthread -ldl"
    make -j4
    make install
    popd >/dev/null
fi

# All media libraries use the original PSC sysroot. Debian's armhf packages
# target a newer glibc and cannot be copied to the console.
export PKG_CONFIG_LIBDIR="$prefix/lib/pkgconfig:$prefix/lib/arm-linux-gnueabihf/pkgconfig:/opt/psc/sdl2/lib/pkgconfig:/opt/psc/sysroot/usr/lib/arm-linux-gnueabihf/pkgconfig:/opt/psc/sysroot/usr/lib/pkgconfig:/opt/psc/sysroot/usr/share/pkgconfig"
export PKG_CONFIG_SYSROOT_DIR=
unset PKG_CONFIG_PATH
cat > "$work/psc-meson.ini" <<EOF
[binaries]
c = '/opt/psc/bin/$triplet-gcc'
cpp = '/opt/psc/bin/$triplet-g++'
ar = '/opt/psc/bin/$triplet-ar'
strip = '/opt/psc/bin/$triplet-strip'
pkgconfig = '/usr/bin/pkg-config'

[properties]
pkg_config_libdir = ['$prefix/lib/pkgconfig', '/opt/psc/sdl2/lib/pkgconfig', '/opt/psc/sysroot/usr/lib/arm-linux-gnueabihf/pkgconfig', '/opt/psc/sysroot/usr/lib/pkgconfig', '/opt/psc/sysroot/usr/share/pkgconfig']

[built-in options]
c_args = ['-march=armv8-a', '-mfpu=neon-fp-armv8', '-mfloat-abi=hard', '-I$prefix/include']
cpp_args = ['-march=armv8-a', '-mfpu=neon-fp-armv8', '-mfloat-abi=hard', '-I$prefix/include']
c_link_args = ['-L$prefix/lib']
cpp_link_args = ['-L$prefix/lib']

[host_machine]
system = 'linux'
cpu_family = 'arm'
cpu = 'armv8'
endian = 'little'
EOF

if [[ ! -f "$prefix/lib/libfreetype.so" ]]; then
    fetch freetype https://github.com/freetype/freetype.git VER-2-13-3 42608f77f20749dd6ddc9e0536788eaad70ea4b5
    cmake -S "$work/src/freetype" -B "$work/freetype" \
      -DCMAKE_TOOLCHAIN_FILE="$root/cmake/toolchains/psc.cmake" -DPSC_PROBE=ON \
      -DPSC_DEPS_PREFIX="$prefix" -DCMAKE_INSTALL_PREFIX="$prefix" \
      -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON \
      -DFT_DISABLE_BROTLI=ON -DFT_DISABLE_BZIP2=ON -DFT_DISABLE_HARFBUZZ=ON \
      -DFT_DISABLE_PNG=ON -DFT_DISABLE_ZLIB=ON
    cmake --build "$work/freetype" --parallel 4
    cmake --install "$work/freetype"
fi

if [[ ! -f "$prefix/lib/libfribidi.so" ]]; then
    fetch fribidi https://github.com/fribidi/fribidi.git v1.0.16 68162babff4f39c4e2dc164a5e825af93bda9983
    meson setup "$work/fribidi" "$work/src/fribidi" --cross-file "$work/psc-meson.ini" \
      --prefix "$prefix" --buildtype release -Ddefault_library=shared -Ddocs=false -Dtests=false
    meson compile -C "$work/fribidi" -j 4
    meson install -C "$work/fribidi"
fi

if [[ ! -f "$prefix/lib/libharfbuzz.so" ]]; then
    fetch harfbuzz https://github.com/harfbuzz/harfbuzz.git 10.4.0 3ef8709829a5884517ad91a97b32b9435b2f20d1
    meson setup "$work/harfbuzz" "$work/src/harfbuzz" --cross-file "$work/psc-meson.ini" \
      --prefix "$prefix" --buildtype release -Ddefault_library=shared \
      -Dglib=disabled -Dgobject=disabled -Dcairo=disabled -Dicu=disabled \
      -Dtests=disabled -Ddocs=disabled -Dutilities=disabled -Dintrospection=disabled
    meson compile -C "$work/harfbuzz" -j 4
    meson install -C "$work/harfbuzz"
fi

if [[ ! -f "$prefix/lib/libass.so" ]]; then
    fetch libass https://github.com/libass/libass.git 0.17.4 bbb3c7f1570a4a021e52683f3fbdf74fe492ae84
    meson setup "$work/libass" "$work/src/libass" --cross-file "$work/psc-meson.ini" \
      --prefix "$prefix" --buildtype release -Ddefault_library=shared \
      -Dfontconfig=disabled -Drequire-system-font-provider=false \
      -Dtest=disabled -Dcompare=disabled -Dprofile=disabled -Dfuzz=disabled
    meson compile -C "$work/libass" -j 4
    meson install -C "$work/libass"
fi

if [[ ! -f "$prefix/lib/libmpv.so" ]]; then
    fetch mpv https://github.com/mpv-player/mpv.git v0.36.0 f4210f84906c3b00a65fba198c8127b6757b9350
    meson setup "$work/mpv" "$work/src/mpv" --cross-file "$work/psc-meson.ini" \
      --prefix "$prefix" --buildtype release -Ddefault_library=shared \
      -Dcplayer=false -Dlibmpv=true -Dlibplacebo=disabled -Dlibplacebo-next=disabled \
      -Dplain-gl=enabled -Degl=enabled -Dalsa=disabled -Dlua=disabled \
      -Dlibarchive=disabled -Dlibavdevice=disabled \
      -Dsdl2=enabled -Dsdl2-audio=enabled -Dsdl2-video=disabled
    meson compile -C "$work/mpv" -j 4
    meson install -C "$work/mpv"
fi
echo "PSC media libraries installed at $prefix"
