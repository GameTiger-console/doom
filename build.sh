#!/bin/sh
# Builds doom.tiger for the microSD card. Needs what the firmware needs, and git and
# Python. Downloads rp2040-doom and pico-extras into the build folder.
# Uses the GameTiger SDK in the submodule sdk.
# Usage: PICO_SDK_PATH=... build.sh [build folder]
set -e
cd "$(dirname "$0")"
HERE=$PWD
BUILD=${1:-$HERE/build}
: "${PICO_SDK_PATH:?Set this to the folder of the Pico SDK}"
SDK=$HERE/sdk
if [ ! -f "$SDK/src/engine/applink.h" ]; then
    echo "The submodule sdk is missing. Run: git submodule update --init sdk" >&2
    exit 1
fi

DOOM_COMMIT=29a453c980918a03e40fc8b69b024e7a3bdb5dc2
EXTRAS_COMMIT=52fd7a786ce47c989afeaee67e0c6aebee56ed2d
DATA_ADDRESS=0x10250000 # Behind the program. sdk/tools/pack.py checks this.

# Gets one commit of a repository
fetch() {
    [ "$(git -C "$1" rev-parse HEAD 2>/dev/null)" = "$3" ] && return
    git init -q "$1"
    git -C "$1" fetch -q --depth 1 "$2" "$3"
    git -C "$1" checkout -q FETCH_HEAD
}

mkdir -p "$BUILD"
BUILD=$(cd "$BUILD" && pwd)
fetch "$BUILD/rp2040-doom" https://github.com/kilograham/rp2040-doom.git $DOOM_COMMIT
fetch "$BUILD/pico-extras" https://github.com/raspberrypi/pico-extras.git $EXTRAS_COMMIT
git -C "$BUILD/rp2040-doom" checkout -q .
git -C "$BUILD/rp2040-doom" apply "$HERE/rp2040-doom.patch"

cmake -S "$BUILD/rp2040-doom" -B "$BUILD/out" -DCMAKE_BUILD_TYPE=MinSizeRel \
    -DPICO_SDK_PATH="$PICO_SDK_PATH" -DPICO_BOARD=gametiger_rp2040 -DPICO_BOARD_HEADER_DIRS="$SDK/boards" \
    -DPICO_EXTRAS_PATH="$BUILD/pico-extras" -DGAMETIGER="$HERE/gametiger" \
    -DGAMETIGER_SDK="$SDK" -DGAMETIGER_WAD_ADDRESS=$DATA_ADDRESS $CMAKE_OPTIONS
cmake --build "$BUILD/out" --target doom_tiny -j8
python3 "$SDK/tools/pack.py" "$BUILD/out/src/doom_tiny.bin" "$BUILD/doom.tiger" keys.txt "$BUILD/rp2040-doom/doom1.whx" $DATA_ADDRESS
