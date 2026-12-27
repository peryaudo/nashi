# Optional codecs

The codecs `tools/build` takes from the system when `pkg-config` finds them (PROMPT.md §2.2 and
§2.3a, ADR-0389). Looked at on 2026-12-26 on Ubuntu 24.04 (x86_64).

## HEIC: libheif

Found by `pkg-config --exists libheif` (`Sources/ObjCRuntime/build-frameworks`). Where it is found,
`ImageIO` is compiled with `NASHI_HAVE_LIBHEIF` and links it dynamically; where it is not, the build
is the same without it. [ImageIO reads HEIC through libheif](../ImageIO/HEIC.md). A build without
libheif traps when it recognizes an HEIC file and names the missing library.

| Library | Version | License (`/usr/share/doc/<package>/copyright`) |
|---|---|---|
| libheif (`libheif-dev`) | 1.17.6 | LGPL-3.0-or-later (the library; its examples are MIT) |
| libde265 (`libheif-plugin-libde265`, the HEVC decoder) | 1.0.15 | LGPL-3.0-or-later |

libheif loads its codecs at run time as plugins. The package `libheif1` depends on a decoder of
AVIF only, so reading HEIC also needs `libheif-plugin-libde265`, which `pkg-config` does not tell.
`libheif-plugin-x265` is an HEVC encoder under the GPL: Nashi asks libheif for no encoder and does not
ask for that package. libheif loads the plugins a deployer has installed, so a reader has to look at
what that loading brings into the process.

## AAC with FFmpeg

Nashi can link a system installation of FFmpeg's `libavcodec`, `libavformat`, `libavutil` and
`libswresample` as shared libraries (ADR-0406). Each library must report `LGPL version 2.1 or later`
or `LGPL version 3 or later` from its own license function. The Ubuntu 24.04 build of FFmpeg 6.1.1
reports GPL because it was configured with `--enable-gpl`. The Nashi build reports the rejection
and builds without AAC support. The audio backend checks all four answers again when queried at
runtime. With the libraries absent or rejected, `AVAudioPlayer` names the missing LGPL decoder
when it encounters AAC or MPEG-4 audio. Playback and format behavior are covered by
[`AVFAudio/AACDecoding`](../../../BACKLOG.md).

For a separate host installation, start from an [official FFmpeg release](https://ffmpeg.org/download.html)
and configure it as shared-only, with the AAC decoder and ADTS and MOV demuxers enabled. For
example, from an FFmpeg 6.1 release directory:

```sh
aac_prefix="$HOME/.local/ffmpeg-lgpl"
./configure --prefix="$aac_prefix" --enable-shared --disable-static \
    --disable-gpl --disable-nonfree --disable-autodetect --disable-programs --disable-doc
make -j
make install
```

Set `NASHI_AAC_LIBRARY_PREFIX="$HOME/.local/ffmpeg-lgpl"` in `~/.nashi.env`. The build rereads
that file and adds the prefix's `lib/pkgconfig` to the search path of the FFmpeg pkg-config query.
With the setting absent it uses the normal pkg-config search. The installed shared libraries stay
outside Nashi. The audio backend records their directories in its ELF run path so the programs
that use it can load them. Nashi's license checks do not grant patent rights. AAC patent licensing
is the deployer's responsibility (PROMPT.md §2.3a, [FFmpeg licensing](https://ffmpeg.org/legal.html)).

## Adding an optional library

After recording the dependency and its license under PROMPT.md §2.2, register the
pkg-config package name in `harness/optional_libraries.py` and wire its flags into
`Sources/ObjCRuntime/build-frameworks`. Use the same detection result to configure
the unit and write the build record. The record must be an output of the unit
that uses the library so that reusing the unit also restores its availability.

Add a line to `conformance/OPTIONAL_LIBRARIES.txt` only if every public and holdout
probe of the area needs the library. Each line contains a case-sensitive
`Module/Area` and the pkg-config package name, separated by whitespace. An area
may appear once and may be listed before it has probes. Keep existing areas on
the list. Run `tools/conform --optional-libraries` to lint it.

Build record version 1 is `optional-libraries.json`. It is a UTF-8 JSON object with
`"version": 1` and a `"libraries"` object containing exactly one boolean per
registered package. A true value means the unit was compiled with that library.
The record lives beside the framework build's `flags.json`. The probe runner
copies it to the results directory for judging those results later.
