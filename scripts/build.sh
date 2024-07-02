#!/bin/sh

set -e

# install packages if they're not installed.
if [ ! -d "Packages" ]; then
    sh scripts/install-packages.sh
fi

rojo sourcemap default.project.json -o sourcemap.json --include-non-scripts
ROBLOX_DEV=false darklua process --config .darklua.json src/ dist/
rojo build build.project.json -o game.rbxlx