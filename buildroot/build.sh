#!/bin/bash
# Build the WireOS Buildroot image. Usage: buildroot/build.sh [make targets...]
# Env: BR_OUTPUT (default buildroot/output), BR2_DL_DIR (default buildroot/dl), BR2_CCACHE_DIR (default ~/.buildroot-ccache)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
BR_VERSION=2026.02.3
BR_SRC=${BR_SRC:-$HERE/.buildroot-$BR_VERSION}
BR_OUTPUT=${BR_OUTPUT:-$HERE/output}
export BR2_DL_DIR=${BR2_DL_DIR:-$HERE/dl}
export BR2_CCACHE_DIR=${BR2_CCACHE_DIR:-$HOME/.buildroot-ccache}

if [ ! -d "$BR_SRC" ]; then
  mkdir -p "$BR_SRC"
  curl -fsSL "https://buildroot.org/downloads/buildroot-$BR_VERSION.tar.xz" | tar -xJ --strip-components=1 -C "$BR_SRC"
  # Patches to Buildroot itself (for example the systemd 257 pin), applied once in order.
  for p in "$HERE"/patches-buildroot/*.patch; do
    [ -e "$p" ] && patch -d "$BR_SRC" -p1 < "$p"
  done
fi

mkdir -p "$BR_OUTPUT"
if [ ! -f "$BR_OUTPUT/.config" ] || [ -n "${RECONFIGURE:-}" ]; then
  cat "$HERE/configs/vector_defconfig" "$HERE"/configs/fragments/*.config > "$BR_OUTPUT/merged_defconfig"
  make -C "$BR_SRC" O="$BR_OUTPUT" BR2_EXTERNAL="$HERE" BR2_DEFCONFIG="$BR_OUTPUT/merged_defconfig" defconfig
fi
# `build.sh defconfig` would run a plain `defconfig`, which resets
# .config to Buildroot's default defconfig and wipes the fragments
# merged above. Strip a literal "defconfig" target (we already ran
# defconfig with BR2_DEFCONFIG when configuring).
ARGS=()
for a in "$@"; do
  [ "$a" = "defconfig" ] || ARGS+=("$a")
done
set -- "${ARGS[@]}"
make -C "$BR_SRC" O="$BR_OUTPUT" BR2_EXTERNAL="$HERE" "$@"
