# HarfBuzz 8.3.0

Unmodified library source from https://github.com/harfbuzz/harfbuzz/releases/download/8.3.0/harfbuzz-8.3.0.tar.xz (SHA-256 `109501eaeb8bde3eadb25fab4164e993fbace29c3d775bcaa1c1e58e2f15f847`).

The source selection is `src/harfbuzz.cc`, its directly included `.cc` files, and the `.h` and `.hh` files below `src/` excluding test headers. The build does not use the release's tools, tests, build system, or optional third-party backends. `tools/build-harfbuzz` compiles the upstream amalgamation with FreeType and POSIX threads enabled and the built-in Unicode implementation. It produces a private static library and pkg-config file. GLib, Graphite2, ICU and other optional libraries are disabled.

The upstream `COPYING` file states the principal MIT license. `LICENSE` also preserves the MIT notice from the hashing implementation in `src/hb-algs.hh`. The ISC notice in the Unicode lookup source and the Unicode data permission in `UNICODE-LICENSE.txt` also apply.

The version 1 build output printed by `tools/build-harfbuzz` is a JSON object with exactly two arrays of strings, `swiftc_flags` and `link_flags`. The target build in `tools/build` and the shaping test in `Tests/RasterTests/TextShapingTests.swift` consume these flags privately. The archive's symbols are excluded from the CoreText shared library's exported symbol table.
