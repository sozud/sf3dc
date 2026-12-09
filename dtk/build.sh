#!/bin/sh
# Split 1ST_READ.BIN with dtk-multi, compile the C units listed in config/c_units.txt with
# SHC, link everything with sh-elf-ld and compare with the original.
# usage (from dtk/): ./build.sh
# Tools (see the README): DTK (dtk-multi with SH-4 support), SH_BIN (directory of the
# sh-elf binutils), WIBO (wibo, runs SHC's Windows executables); SHC itself at ../cc.
set -e
DTK=${DTK:-dtk}
SH_BIN=${SH_BIN:+$SH_BIN/}
rm -f build/1ST_READ.elf build/1ST_READ.BIN
"$DTK" dol split config/config.yml build 2>&1 | grep -E 'WARN|ERROR|Failed|Caused' || true

# C units: "<unit> <source relative to the repository root>". SHC reads Shift-JIS and C89, so
# each source is converted first (tools/ps2fix.awk), as are the few UTF-8 headers (pi932.sh)
mkdir -p build/c ../tmp
(cd .. && tools/pi932.sh 2>/dev/null)
while read -r unit src; do
    case "$unit" in ''|'#'*) continue ;; esac
    iconv -f UTF-8 -t CP932 "../$src" | LC_ALL=C awk -f ../tools/ps2fix.awk > "build/c/$unit.c"
    (cd .. && tools/shc_elf.sh "dtk/build/c/$unit.c" "dtk/build/c/$unit.o")
    echo "C unit: $unit ($src)"
done < config/c_units.txt

./gen_ld.sh > build/link.ld
objs=$(awk '{print $3}' build/units.txt | sort -u)
"${SH_BIN}sh-elf-ld" -EL --no-warn-rwx-segments -T build/link.ld -o build/1ST_READ.elf $objs
"${SH_BIN}sh-elf-objcopy" -O binary build/1ST_READ.elf build/1ST_READ.BIN
if cmp -s build/1ST_READ.BIN ../files/1ST_READ.BIN; then
    echo "OK: build/1ST_READ.BIN matches"
else
    echo "MISMATCH: $(cmp -l build/1ST_READ.BIN ../files/1ST_READ.BIN | wc -l | tr -d ' ') bytes differ" >&2
    exit 1
fi
