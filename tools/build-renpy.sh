#!/usr/bin/env bash
# Dulcamara - builds Ren'Py 8's libretro core (Ren'Py, MIT, with CPython 3.12, PSF) as one static archive that
# lives in the same app as the frontend, as tools/build-easyrpg.sh builds EasyRPG Player's, and the engine folder
# the app ships beside eboot.bin.
# SPDX-License-Identifier: GPL-3.0-or-later
#
#   tools/build-renpy.sh        -> build/renpy-ps5/librenpy.a, the libretro API renamed renpy_retro_*, and
#                                  build/renpy-ps5/assets/renpy8 (milestone 2)
#   tools/build-renpy.sh host   -> build/renpy-host/: the same core for this computer, linked into its checks
#                                  (tests/core/renpy_headless.c and renpy_unit.c, run by tests/test_renpy_core.py),
#                                  and build/renpy-host/assets/renpy8
#   tools/build-renpy.sh engine -> build/renpy-host/: only what the PS5 build needs from the host (the Python that
#                                  runs the build, Cython's C for Ren'Py's modules, the engine folder)
#
# Sources: third_party/renpy (Ren'Py 8.6.2, a pinned submodule; its pygame for SDL3 lives in it as renpy/pygame) and
# release tarballs pinned by SHA-256: CPython 3.12.8 (the Python Ren'Py 8.6.2 is built with), FFmpeg 4.3.1 (Ren'Py's,
# with the two fixes Ren'Py applies, LGPL options only and the decoders Ren'Py's own build enables), Assimp 5.4.3
# (glTF and STL only, as Ren'Py's build), SDL3 3.4.18 and SDL3_image 3.4.8 (Ren'Py 8.6's, renpy-build's versions)
# and, for the PS5, FreeType 2.13.3 with Brotli 1.2.1 (Ren'Py 8.6's default fonts are WOFF2). Cython 3.3.2 turns
# Ren'Py's .pyx into C on the build machine, and the pure-Python packages Ren'Py imports go into the engine folder
# (tools/renpy/wheels.txt). SDL3, FreeType, HarfBuzz, fribidi, libpng, libjpeg, libwebp, zlib, bzip2, xz and OpenSSL
# come from the build machine for the host build (fribidi, SDL3 and SDL3_image are built from pinned tarballs where it
# lacks them) and, but for SDL3, SDL3_image and FreeType, from PacBrew for the PS5.
#
# Each stage is redone only when what it is built from changed (build/renpy-<target>/.<stage>).

set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
target=${1:-ps5}
case $target in ps5|host|engine) ;; *)
    echo "usage: tools/build-renpy.sh [ps5|host|engine]" >&2
    exit 2
esac
# The PS5 build starts from the host's: its Python runs the build, its generated C and engine (with Ren'Py's common
# scripts compiled by the host core) are the console's too.
[[ $target == ps5 ]] && bash "$root/tools/build-renpy.sh" host
renpy="$root/third_party/renpy"
folder=$target
[[ $target == engine ]] && folder=host
source "$root/tools/renpy/common.sh"
out=$(build_folder "renpy-$folder")
prefix="$out/prefix"
log="$out/logs"
cc=${CC:-cc}
cxx=${CXX:-c++}

renpy_version=8.6.2.26112614 # third_party/renpy's tag
renpy_version_name="Real Artists Ship"
python_version=3.12.8
python_hash=c909157bb25ec114e5869124cc2a9c4a4d4c1e957ca4ff553f1edc692101154e
ffmpeg_version=4.3.1
ffmpeg_hash=45035f15d6f192772de2309c846e1d60472694f479679354a39c699719e53772
assimp_version=5.4.3
assimp_hash=66dfbaee288f2bc43172440a55d0235dfc7bf885dda6435c038e8000e79582cb
fribidi_version=1.0.7
fribidi_hash=5ab5f21e9f2fc57b4b40f8ea8f14dba78a5cc46d9cf94bc5e00a58e6886a935d
# Ren'Py 7's host library (tools/build-renpy7.sh reads this build's prefix): Ren'Py 7 stays on SDL2
sdl2_image_version=2.6.2
sdl2_image_hash=48355fb4d8d00bac639cd1c4f4a7661c4afef2c212af60b340e06b7059814777
sdl3_version=3.4.18
sdl3_hash=9c75cf16330322c217dedd2e0609f1124f1b54b8633e763467b4684d0f4334a3
sdl3_image_version=3.4.8
sdl3_image_hash=e8223b424bc7541cf84ffff5cf7e4f24ec3711c60462cb1bd6dc1d7bd7f25477
freetype_version=2.13.3
freetype_hash=5c3a8e78f7b24c20b25b54ee575d6daa40007a5f4eea2845861c3409b3021747
brotli_version=1.2.1
brotli_hash=98d35d11a78dc453aebb7d10c3748f3f73ff78c8267c0dc697b8631f67bf7e8f

[[ -f $renpy/renpy/__init__.py && -f $renpy/setup.py ]] || {
    echo "Ren'Py's source is missing: run 'git submodule update --init third_party/renpy'" >&2
    exit 2
}
for need in cmake curl make pkg-config tar patch; do
    command -v "$need" >/dev/null || { echo "$need is required to build Ren'Py's core" >&2; exit 2; }
done
mkdir -p "$out" "$prefix/include" "$prefix/lib/pkgconfig" "$log" "$out/bin"

