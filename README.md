# Street Fighter III: 3rd Strike (Dreamcast) — matching build

Rebuilds the Dreamcast USA `1ST_READ.BIN`. The game code is the PS2
decompilation ([3s-decomp](https://github.com/crowded-street/3s-decomp); here the `ps2`
submodule, [sozud/sfiii-decomp](https://github.com/sozud/sfiii-decomp) branch `dc-corpus`)
compiled for Dreamcast with Hitachi SHC 5.1r04, the compiler the game was built with. Source
changes for Dreamcast are in `#if defined(TARGET_DC)` blocks, so the PS2 build is unchanged.

[decomp-toolkit](https://github.com/sozud/dtk-multi) (branch `sh4`) splits the binary into
units. A unit listed in `dtk/config/c_units.txt` links the object SHC builds from its C source
instead of its split; everything else links as split.

## Requirements

- `files/1ST_READ.BIN` from the USA disc, SHA-1 `f2ee7ce2b687ad5c0816a5eac630bb299bdc5572`
  (not included).
- SHC 5.1r04 (`shc-v5.1r04`, as in decomp.me's Dreamcast compilers), linked or copied as
  `cc/`, so that `cc/shc-v5.1r04/bin/shc.exe` exists (not included).
- [wibo](https://github.com/decompals/wibo), to run SHC's Windows executables.
- sh-elf binutils (`sh-elf-ld`, `sh-elf-objcopy`, `sh-elf-nm`).
- dtk-multi built from the `sh4` branch.
- `iconv`.

## Build

```sh
git submodule update --init
cd dtk
DTK=/path/to/dtk SH_BIN=/path/to/sh-elf/bin WIBO=/path/to/wibo ./build.sh
```

`DTK`, `WIBO` and the `sh-elf-*` tools default to the ones on `PATH`. The build prints
`OK: build/1ST_READ.BIN matches` when the result is identical to the original.

## Layout

- `dtk/config/`: dtk project (`config.yml`, `splits.txt`, `symbols.txt`) and the C units.
- `dtk/build.sh`, `dtk/gen_ld.sh`: split, compile, link script, link, compare.
- `tools/shc_elf.sh`: compiles one source with the game's SHC flags and converts the object
  to ELF (elfcnv) for sh-elf-ld.
- `tools/ps2fix.awk`, `tools/pi932.sh`: SHC reads Shift-JIS, C89 source. The first adjusts a
  PS2 source without changing any function's code; the second keeps Shift-JIS copies of the
  few UTF-8 headers.
