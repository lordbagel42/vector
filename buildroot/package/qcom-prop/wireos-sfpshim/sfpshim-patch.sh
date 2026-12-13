#!/bin/sh
# Buildroot adaptation of meta-qcom/classes/sfpshim.bbclass sfpshim_patch().
# Usage: sfpshim-patch.sh <staging-dir> <destdir>
# $1 holds rename.map (staging usr/share/sfpshim); $2 is patched in place.
# READELF/OBJCOPY default to ${CROSS_COMPILE}<tool>; PATCHELF defaults to patchelf.
# Yocto uses `patchelf --rename-dynamic-symbols $map`; Buildroot's patchelf 0.13
# lacks that, so rename with objcopy --redefine-syms first (same result: the
# renamed symbols stay dynamic UND imports resolved from libsfpshim.so).
set -eu
SFPSHIM_DIR=$1; D=$2
READELF=${READELF:-${CROSS_COMPILE}readelf}
OBJCOPY=${OBJCOPY:-${CROSS_COMPILE}objcopy}
PATCHELF=${PATCHELF:-patchelf}
map=${SFPSHIM_DIR}/rename.map
renamed=$(awk '{print $1}' "$map" | tr '\n' '|' | sed 's/|$//')
tmpmap=$(mktemp)
find "$D" -type f | while read -r f; do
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
		awk -v syms="$syms" 'BEGIN{split(syms,a," "); for(i in a) m[a[i]]=1} ($1 in m){print}' "$map" > "$tmpmap.tmp"
		mv "$tmpmap.tmp" "$tmpmap"
		$OBJCOPY --redefine-syms "$tmpmap" "$f"
		args=""; for s in $syms; do args="$args --clear-symbol-version $s"; done
		# shellcheck disable=SC2086
		$PATCHELF $args --add-needed libsfpshim.so "$f"
	fi
done
rm -f "$tmpmap"