# ---- the SDL3 gates, on the host and for the PS5. Ren'Py 8.6's SDL3 calls that the core stands in for are renamed
# (src/core/renpy/sdl3_renames.h) to its own (hooks_sdl3.c), which must keep SDL3's signatures: the first gate compiles
# SDL3's declarations, renamed, against the core's (tests/core/renpy_sdl3_hooks_check.c), the second checks that
# every rename names a function SDL3 has, and the third that Ren'Py's compiled modules reach none of the calls the
# core must own (an SDL3 call this list does not rename would bypass the core's clock, window, OpenGL or sound).
sdl3_owned='SDL_(Init|InitSubSystem|GetTicks(NS)?|Delay(NS|Precise)?|AddTimer(NS)?|RemoveTimer|PollEvent|WaitEvent(Timeout)?|CreateWindow(WithProperties)?|GetWindowSize(InPixels)?|SetWindowSize|SetWindowFullscreen|GetWindowFlags|GetDisplay(Usable)?Bounds|Get(Current|Desktop)DisplayMode|GetFullscreenDisplayModes|GL_[A-Za-z]+|OpenAudioDevice(Stream)?|[A-Za-z]*AudioStream[A-Za-z]*|PauseAudioDevice|ResumeAudioDevice|IsGamepad|OpenGamepad|OpenJoystick)'
check_sdl3_signatures() { # <compiler> <flags>...
    "$@" -fsyntax-only -Werror "$root/tests/core/renpy_sdl3_hooks_check.c" >"$log/sdl3-signatures.log" 2>&1 || {
        echo "the core's SDL3 stand-ins do not have SDL3's signatures:" >&2
        cat "$log/sdl3-signatures.log" >&2
        exit 1
    }
}
check_sdl3_renames() { # <SDL3's include/SDL3 folder>
    local name missing=""
    for name in $(awk '$1 == "#define" && $2 ~ /^SDL_/ && $3 ~ /^dr_/ { print $2 }' "$root/src/core/renpy/sdl3_renames.h"); do
        grep -q "SDLCALL $name(" "$1"/SDL_*.h || missing+=" $name"
    done
    [[ -z $missing ]] || { echo "sdl3_renames.h renames what SDL3 ($1) does not have:$missing" >&2; exit 1; }
}
check_sdl3_reach() { # <nm> <archive of Ren'Py's modules>
    local survivors
    survivors=$("$1" -u "$2" | awk 'NF { print $NF }' | sed 's/^_//' | { grep -xE "$sdl3_owned" || true; } | sort -u |
        tr '\n' ' ')
    [[ -z $survivors ]] || { echo "Ren'Py's modules call SDL3 functions the core must stand in for: $survivors" >&2; exit 1; }
}

# SDL3's parts and SDL3_image's formats, the same on the host (where they are built) and for the PS5: SDL3 with
# the dummy video driver, the software renderer (pygame's gfxdraw), events, threads, timers and the dummy joystick,
# without audio (the core mixes), GPU or window system; SDL3_image with the formats SDL2_image 2.6.2 had for Ren'Py
# (PNG through libpng, JPEG through libjpeg, WebP, and the built-in BMP, GIF, SVG, TGA, PNM, XPM, XV), STRICT so
# that a missing one fails the build.
sdl3_subsystems=(-DSDL_STATIC=ON -DSDL_SHARED=OFF -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF
    -DSDL_AUDIO=OFF -DSDL_VIDEO=ON -DSDL_RENDER=ON -DSDL_JOYSTICK=ON -DSDL_GPU=OFF -DSDL_CAMERA=OFF -DSDL_HAPTIC=OFF
    -DSDL_HIDAPI=OFF -DSDL_POWER=OFF -DSDL_SENSOR=OFF -DSDL_DIALOG=OFF -DSDL_TRAY=OFF -DSDL_DUMMYVIDEO=ON
    -DSDL_OFFSCREEN=OFF -DSDL_OPENGL=OFF -DSDL_OPENGLES=OFF -DSDL_VULKAN=OFF -DSDL_X11=OFF -DSDL_WAYLAND=OFF
    -DSDL_KMSDRM=OFF -DSDL_DBUS=OFF -DSDL_IBUS=OFF -DSDL_LIBURING=OFF -DSDL_LIBUDEV=OFF -DSDL_DEPS_SHARED=OFF
    -DSDL_SYSTEM_ICONV=OFF -DSDL_DLOPEN_NOTES=OFF -DSDL_CCACHE=OFF -DSDL_UNIX_CONSOLE_BUILD=ON)
sdl3_image_formats=(-DBUILD_SHARED_LIBS=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DSDLIMAGE_STRICT=ON
    -DSDLIMAGE_DEPS_SHARED=OFF -DSDLIMAGE_VENDORED=OFF -DSDLIMAGE_BACKEND_STB=OFF -DSDLIMAGE_BACKEND_IMAGEIO=OFF
    -DSDLIMAGE_SAMPLES=OFF -DSDLIMAGE_TESTS=OFF -DSDLIMAGE_AVIF=OFF -DSDLIMAGE_JXL=OFF -DSDLIMAGE_TIF=OFF
    -DSDLIMAGE_LBM=OFF -DSDLIMAGE_PCX=OFF -DSDLIMAGE_XCF=OFF -DSDLIMAGE_QOI=OFF -DSDLIMAGE_WEBP_SAVE=OFF
    -DSDLIMAGE_GIF_SAVE=OFF -DSDLIMAGE_TGA_SAVE=OFF -DSDLIMAGE_ANI_SAVE=OFF)

