# Make a PS2 decomp source acceptable to SHC without changing any function's code:
#  - unnamed parameters "TYPE /* unused */" get a name (unused1, unused2, ...);
#  - function-pointer table definitions "RET (*const NAME[N])(ARGS) = {" ... "};" become
#    declarations, since SHC rejects entries whose signatures differ slightly and the table
#    contents don't affect any function's code;
#  - C99 designators in initializers (".field = ") are dropped: the decomp's designated tables
#    list every field in declaration order, so the positional form is the same data.
{
    gsub(/\{ *\.[a-z_][a-z0-9_]* = /, "{ ")
    gsub(/, *\.[a-z_][a-z0-9_]* = /, ", ")
    if ($0 ~ /^ +\.[a-z_][a-z0-9_]* = /) sub(/\.[a-z_][a-z0-9_]* = /, "")
}
{
    while (index($0, "/* unused */") > 0) {
        n++
        sub(/\/\* unused \*\//, "unused" n)
    }
}
skip {
    if ($0 ~ /^};/) skip = 0
    next
}
/^[A-Za-z].*\(\*(const )?[A-Za-z_0-9]+\[[^]]*\]\)\(.*\) = \{[ ]*$/ {
    name = $0
    sub(/^.*\(\*(const )?/, "", name)
    sub(/\[.*$/, "", name)
    sub(/ = \{[ ]*$/, ";")
    if (!(name in declared)) print   # already declared earlier: a second, differing one clashes
    skip = 1
    next
}
/^[A-Za-z].*\(\*(const )?[A-Za-z_0-9]+\[[^]]*\]\)\(.*\);[ ]*$/ {
    name = $0
    sub(/^.*\(\*(const )?/, "", name)
    sub(/\[.*$/, "", name)
    declared[name] = 1
}
{ print }
