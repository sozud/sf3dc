#!/bin/sh
# Writes build/link.ld: each section of config/config.yml at its address, holding the units'
# objects in address order. A unit with a compiled object build/c/<unit>.o (from its C
# source) links that instead of dtk's split object.
# usage (from dtk/): ./gen_ld.sh > build/link.ld
set -e

# "section address object" for every unit
{
    # dtk's automatic units: auto_NN_<address>_<section>
    sed -n 's/.*"object": "build\/obj\/\(auto_[0-9]*_\([0-9A-F]*\)_\([a-z]*\)\)\.o".*/.\3 \2 build\/obj\/\1.o/p' build/config.json
    # named units from config/splits.txt
    awk '
        /^[^\t ].*:$/ && $0 != "Sections:" { unit = substr($0, 1, length($0) - 1); next }
        unit != "" && /start:0x/ {
            split($2, a, "0x")
            base = unit; sub(/\.c$/, "", base)
            obj = "build/obj/" base ".o"
            c = "build/c/" base ".o"
            if ((getline line < c) >= 0) { obj = c; close(c) }
            print $1, a[2], obj
        }
    ' config/splits.txt
} | sort -k1,1 -k2,2 > build/units.txt

echo "ENTRY(fn_8C010000)"
echo "SECTIONS"
echo "{"
sed -n 's/^- { name: \([^,]*\), start: 0x\([0-9A-F]*\),.*/\1 \2/p' config/config.yml | while read -r name addr; do
    printf '    %s 0x%s : {' "$name" "$addr"
    awk -v s="$name" '$1 == s { printf " %s(%s)", $3, s }' build/units.txt
    echo " }"
done
echo "    /DISCARD/ : { *(*) }"
echo "}"