if [[ $target == ps5 ]]; then
    source "$root/tools/renpy/ps5.sh"
    exit 0
fi

# The build machine's libraries, found by pkg-config; on macOS, Homebrew's keg-only ones too.
pc_path="$prefix/lib/pkgconfig"
if [[ $(uname -s) == Darwin ]] && command -v brew >/dev/null; then
    for keg in openssl@3 jpeg-turbo xz; do
        keg_dir=$(brew --prefix "$keg" 2>/dev/null) || continue
        [[ -d $keg_dir/lib/pkgconfig ]] && pc_path="$pc_path:$keg_dir/lib/pkgconfig"
    done
fi
export PKG_CONFIG_PATH="$pc_path${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"

# ---- fribidi (LGPL-2.1), only where the build machine has none: its library, without the documentation.
build_fribidi() {
    pkg-config --exists fribidi && return
    echo "==> [renpy] fribidi $fribidi_version"
    fetch "https://github.com/fribidi/fribidi/releases/download/v$fribidi_version/fribidi-$fribidi_version.tar.bz2" \
        "fribidi-$fribidi_version.tar.bz2" "$fribidi_hash"
    unpack "fribidi-$fribidi_version.tar.bz2" "$out/work/fribidi"
    local src="$out/work/fribidi/fribidi-$fribidi_version"
    (cd "$src" && ./configure --prefix="$prefix" --disable-shared --enable-static --with-pic CC="$cc") \
        >"$log/fribidi.log" 2>&1 || fail fribidi
    { make -C "$src/gen.tab" && make -C "$src/lib" -j"$jobs" && make -C "$src/lib" install &&
        make -C "$src" install-pkgconfigDATA; } >>"$log/fribidi.log" 2>&1 || fail fribidi
}

# ---- SDL2_image (zlib), Ren'Py 7's (tools/build-renpy7.sh links this prefix), only where the build machine has
# none: PNG, JPEG and WebP, as Ren'Py uses them.
build_sdl2_image() {
    pkg-config --exists SDL2_image && return
    echo "==> [renpy] SDL2_image $sdl2_image_version"
    fetch "https://github.com/libsdl-org/SDL_image/releases/download/release-$sdl2_image_version/SDL2_image-$sdl2_image_version.tar.gz" \
        "SDL2_image-$sdl2_image_version.tar.gz" "$sdl2_image_hash"
    unpack "SDL2_image-$sdl2_image_version.tar.gz" "$out/work/sdl2_image"
    local src="$out/work/sdl2_image/SDL2_image-$sdl2_image_version"
    (cd "$src" && ./configure --prefix="$prefix" --disable-shared --enable-static --with-pic CC="$cc" \
        --disable-imageio --disable-stb-image --disable-avif --disable-jxl --disable-tif --disable-lbm --disable-pcx \
        --disable-xcf --disable-qoi --disable-png-shared --disable-jpg-shared --disable-webp-shared) \
        >"$log/sdl2_image.log" 2>&1 || fail sdl2_image
    { make -C "$src" -j"$jobs" && make -C "$src" install; } >>"$log/sdl2_image.log" 2>&1 || fail sdl2_image
}

# ---- SDL3 (zlib), only where the build machine has none of 3.4 or newer (CI's Ubuntu has none): the parts the PS5's
# SDL3 has (tools/renpy/ps5.sh: dummy video, the software renderer, events, threads, timers, the dummy joystick), no
# audio (the core mixes), no GPU or window system.
build_sdl3() {
    pkg-config --exists 'sdl3 >= 3.4.0' && return
    echo "==> [renpy] SDL3 $sdl3_version"
    fetch "https://github.com/libsdl-org/SDL/releases/download/release-$sdl3_version/SDL3-$sdl3_version.tar.gz" \
        "SDL3-$sdl3_version.tar.gz" "$sdl3_hash"
    unpack "SDL3-$sdl3_version.tar.gz" "$out/work/sdl3"
    local src="$out/work/sdl3/SDL3-$sdl3_version" generator=() mac=()
    command -v ninja >/dev/null && generator=(-G Ninja)
    [[ $(uname -s) == Darwin ]] && mac=(-DSDL_COCOA=OFF -DSDL_METAL=OFF -DSDL_RENDER_METAL=OFF)
    cmake -S "$src" -B "$out/work/sdl3/build" "${generator[@]}" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$prefix" -DCMAKE_C_COMPILER="$cc" -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
        "${sdl3_subsystems[@]}" "${mac[@]}" >"$log/sdl3.log" 2>&1 || fail sdl3
    { cmake --build "$out/work/sdl3/build" --parallel "$jobs" && cmake --install "$out/work/sdl3/build"; } \
        >>"$log/sdl3.log" 2>&1 || fail sdl3
}

