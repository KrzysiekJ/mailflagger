#!/usr/bin/env bash
set -euo pipefail

VERSION=$(python3 -c "import tomllib; print(tomllib.load(open('pyproject.toml', 'rb'))['project']['version'])")
PY_VERSIONS=(${PY_VERSIONS:-3.14 3.15})
PLATFORMS=(
    "win_amd64:x86_64-pc-windows-msvc"
    "macosx_arm64:aarch64-apple-darwin"
    "macosx_x86_64:x86_64-apple-darwin"
)

trap 'rm -rf "${tmp:-}"' EXIT
mkdir -p dist

for py in "${PY_VERSIONS[@]}"; do
    for entry in "${PLATFORMS[@]}"; do
        label="${entry%%:*}"
        target="${entry#*:}"
        tmp=$(mktemp -d)
        uv pip install --target "$tmp" --python-platform "$target" --python-version "$py" "$@" \
            "mailflagger[GUI]==$VERSION" mailflagger_ercoin mailflagger_banking
        uvx shiv --site-packages "$tmp" --compressed -p "/usr/bin/env python3" -e mailflagger.cmd:main \
            -o "dist/mailflagger-$VERSION-py${py//./}-$label.pyz"
        rm -rf "$tmp"
    done
done
