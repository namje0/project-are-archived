#!/bin/sh

set -e

# install packages if they're not installed.
if [ ! -d "Packages" ]; then
    sh scripts/install-packages.sh
fi

rojo sourcemap default.project.json -o sourcemap.json --include-non-scripts
curl -O https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/main/scripts/globalTypes.d.luau

luau-lsp analyze --definitions=globalTypes.d.luau --base-luaurc=.luaurc \
    --sourcemap=sourcemap.json --settings=.vscode/settings.json \
    --ignore Packages/**/*.lua --ignore Packages/**/*.luau --ignore ServerPackages/**/*.lua --ignore ServerPackages/**/*.luau \
    src/