# ---- SDL3_image (zlib), only where the build machine has none (Homebrew and Ubuntu have none): the formats SDL2_image
# 2.6.2 had for Ren'Py (PNG through libpng, JPEG through libjpeg, WebP, and the built-in BMP, GIF, SVG, TGA, PNM, XPM,
# XV); STRICT fails rather than silently dropping one.
build_sdl3_image() {
    pkg-config --exists sdl3-image && return
    echo "==> [renpy] SDL3_image $sdl3_image_version"
    fetch "https://github.com/libsdl-org/SDL_image/releases/download/release-$sdl3_image_version/SDL3_image-$sdl3_image_version.tar.gz" \
        "SDL3_image-$sdl3_image_version.tar.gz" "$sdl3_image_hash"
    unpack "SDL3_image-$sdl3_image_version.tar.gz" "$out/work/sdl3_image"
    local src="$out/work/sdl3_image/SDL3_image-$sdl3_image_version" generator=() search="$prefix"
    command -v ninja >/dev/null && generator=(-G Ninja)
    # the build machine's SDL3 (Homebrew's lib/cmake/SDL3) or this prefix's; Homebrew's keg-only JPEG
    [[ $(uname -s) == Darwin ]] && command -v brew >/dev/null &&
        search="$search;$(brew --prefix jpeg-turbo 2>/dev/null);$(brew --prefix)"
    cmake -S "$src" -B "$out/work/sdl3_image/build" "${generator[@]}" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$prefix" -DCMAKE_C_COMPILER="$cc" -DCMAKE_PREFIX_PATH="$search" \
        "${sdl3_image_formats[@]}" >"$log/sdl3_image.log" 2>&1 || fail sdl3_image
    { cmake --build "$out/work/sdl3_image/build" --parallel "$jobs" && cmake --install "$out/work/sdl3_image/build"; } \
        >>"$log/sdl3_image.log" 2>&1 || fail sdl3_image
}

# ---- CPython (PSF): static, with the modules of tools/renpy/Setup.local built in. On the build machine it is also
# the Python that runs Cython and Ren'Py's setup.py.
build_python() {
    echo "==> [renpy] CPython $python_version"
    fetch "https://www.python.org/ftp/python/$python_version/Python-$python_version.tar.xz" \
        "Python-$python_version.tar.xz" "$python_hash"
    unpack "Python-$python_version.tar.xz" "$out/work/python"
    rm -rf "$out/python"
    local src="$out/work/python/Python-$python_version" ssl=()
    cp "$root/tools/renpy/Setup.local" "$src/Modules/Setup.local"
    if [[ $(uname -s) == Darwin ]]; then
        # urllib.request imports it on macOS (setuptools here; requests in the engine)
        printf '\n*static*\n_scproxy -DPy_BUILD_CORE_BUILTIN _scproxy.c $(MODULE__SCPROXY_LDFLAGS)\n' \
            >>"$src/Modules/Setup.local"
        command -v brew >/dev/null && ssl=(--with-openssl="$(brew --prefix openssl@3)")
    fi
    (cd "$src" && ./configure --prefix="$out/python" --disable-shared --with-ensurepip=no --disable-test-modules \
        "${ssl[@]}" CC="$cc") >"$log/python.log" 2>&1 || fail python
    { make -C "$src" -j"$jobs" && make -C "$src" install; } >>"$log/python.log" 2>&1 || fail python
    # the two libraries of Setup.local's modules that libpython does not hold (python3.12-config omits them)
    mkdir -p "$out/python/lib/modules"
    cp "$src/Modules/expat/libexpat.a" "$src/Modules/_hacl/libHacl_Hash_SHA2.a" "$out/python/lib/modules/"
    # The engine has no lib-dynload: every C module Ren'Py imports must be built in.
    "$out/python/bin/python3.12" - <<'PY'
import sys
need = {"_asyncio", "_bisect", "_blake2", "_bz2", "_csv", "_datetime", "_elementtree", "_hashlib", "_heapq", "_json",
        "_lzma", "_md5", "_multibytecodec", "_opcode", "_pickle", "_posixsubprocess", "_queue", "_random", "_sha1",
        "_sha2", "_sha3", "_socket", "_ssl", "_struct", "array", "binascii", "fcntl", "math", "mmap", "pyexpat",
        "select", "unicodedata", "zlib"}
missing = need - set(sys.builtin_module_names)
if missing:
    sys.exit("CPython was built without " + " ".join(sorted(missing)))
PY
}

# ---- FFmpeg (LGPL-2.1): Ren'Py's version and fixes, its decoders and demuxers (renpy-build's tasks/ffmpeg.py),
# without AV1 (Ren'Py's needs libaom), encoders, programs or the network.
build_ffmpeg() {
    echo "==> [renpy] FFmpeg $ffmpeg_version"
    fetch "https://ffmpeg.org/releases/ffmpeg-$ffmpeg_version.tar.gz" "ffmpeg-$ffmpeg_version.tar.gz" "$ffmpeg_hash"
    unpack "ffmpeg-$ffmpeg_version.tar.gz" "$out/work/ffmpeg"
    local src="$out/work/ffmpeg/ffmpeg-$ffmpeg_version" p
    for p in "$root"/tools/patches/ffmpeg-4.3.1-*.diff; do
        patch -d "$src" -p1 <"$p" >>"$log/ffmpeg.log" 2>&1 || fail ffmpeg
    done
    local decoders=flac,mp2,mp3,mp3on4,mpeg1video,mpeg2video,mpegvideo,msmpeg4v1,msmpeg4v2,msmpeg4v3,mpeg4,pcm_dvd
    decoders+=,pcm_s16be,pcm_s16le,pcm_s8,pcm_u16be,pcm_u16le,pcm_u8,theora,vorbis,opus,vp3,vp8,vp9
    local demuxers=au,avi,flac,m4v,matroska,mov,mp3,mpegps,mpegts,mpegtsraw,mpegvideo,ogg,wav
    local parsers=mpegaudio,mpegvideo,mpeg4video,vp3,vp8,vp9
    (cd "$src" && ./configure --prefix="$prefix" --cc="$cc" --enable-static --disable-shared --enable-pic \
        --disable-programs --disable-doc --disable-everything --disable-autodetect --disable-network \
        --disable-avdevice --disable-avfilter --disable-postproc --disable-x86asm --enable-zlib \
        --enable-avcodec --enable-avformat --enable-swresample --enable-swscale \
        --enable-decoder="$decoders" --enable-demuxer="$demuxers" --enable-parser="$parsers") \
        >>"$log/ffmpeg.log" 2>&1 || fail ffmpeg
    grep -q '^#define CONFIG_GPL 0' "$src/config.h" && grep -q '^#define CONFIG_NONFREE 0' "$src/config.h" || {
        echo "FFmpeg was configured with GPL or non-free parts" >&2
        exit 1
    }
    { make -C "$src" -j"$jobs" && make -C "$src" install; } >>"$log/ffmpeg.log" 2>&1 || fail ffmpeg
}

