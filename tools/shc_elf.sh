#!/bin/sh
# usage (from the repository root): tools/shc_elf.sh <input.c> <out.o>
# Compiles one PS2-tree file for DC with stock SHC 5.1r04 (Capcom's flags) and converts SHC's
# SYSROF object to ELF with Hitachi's elfcnv from the same bundle, for sh-elf-ld.
# Paths must be relative and short (SHC's parameter buffer).
set -e
in=$1; out=$2
tmp=$(mktemp -d tmp/t.XXXXXX)
win() { echo "$1" | tr / '\\'; }
SHC_LIB=$(win cc/shc-v5.1r04/bin) SHC_TMP=$(win "$tmp") \
  "${WIBO:-wibo}" cc/shc-v5.1r04/bin/shc.exe "$(win "$in")" \
  -cpu=sh4 -endian=little -division=cpu -pic=0 \
  '-include=out\pi932,out\pi932\sdk,out\pi932\cri,out\pi932\cri\ee,pi,pi\sdk,pi\gcc,pi\cri,pi\cri\ee' \
  -optimize=1 -speed -define=DEBUG,M2CTX,TARGET_DC -macsave=0 -double=float \
  "-objectfile=$(win "$tmp/o.obj")" "-listfile=$(win "$tmp/o.lst")" -show=object,noinclude,nostatistics,nosource \
  > "$tmp/log" 2>&1 || { cat "$tmp/log" >&2; rm -rf "$tmp"; exit 1; }
"${WIBO:-wibo}" cc/shc-v5.1r04/bin/elfcnv.exe "$(win "$tmp/o.obj")" "$(win "$tmp/o.elf")" \
  > "$tmp/log" 2>&1 || { cat "$tmp/log" >&2; rm -rf "$tmp"; exit 1; }
# elfcnv drops local symbols, so static functions have none: add them from the listing
# ("; function: name" at its offset). It also writes an empty .comment, which objdiff misreads
# as Metrowerks metadata.
B=${SH_BIN:+$SH_BIN/}
"${B}sh-elf-nm" "$tmp/o.elf" | awk '{ print $NF }' > "$tmp/have"
tr -d "\r" < "$tmp/o.lst" | awk '/; function: / { off = ""
        for (i = 1; i <= NF; i++) if ($i ~ /^[0-9A-F]{8}$/) { off = $i; break }
        name = "_" $NF; if (off != "") print name, off }' |
  awk 'NR == FNR { have[$1] = 1; next } !($1 in have) { printf "--add-symbol\n%s=.text:0x%s,local,function\n", $1, $2 }' \
    "$tmp/have" - > "$tmp/args"
# (no xargs: macOS xargs runs nothing on empty input; the arguments hold no spaces)
"${B}sh-elf-objcopy" --remove-section .comment $(cat "$tmp/args") "$tmp/o.elf" "$out"
rm -rf "$tmp"
