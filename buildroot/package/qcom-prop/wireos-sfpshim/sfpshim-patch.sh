#!/bin/sh
# Buildroot adaptation of meta-qcom/classes/sfpshim.bbclass sfpshim_patch().
# Usage: sfpshim-patch.sh <staging-dir> <destdir>
# $1 holds rename.map (staging usr/share/sfpshim); $2 is the tree patched
# in place, or $3.. are explicit files to patch (scoped to one package).
# READELF defaults to ${CROSS_COMPILE}readelf; PATCHELF defaults to patchelf.
# Yocto uses patchelf 0.18 --rename-dynamic-symbols; Buildroot ships 0.13,
# backported globally in buildroot/patches/patchelf/. objcopy
# --redefine-syms does not rename .dynsym entries in stripped shared
# libraries, so it cannot be used here.
set -eu
SFPSHIM_DIR=$1; D=$2; shift 2
READELF=${READELF:-${CROSS_COMPILE}readelf}
PATCHELF=${PATCHELF:-patchelf}
map=${SFPSHIM_DIR}/rename.map
renamed=$(awk '{print $1}' "$map" | tr '\n' '|' | sed 's/|$//')
{ if [ $# -gt 0 ]; then printf '%s\n' "$@"; else find "$D" -type f; fi; } | while read -r f; do
	[ "$(od -An -c -N4 "$f" 2>/dev/null | tr -d ' ')" = "177ELF" ] || continue
	hdr=$($READELF -h "$f" 2>/dev/null) || continue
	echo "$hdr" | grep -qE 'Type:[[:space:]]+(DYN|EXEC)' || continue
	echo "$hdr" | grep -qE 'Flags:[[:space:]]+0x5000000,' || continue
	if $READELF -d "$f" 2>/dev/null | grep -q '(NEEDED).*[ld-linux.so.3]'; then
		$PATCHELF --replace-needed ld-linux.so.3 ld-linux-armhf.so.3 "$f"
	fi
	if $READELF -l "$f" 2>/dev/null | grep -q 'interpreter: /lib/ld-linux.so.3]'; then
		$PATCHELF --set-interpreter /lib/ld-linux-armhf.so.3 "$f"
	fi
	syms=$($READELF --dyn-syms -W "$f" 2>/dev/null | awk '$7=="UND"{print $8}' | sed 's/@.*//' | grep -xE "$renamed" | sort -u || true)
	if [ -n "$syms" ]; then
		args=""; for s in $syms; do args="$args --clear-symbol-version $s"; done
		# shellcheck disable=SC2086
		$PATCHELF $args --add-needed libsfpshim.so "$f"
		# Separate invocation: renameDynamicSymbols + addNeeded in one run
		# corrupt .dynstr (stale shdr from the first replaceSection). Re-reading
		# the file between the two rewrites avoids it.
		$PATCHELF --rename-dynamic-symbols "$map" "$f"
	fi
done