# ---- Assimp (BSD-3-Clause): glTF and STL only, as Ren'Py's build; renpy.gl2.assimp is always imported.
build_assimp() {
    echo "==> [renpy] Assimp $assimp_version"
    fetch "https://github.com/assimp/assimp/archive/refs/tags/v$assimp_version.tar.gz" \
        "assimp-$assimp_version.tar.gz" "$assimp_hash"
    unpack "assimp-$assimp_version.tar.gz" "$out/work/assimp"
    local src="$out/work/assimp/assimp-$assimp_version" generator=()
    command -v ninja >/dev/null && generator=(-G Ninja)
    cmake -S "$src" -B "$out/work/assimp/build" "${generator[@]}" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$prefix" -DCMAKE_C_COMPILER="$cc" -DCMAKE_CXX_COMPILER="$cxx" \
        -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DBUILD_SHARED_LIBS=OFF -DCMAKE_CXX_STANDARD=17 \
        -DASSIMP_NO_EXPORT=ON -DASSIMP_BUILD_TESTS=OFF -DASSIMP_BUILD_ASSIMP_TOOLS=OFF -DASSIMP_BUILD_ZLIB=OFF \
        -DASSIMP_BUILD_ALL_IMPORTERS_BY_DEFAULT=OFF -DASSIMP_BUILD_GLTF_IMPORTER=ON -DASSIMP_BUILD_STL_IMPORTER=ON \
        -DASSIMP_WARNINGS_AS_ERRORS=OFF -DASSIMP_INSTALL_PDB=OFF >"$log/assimp.log" 2>&1 || fail assimp
    { cmake --build "$out/work/assimp/build" --parallel "$jobs" && cmake --install "$out/work/assimp/build"; } \
        >>"$log/assimp.log" 2>&1 || fail assimp
}

