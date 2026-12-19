#!/usr/bin/env bash
# Build firmware locally using the ZMK checkout in ~/zmk.
#   ./build.sh                  build egret
#   ./build.sh reviung41 ...    build the named shields
#   ./build.sh all              build egret, reviung34_nate and reviung41
# Output: firmware/<shield>.uf2
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
zmk="${ZMK_DIR:-$HOME/zmk}"
board="${BOARD:-nice_nano//zmk}"
image="zmkfirmware/zmk-build-arm:stable"

[ $# -eq 0 ] && set -- egret
[ "$1" = all ] && set -- egret reviung34_nate reviung41
mkdir -p "$repo/firmware"

for shield in "$@"; do
    echo "== $shield ($board)"
    docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -e JOBS \
        -v "$zmk:/zmk" -v "$repo/config:/config:ro" -w /zmk/app "$image" \
        bash -c 'git config --global --add safe.directory "*" && west zephyr-export >/dev/null &&
                 west build -p ${JOBS:+-o=-j$JOBS} -d "build/$1" -b "$2" -- -DSHIELD="$1" -DZMK_CONFIG=/config' \
        _ "$shield" "$board"
    cp "$zmk/app/build/$shield/zephyr/zmk.uf2" "$repo/firmware/$shield.uf2"
    echo "-> firmware/$shield.uf2"
done
