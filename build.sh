#!/bin/sh
# Builds doom.tiger for the microSD card. Needs what the firmware needs, and git and
# Python. Downloads rp2040-doom and pico-extras into the build folder.
# Uses the headers of the firmware of GameTiger, which has this repository in apps/doom.
# Usage: PICO_SDK_PATH=... [GAMETIGER_PATH=...] build.sh [build folder]
set -e
cd "$(dirname "$0")"
HERE=$PWD
BUILD=${1:-$HERE/build}
: "${PICO_SDK_PATH:?Set this to the folder of the Pico SDK}"
FIRMWARE=${GAMETIGER_PATH:-$HERE/../..}/firmware
if [ ! -f "$FIRMWARE/src/engine/applink.h" ]; then
    echo "There is no GameTiger firmware in $FIRMWARE. Build Doom in apps/doom of GameTiger:" >&2
    echo "git clone --recurse-submodules https://github.com/codetiger/GameTiger" >&2
    echo "Or set GAMETIGER_PATH to a copy of GameTiger." >&2
    exit 1
fi
FIRMWARE=$(cd "$FIRMWARE" && pwd)

DOOM_COMMIT=29a453c980918a03e40fc8b69b024e7a3bdb5dc2
EXTRAS_COMMIT=52fd7a786ce47c989afeaee67e0c6aebee56ed2d
DATA_ADDRESS=0x10250000 # Behind the program. pack.py checks this.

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
    -DPICO_SDK_PATH="$PICO_SDK_PATH" -DPICO_BOARD=gametiger_rp2040 -DPICO_BOARD_HEADER_DIRS="$FIRMWARE/boards" \
    -DPICO_EXTRAS_PATH="$BUILD/pico-extras" -DGAMETIGER="$HERE/gametiger" \
    -DGAMETIGER_FIRMWARE="$FIRMWARE" -DGAMETIGER_WAD_ADDRESS=$DATA_ADDRESS $CMAKE_OPTIONS
cmake --build "$BUILD/out" --target doom_tiny -j8
python3 pack.py "$BUILD/out/src/doom_tiny.bin" "$BUILD/doom.tiger" "$BUILD/rp2040-doom/doom1.whx" $DATA_ADDRESS