# ---- the wheels of tools/renpy/wheels.txt of one kind, unpacked into a folder (no pip: they are pure Python)
unpack_wheels() {
    local kind=$1 into=$2 k hash url name
    rm -rf "$into"
    mkdir -p "$into"
    while read -r k hash url; do
        [[ -z $k || $k == \#* || $k != "$kind" ]] && continue
        name=${url##*/}
        fetch "$url" "$name" "$hash"
        "$py" -m zipfile -e "$cache/$name" "$into"
    done <"$root/tools/renpy/wheels.txt"
}

# The Python that runs the build (and, on the host, the engine's), with Cython and setuptools beside it.
python_key="python-2 $python_version $(digest "$root/tools/renpy/Setup.local" "$root/tools/renpy/wheels.txt") $(
    recipe build_python unpack_wheels)"
py="$out/python/bin/python3.12"
if ! fresh python "$python_key"; then
    build_python
    unpack_wheels build "$out/tools"
    printf '#!/bin/sh\nPYTHONPATH="%s" exec "%s" -m cython "$@"\n' "$out/tools" "$py" >"$out/bin/cython"
    chmod +x "$out/bin/cython"
    stamp python "$python_key"
fi
# The host core's libraries (the PS5 build makes its own).
libs_key="libs-3 $ffmpeg_version $assimp_version $fribidi_version $sdl2_image_version $sdl3_version $sdl3_image_version $(
    recipe build_fribidi build_sdl2_image build_sdl3 build_sdl3_image build_ffmpeg build_assimp) $(
    digest "$root"/tools/patches/ffmpeg-4.3.1-*.diff)"
if [[ $target == host ]] && ! fresh libs "$libs_key"; then
    build_fribidi
    build_sdl2_image # Ren'Py 7's
    build_sdl3
    build_sdl3_image
    build_ffmpeg
    build_assimp
    stamp libs "$libs_key"
fi
# ---- Ren'Py's own C: setup.py generate turns its .pyx into C in tmp/gen (Cython in-process, one file at a time: this
# build's Python has no _multiprocessing) and writes src/Setup, the modules and their sources. Each module's sources
# are compiled with -DPyInit_<short name>=PyInit_<dotted name with underscores> (as renpy-build 8.6 does: Cython keeps
# the short name, and two modules share some, such as time) and the core's renamed SDL calls, and registered in an
# inittab. Two optional modules are left out: tinyfiledialogs (renpy.tfd, desktop file dialogs; in src/Setup.tfd
# now) and renpy.gl2.live2dmodel, which needs Live2D's Cubism SDK (not free to give away; Ren'Py's own builds add it
# only where it is installed).
sdl_cflags() { pkg-config --cflags sdl3 sdl3-image freetype2 harfbuzz fribidi libpng libjpeg libwebp zlib; }
build_generate() {
    echo "==> [renpy] Ren'Py's modules as C (Cython $("$out/bin/cython" --version 2>&1 | awk '{print $NF}'))"
    local src="$out/renpy-src" generated
    rm -rf "$src" "$out/gen"
    mkdir -p "$src" "$out/gen"
    git -C "$renpy" archive HEAD | tar -x -C "$src"
    # Dulcamara's fixes to Ren'Py's C (Ren'Py 8.6's copies; tools/build-renpy7.sh applies the renpy-*.diff ones): a
    # movie or sound the system gives no thread for is ready with nothing in it, not waited for forever; Python ends
    # only once the decode threads have closed their files; a sound is opened before the mixer is made to wait; a
    # refused surface-destruction thread frees surfaces on the caller's thread instead of failing import renpy.pygame
    : >"$log/generate.log"
    patch -s "$src/src/ffmedia.c" <"$root/tools/patches/renpy8-ffmedia-no-thread.diff" >>"$log/generate.log" 2>&1 &&
        patch -s "$src/src/ffmedia.c" <"$root/tools/patches/renpy8-ffmedia-close-before-python-ends.diff" \
            >>"$log/generate.log" 2>&1 &&
        patch -s "$src/src/renpysound_core.c" <"$root/tools/patches/renpy8-renpysound-channels.diff" \
            >>"$log/generate.log" 2>&1 &&
        patch -s "$src/src/pygame/surface_deallocation.c" \
            <"$root/tools/patches/renpy8-surface-deallocation-no-thread.diff" >>"$log/generate.log" 2>&1 ||
        fail generate
    (cd "$src" && RENPY_REGENERATE_CYTHON=1 RENPY_CYTHON_SINGLETHREAD=1 PYTHONPATH="$out/tools" \
        CC="$cc" CXX="$cxx" CFLAGS="-O2" "$py" setup.py generate) >>"$log/generate.log" 2>&1 || fail generate
    generated="$src/tmp/gen"
    [[ -d $generated && -f $src/src/Setup ]] || { echo "Ren'Py's setup.py did not write $generated and src/Setup" >&2; exit 1; }
    # sources.txt: "<module> <source>", each source once (the first module that lists it: src/ftsupport.c and
    # src/pygame/SDL3_rotozoom.c serve two); the PS5 build compiles the same files
    local modules=() line parts s f
    : >"$out/sources.txt"
    while read -r line; do
        line=${line%%#*}
        read -r -a parts <<<"$line"
        [[ ${#parts[@]} -eq 0 || ${parts[0]} == renpy.tfd || ${parts[0]} == renpy.gl2.live2dmodel ]] && continue
        modules+=("${parts[0]}")
        for s in "${parts[@]:1}"; do
            f=$(cd "$src/src/$(dirname "$s")" && pwd -P)/$(basename "$s")
            [[ -f $f ]] || { echo "src/Setup names $s, which setup.py did not write" >&2; exit 1; }
            grep -q " $f\$" "$out/sources.txt" || printf '%s %s\n' "${parts[0]}" "$f" >>"$out/sources.txt"
        done
    done <"$src/src/Setup"
    printf '%s\n' "${modules[@]}" >"$out/modules.txt"
    # each source's object is named after its file: two distinct sources must not share a name
    s=$(awk '{ n = $2; sub(/.*\//, "", n); sub(/\.[^.]*$/, "", n); print n }' "$out/sources.txt" | sort | uniq -d)
    [[ -z $s ]] || { echo "two of Ren'Py's sources would share an object name: $s" >&2; exit 1; }
    {
        printf '/* Dulcamara - written by tools/build-renpy.sh: the engine'"'"'s compiled modules, built in. */\n'
        printf '#include <Python.h>\n\n'
        for s in "${modules[@]}"; do printf 'PyMODINIT_FUNC PyInit_%s(void);\n' "${s//./_}"; done
        printf '\nstatic struct _inittab renpy_modules[] = {\n'
        for s in "${modules[@]}"; do printf '    {"%s", PyInit_%s},\n' "$s" "${s//./_}"; done
        printf '    {NULL, NULL},\n};\n\nvoid renpy_extend_inittab(void)\n{\n    PyImport_ExtendInittab(renpy_modules);\n}\n'
    } >"$out/gen/inittab.c"
}

build_modules() {
    echo "==> [renpy] Ren'Py's modules"
    local src="$out/renpy-src" objects="$out/modules" generated="$out/renpy-src/tmp/gen"
    rm -rf "$objects"
    mkdir -p "$objects"
    : >"$log/modules.log"
    # this build's own headers first: the build machine may have other versions (Homebrew's FFmpeg)
    local cflags=(-O2 -g -fPIC -w -fno-strict-aliasing -include "$root/src/core/renpy/sdl3_renames.h"
        -I"$src/src" -I"$generated" -I"$prefix/include" $("$out/python/bin/python3.12-config" --includes)
        $(sdl_cflags))
    # compile every source once, $jobs at a time
    local pids=() objs=() module f o init
    while read -r module f; do
        o="$objects/$(basename "${f%.*}").o"
        objs+=("$o")
        init="-DPyInit_${module##*.}=PyInit_${module//./_}"
        if [[ $f == *.cc || $f == *.cpp ]]; then
            "$cxx" -std=c++17 "${cflags[@]}" "$init" -c "$f" -o "$o" >>"$log/modules.log" 2>&1 &
        else
            "$cc" -std=gnu99 "${cflags[@]}" "$init" -c "$f" -o "$o" >>"$log/modules.log" 2>&1 &
        fi
        pids+=($!)
        if (( ${#pids[@]} >= jobs )); then wait "${pids[0]}" || fail modules; pids=("${pids[@]:1}"); fi
    done <"$out/sources.txt"
    for f in "${pids[@]}"; do wait "$f" || fail modules; done
    rm -f "$out/librenpy-modules.a"
    ar rcs "$out/librenpy-modules.a" "${objs[@]}"
}

# ---- the engine folder (renpy8/): Ren'Py's Python (compiled; the app folder may be read-only), Ren'Py's common
# scripts and fonts, renpy.py, the boot script, the standard library (compiled, in an uncompressed zip, so that
# zipimport needs nothing) and the pure-Python packages of tools/renpy/wheels.txt.
build_engine() {
    echo "==> [renpy] the engine folder"
    local src="$out/renpy-src" engine="$out/assets/renpy8"
    rm -rf "$engine"
    mkdir -p "$engine/lib"
    cp -R "$src/renpy" "$engine/renpy"
    find "$engine/renpy" \( -name '*.pyx' -o -name '*.pxd' -o -name '*.pxi' -o -name '*.c' -o -name '*.c.dynamic' \
        -o -name '*.cc' -o -name '*.h' \) -delete
    cp "$src/renpy.py" "$engine/renpy.py"
    patch -s -d "$engine" -p1 <"$root/tools/patches/renpy8-savepaths.patch"
    patch -s -d "$engine" -p1 <"$root/tools/patches/renpy8-archive-bytecode.patch"
    cp "$root/src/core/renpy/savepaths.py" "$engine/dulcamara_savepaths.py"
    # what Ren'Py's own distribution writes: without it Ren'Py looks for its version in a git checkout
    printf "branch = 'fix'\nnightly = False\nofficial = False\nversion = '%s'\nversion_name = '%s'\n" \
        "$renpy_version" "$renpy_version_name" >"$engine/renpy/vc_version.py"
    cp "$root/src/core/renpy/boot.py" "$engine/dulcamara_boot.py"
    cp "$root/src/core/renpy/errors.py" "$engine/dulcamara_errors.py"
    unpack_wheels engine "$engine/lib/site-packages"
    # co_filename is what a traceback shows, on the console too: compile from the engine's root, so that no .pyc
    # names the build machine's folder
    (cd "$engine" && "$py" -m compileall -q -j 1 --invalidation-mode unchecked-hash renpy lib/site-packages) \
        >"$log/engine.log" 2>&1 || fail engine
    "$py" - "$out/python/lib/python3.12" "$engine/lib/python312.zip" <<'PY' >>"$log/engine.log" 2>&1 || fail engine
import importlib.util, pathlib, py_compile, sys, tempfile, zipfile
stdlib, zip_path = pathlib.Path(sys.argv[1]), sys.argv[2]
skip = {"test", "idlelib", "tkinter", "turtledemo", "ensurepip", "lib2to3", "pydoc_data", "site-packages",
        "lib-dynload", "__phello__", "venv"}
with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_STORED) as z, tempfile.TemporaryDirectory() as tmp:
    for source in sorted(stdlib.rglob("*.py")):
        relative = source.relative_to(stdlib)
        if relative.parts[0] in skip or relative.parts[0].startswith("config-"):
            continue
        compiled = pathlib.Path(tmp) / "m.pyc"
        py_compile.compile(str(source), cfile=str(compiled), dfile=str(relative), doraise=True,
                           invalidation_mode=py_compile.PycInvalidationMode.UNCHECKED_HASH)
        z.write(compiled, str(relative.with_suffix(".pyc")))
PY
}

generate_key="generate-3 $(git -C "$renpy" rev-parse HEAD) $python_key $(recipe build_generate) $(
    digest "$root"/tools/patches/renpy8-*.diff)"
if ! fresh generate "$generate_key"; then
    build_generate
    stamp generate "$generate_key"
fi
engine_key="engine-4 $renpy_version $generate_key $(recipe build_engine) $(
    digest "$root/tools/patches/renpy8-savepaths.patch" "$root/tools/patches/renpy8-archive-bytecode.patch" "$root/src/core/renpy/savepaths.py" "$root"/src/core/renpy/{boot,errors}.py "$root/tools/renpy/wheels.txt")"
if ! fresh engine "$engine_key"; then
    build_engine
    stamp engine "$engine_key"
fi
if [[ $target == engine ]]; then
    echo "==> [renpy] the engine in $out/assets/renpy8, and Ren'Py's modules as C"
    exit 0
fi
modules_key="modules-6 $generate_key $libs_key $(recipe build_modules sdl_cflags) $(
    digest "$root/src/core/renpy/sdl3_renames.h")"
if ! fresh modules "$modules_key"; then
    build_modules
    stamp modules "$modules_key"
fi
check_sdl3_signatures "$cc" -I"$prefix/include" $(sdl_cflags)
check_sdl3_renames "$(pkg-config --variable=includedir sdl3)/SDL3"
check_sdl3_reach nm "$out/librenpy-modules.a"
echo "==> [renpy] $(wc -l <"$out/modules.txt" | tr -d ' ') Ren'Py modules built in, the engine in $out/assets/renpy8"

# ---- the core and its checks: always rebuilt (a few seconds). The core's own C is warning-free. Ren'Py 8.6's core
# is the SDL3 one: hooks_sdl3.c, and input.c built with DR_SDL3.
libretro="$root/third_party/easyrpg-player/builds/libretro/libretro-common/include"
[[ -f $libretro/libretro.h ]] || { echo "libretro.h is missing: run 'git submodule update --init third_party/easyrpg-player'" >&2; exit 2; }
check="$out/core-check"
mkdir -p "$check"
own_flags=(-std=c11 -D_DEFAULT_SOURCE -D_DARWIN_C_SOURCE -O1 -g -Wall -Wextra -Werror -pthread)
if [[ $(uname -s) == Darwin ]]; then
    gl_backend="$root/src/core/renpy/gl_cgl.c"
    gl_libs=(-framework OpenGL)
else
    gl_backend="$root/src/core/renpy/gl_egl.c"
    gl_libs=($(pkg-config --libs egl))
fi
echo "==> [renpy] the core's checks"
"$cc" "${own_flags[@]}" -fsanitize=address,undefined -fno-sanitize-recover=all \
    "$root/tests/core/renpy_unit.c" "$root"/src/core/renpy/{handoff,frames,audio,gl,log}.c "$gl_backend" \
    "${gl_libs[@]}" -lm -o "$check/renpy-unit" >"$log/core.log" 2>&1 || fail core

echo "==> [renpy] the core and its headless frontend"
objects=()
for f in core python hooks_sdl3 input log handoff frames audio gl; do
    "$cc" "${own_flags[@]}" -DDR_SDL3=1 -I"$libretro" $("$out/python/bin/python3.12-config" --includes) $(sdl_cflags) \
        -c "$root/src/core/renpy/$f.c" -o "$check/$f.o" >>"$log/core.log" 2>&1 || fail core
    objects+=("$check/$f.o")
done
# The headless native-save integration uses the production background service.
for f in maintenance saves sha256; do
    "$cc" "${own_flags[@]}" -c "$root/src/$f.c" -o "$check/save_$f.o" >>"$log/core.log" 2>&1 || fail core
    objects+=("$check/save_$f.o")
done
"$cc" "${own_flags[@]}" -c "$gl_backend" -o "$check/gl_backend.o" >>"$log/core.log" 2>&1 || fail core
"$cc" -O1 -g -w $("$out/python/bin/python3.12-config" --includes) -c "$out/gen/inittab.c" -o "$check/inittab.o" \
    >>"$log/core.log" 2>&1 || fail core
"$cc" "${own_flags[@]}" -I"$libretro" -c "$root/tests/core/renpy_headless.c" -o "$check/renpy_headless.o" \
    >>"$log/core.log" 2>&1 || fail core
# What Python's built-in modules link (python3.12-config leaves them out): its LOCALMODLIBS, but for the two
# archives of its own build, which python/lib/modules holds. Before the other libraries, so that their folders
# (Homebrew's lib, which may hold another OpenSSL) come after the ones Python was built with.
python_modlibs=$("$py" -c "import sysconfig; print(' '.join(w for w in sysconfig.get_config_var('LOCALMODLIBS').split() if not w.endswith('.a')))")
# Ren'Py's modules, then what they use: FFmpeg, Assimp, SDL3_image and SDL3, the text libraries, Python.
"$cxx" -o "$check/renpy-headless" "$check/renpy_headless.o" "${objects[@]}" "$check/gl_backend.o" \
    "$check/inittab.o" "$out/librenpy-modules.a" \
    -L"$prefix/lib" -lavformat -lavcodec -lswscale -lswresample -lavutil -lassimp \
    $("$out/python/bin/python3.12-config" --embed --ldflags) "$out"/python/lib/modules/*.a $python_modlibs \
    $(pkg-config --static --libs sdl3-image sdl3) $(pkg-config --libs freetype2 harfbuzz fribidi libpng libjpeg libwebp zlib) \
    "${gl_libs[@]}" -pthread -lm \
    >>"$log/core.log" 2>&1 || fail core
# ---- Ren'Py's common scripts, compiled into the engine by Ren'Py's own compile command, run by the core: the console's
# app folder is read-only, and Ren'Py would otherwise compile them at every start.
compile_key="compile-2 $engine_key $(digest "$root/tools/renpy/compile_common.rpy")"
if ! fresh compile "$compile_key"; then
    echo "==> [renpy] Ren'Py's common scripts, compiled"
    find "$out/assets/renpy8/renpy/common" \( -name '*.rpyc' -o -name '*.rpymc' \) -delete
    rm -rf "$out/work/compile"
    mkdir -p "$out/work/compile/game/game"
    cp "$root/tools/renpy/compile_common.rpy" "$out/work/compile/game/game/script.rpy"
    DULCAMARA_RENPY_COMMAND=compile "$check/renpy-headless" "$out/assets" compile "$out/work/compile/game" \
        "$out/work/compile/data" >"$log/compile.log" 2>&1 || fail compile
    missing=$(find "$out/assets/renpy8/renpy/common" \( -name '*.rpy' -o -name '*.rpym' \) | while read -r f; do [[ -f ${f}c ]] || echo "$f"; done)
    [[ -z $missing ]] || { echo "Ren'Py did not compile: $missing" >&2; exit 1; }
    stamp compile "$compile_key"
fi
echo "==> [renpy] $check/renpy-headless"
