#!/bin/sh

set -e

# install packages if they're not installed.
if [ ! -d "Packages" ]; then
    sh scripts/install-packages.sh
fi

rojo serve build.project.json \
    & rojo sourcemap default.project.json -o sourcemap.json --include-non-scripts \
    & ROBLOX_DEV=true darklua process --config .darklua.json --watch src/ dist/
