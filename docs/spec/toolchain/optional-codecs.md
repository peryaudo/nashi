# Optional codecs

The codecs `tools/build` takes from the system when `pkg-config` finds them (PROMPT.md §2.2 and
§2.3a, ADR-0389). Looked at on 2026-12-26 on Ubuntu 24.04 (x86_64).

## HEIC: libheif

Found by `pkg-config --exists libheif` (`Sources/ObjCRuntime/build-frameworks`). Where it is found,
`ImageIO` is compiled with `NASHI_HAVE_LIBHEIF` and links it dynamically; where it is not, the build
is the same without it. A file that begins as an HEIC file traps in both cases, since no reader is
written yet (BACKLOG item `ImageIO/HEIC`); without the library the trap names it.

| Library | Version | License (`/usr/share/doc/<package>/copyright`) |
|---|---|---|
| libheif (`libheif-dev`) | 1.17.6 | LGPL-3.0-or-later (the library; its examples are MIT) |
| libde265 (`libheif-plugin-libde265`, the HEVC decoder) | 1.0.15 | LGPL-3.0-or-later |

libheif loads its codecs at run time as plugins. The package `libheif1` depends on a decoder of
AVIF only, so reading HEIC also needs `libheif-plugin-libde265`, which `pkg-config` does not tell.
`libheif-plugin-x265` is an HEVC encoder under the GPL: Nashi asks libheif for no encoder and does not
ask for that package. libheif loads the plugins a deployer has installed, so a reader has to look at
what that loading brings into the process.

## AAC: no library passes

`libavcodec` is not linked. The installed one (6.1.1, `7:6.1.1-3ubuntu5`) is a GPL build: its
`avcodec_license()` answers "GPL version 2 or later" and its `avcodec_configuration()` holds
`--enable-gpl`. The package's copyright file says the same and that the `-extra` flavor is GPL-3+.

No other library passes PROMPT.md §2.2 items 3 to 5:

| Library of the system | License | Why not |
|---|---|---|
| libfdk-aac (`libfdk-aac2` 2.0.2, the stripped form) | Fraunhofer's "Software License for The Fraunhofer FDK AAC Codec Library for Android" | Not on the list of item 3 nor a case of item 4; it grants no patent license and sets terms of its own for binaries |
| FAAD2 (`libfaad2` 2.11.1) | GPL-2.0-or-later | Item 5 |
| GStreamer's AAC elements | by the library behind them: libavcodec (this GPL build), libfdk-aac or FAAD2 | As above |
| vo-aacenc, libfaac | | Encoders, which decode nothing |
| opencore-amr (`libopencore-amrnb0`, `-amrwb0`) | | AMR, not AAC |
| Symphonia (`librust-symphonia-codec-aac-dev`) | | Rust source, no system library that `pkg-config` finds |

Ubuntu 24.04 packages no libxaac and no AAC decoder of opencore. So the build looks for no AAC
library, and `AVAudioPlayer` traps on AAC as before (`AVAudioPlayer: AAC audio` for an ADTS stream,
`AVAudioPlayer: MPEG-4 audio` for an MPEG-4 file). A system whose `libavcodec` is an LGPL build,
or a packaged decoder under a license of item 3, would need this document and the build changed.
