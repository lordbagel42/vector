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

# Extract Buildroot and apply patches-buildroot/ (for example the
# systemd 257 pin). Record a hash of the patches in the extracted
# tree and re-extract when it changes, so adding a patch can never
# be silently missed by an older extracted tree.
PATCH_HASH_FILE="$BR_SRC/.wireos-patches.sha256"
PATCH_HASH=$(cat "$HERE"/patches-buildroot/*.patch 2>/dev/null | sha256sum | cut -d' ' -f1)
if [ ! -d "$BR_SRC" ] || [ "$(cat "$PATCH_HASH_FILE" 2>/dev/null || true)" != "$PATCH_HASH" ]; then
  if [ -d "$BR_SRC" ]; then
    echo "build.sh: patches-buildroot changed, re-extracting Buildroot $BR_VERSION" >&2
    rm -rf "$BR_SRC"
  fi
  mkdir -p "$BR_SRC"
  curl -fsSL "https://buildroot.org/downloads/buildroot-$BR_VERSION.tar.xz" | tar -xJ --strip-components=1 -C "$BR_SRC"
  for p in "$HERE"/patches-buildroot/*.patch; do
    [ -e "$p" ] && patch -d "$BR_SRC" -p1 < "$p"
  done
  echo "$PATCH_HASH" > "$PATCH_HASH_FILE"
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
