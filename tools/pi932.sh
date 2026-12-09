#!/bin/sh
# usage (from the repository root): tools/pi932.sh
# SHC 5.1 reads source as Shift-JIS and rejects the UTF-8 comments in a few ps2/include
# headers, and has no option for UTF-8. This keeps CP932 copies of just those headers in
# out/pi932 (same layout), which the SHC scripts put ahead of pi on the include path.
# iconv -c: the two characters CP932 lacks are in comments.
set -e
find ps2/include -name '*.h' -exec file {} + | grep UTF-8 | cut -d: -f1 |
    while read -r f; do
        o=out/pi932/${f#ps2/include/}
        [ "$o" -nt "$f" ] && continue
        mkdir -p "$(dirname "$o")"
        iconv -c -f UTF-8 -t CP932 "$f" > "$o" || true
    done
