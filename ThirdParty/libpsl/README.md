# libpsl and the Public Suffix List

The C sources and public header are from [libpsl 0.21.5](https://github.com/rockdaboot/libpsl/releases/tag/0.21.5).
The release archive has SHA-256 `1dcc9ceae8b128f3c0b3f654decd0e1e891afc6ff81098f227ef260449dae208`.
The MIT license is in `LICENSE`. The Chromium lookup and generator ship under BSD-3-Clause
with their license in `src/LICENSE.chromium`. Their source changes are limited to SPDX tags and trailing whitespace.

Changed files: `src/lookup_string_in_fixed_set.c`, `src/psl-make-dafsa`.

The original [Public Suffix List](https://publicsuffix.org/list/public_suffix_list.dat) is
`public_suffix_list.dat`, version `2026-12-13_18-26-49_UTC`, commit
`52389f110536e0a394bb64e93ed532183506f2da`, SHA-256
`be3c5efd9195a1085de3e1520363d0bce8908752a69790d561fd90a7833f78c6`.
It retains its upstream notice. The list and its generated representation are MPL-2.0.
The license text is in `LICENSE.MPL-2.0`.

Regenerate the checked-in header from this directory when updating the data. Set the input
mtime to its version timestamp so the generator embeds the same metadata on every checkout.
Update the data checksums in `tools/license-check` along with the snapshot.

```sh
touch -d '2026-12-13 18:26:49 UTC' public_suffix_list.dat
python3 src/psl-make-dafsa --output-format=cxx+ public_suffix_list.dat src/suffixes_dafsa.h
sed -i '1i/* SPDX-License-Identifier: MPL-2.0 */' src/suffixes_dafsa.h
```

ADR-0180 (2) records the dependency choice. Both builds compile the same C sources and generated
header. The build configuration selects the built-in data and leaves the optional IDNA libraries
and distribution list path unset. Call `psl_registrable_domain` with `psl_builtin()` and a
normalized hostname. The returned pointer refers to the input string.
