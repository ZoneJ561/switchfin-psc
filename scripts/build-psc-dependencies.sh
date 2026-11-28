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
echo "PSC OpenSSL, curl and FFmpeg libraries installed at $prefix"
