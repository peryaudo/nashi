# Third-party notices

Every dependency is recorded here (PROMPT.md §2.2 item 7). `tools/license-check` cross-checks this
table against `ThirdParty/`, `Package.swift`, and the allowlist, and a number of files stated here
for a directory of `ThirdParty/` against the README of the directory and the file list below.

Columns: name | version | license (SPDX) | kind | origin | purpose.
Kinds: `toolchain` (build tool, not bundled), `system` (found with pkg-config), `vendored`
(`ThirdParty/<name>/`), `vendored-apple-oss` (Apple's official OSS in `ThirdParty/<name>/`, with a
`VERSION` file naming the repository, tag, and commit), `package` (SwiftPM dependency), `test-only`
(not part of the product), `adapted` (source of Apple's official OSS, or data of the Unicode
Character Database, that files under `ThirdParty/` were written from; the files that hold it are
listed in "Code and data adapted into files under ThirdParty/").

APSL-2.0 code is accepted in `ThirdParty/objc4/` only (PROMPT.md §2.2 item 4): no file outside that
directory carries it, no file inside it carries Nashi's Apache-2.0 SPDX line, and changes to it stay
inside it, where they show as a diff against the release placed there unmodified.

| Name | Version | License | Kind | Origin | Purpose |
|---|---|---|---|---|---|
| swift-toolchain | 6.4.3 | Apache-2.0 | toolchain | https://www.swift.org/install/linux/ | Official Swift compiler, standard library, SwiftPM |
| swift-syntax | as shipped in swift-toolchain 6.4.3 | Apache-2.0 WITH Swift-exception | toolchain | The toolchain's `usr/lib/swift/host` (upstream https://github.com/swiftlang/swift-syntax) | Swift parser for `tools/api-usage` and `tools/swift-decls`, and syntax libraries for the FoundationMacros host plugin; linked from the toolchain (ADR-0019, ADR-0265) |
| objc4 | objc4-951.7 | APSL-2.0 | vendored-apple-oss | https://github.com/apple-oss-distributions/objc4 | Objective-C runtime, ported to ELF and glibc as a shared library of its own, `libobjc.so.A` (PROMPT.md §6.1); the release was placed unmodified at commit ebfe77e64331034c867285a95d3ac205203291d5 and the port's changes (files of `runtime/` and the added `elf/`) are recorded in `ThirdParty/objc4/elf/README.md`; the library links dynamically to the system's glibc, libstdc++ and libgcc_s, the same libraries the Swift toolchain's runtime needs (PROMPT.md §2.2 item 8); six of its files come from the LLVM Project under licenses of their own, listed below |
| BlocksRuntime | as shipped in swift-toolchain 6.4.3 (swift-corelibs-libdispatch swift-6.4.3-RELEASE, `src/BlocksRuntime`) | Apache-2.0 WITH Swift-exception | toolchain | The toolchain's `usr/lib/swift/linux/libBlocksRuntime.so` (upstream https://github.com/swiftlang/swift-corelibs-libdispatch) | The Blocks runtime of a process, the one the toolchain's libdispatch already depends on; chosen over Apple's libclosure so that a process has one (PROMPT.md §2.2 items 6 and 8, recorded for ADR-0002 in `ThirdParty/objc4/elf/README.md`); linked dynamically from the toolchain, not vendored; `libobjc.so.A` finds it by name at run time and makes its blocks objects |
| swift-corelibs-libdispatch | swift-6.4.3-RELEASE (commit 2017c8a7ed86a201604cec55cd648b725afadab5, `toolchain/PINS.json`) | Apache-2.0 WITH Swift-exception | toolchain | https://github.com/swiftlang/swift-corelibs-libdispatch | The libdispatch of a Nashi process, a required library at run time: the target's `libswift_Concurrency.so` runs its jobs on it and loads it from its own directory. `toolchain/build` builds it for the host from the pinned checkout in `$NASHI_TOOLCHAIN_DIR`, unmodified, and copies `libdispatch.so` beside the target's libraries; no second one is built for the target (PROMPT.md §2.2 item 8, ADR-0031). Its headers (`dispatch/`, `os/`, with the generic `module.modulemap`) are placed in the compiler's `lib/swift`, and its Swift overlay, the module `Dispatch` with `libswiftDispatch.so` beside the target's libraries, is compiled for the target from a copy of the same commit with the patches of `toolchain/patches/swift-corelibs-libdispatch/` applied (modified: Objective-C object declarations of its shims follow `OS_OBJECT_USE_OBJC`, and the source types the libdispatch of Linux lacks are left out on the target) and linked against that `libdispatch.so` (`toolchain/README.md`, "The overlay of libdispatch"); the license is the one the checkout's `LICENSE` file states, Apache 2.0 with the Runtime Library Exception; neither its source nor the library is in the repository |
| swift-foundation | swift-6.4.3-RELEASE | Apache-2.0 WITH Swift-exception | vendored-apple-oss | https://github.com/swiftlang/swift-foundation | The value types of the module `Foundation` (`Data`, `Date`, `URL`, `Locale`, `TimeZone`, `Calendar`, `JSONEncoder` and the rest; PROMPT.md §6.1, §2.2 item 8, ADR-0041): the sources of `FoundationEssentials`, `FoundationInternationalization` and `_FoundationCShims` at commit 5fa10afe2b806f979c8a888e8bdeef0b321bf33c, the commit of `toolchain/PINS.json`, built for the Nashi target by `Sources/ObjCRuntime/build-frameworks` as shared libraries of their own; what was taken, the files changed and the files Nashi added there, under its own Apache-2.0 or adapted from swift-foundation (the rows below), are recorded in `ThirdParty/swift-foundation/README.md`; `NOTICE.txt` there names the code upstream derived from others, and two files carry a license of their own, listed below; includes the host-only FoundationMacros library built from `ThirdParty/swift-foundation/Sources/FoundationMacros` with the official toolchain and loaded by its swift-plugin-server (ADR-0265) |
| swift-collections | 1.1.6 | Apache-2.0 WITH Swift-exception | vendored-apple-oss | https://github.com/apple/swift-collections | The collections `FoundationEssentials` is built on (the rope of `AttributedString`, ordered collections, the deque), as the one module `_FoundationCollections`, upstream's build for the toolchain; the sources of four modules at commit c11818f3cae0780656baa430b49e7f163f08dffd, the commit of `toolchain/PINS.json`, unchanged (`ThirdParty/swift-collections/README.md`); built by `Sources/ObjCRuntime/build-frameworks` as a shared library of its own |
| swift-foundation-icu | as shipped in swift-toolchain 6.4.3 (swift-foundation-icu swift-6.4.3-RELEASE) | Unicode-3.0 | toolchain | The toolchain's `usr/lib/swift/linux/lib_FoundationICU.so` and `usr/lib/swift/_foundation_unicode` (upstream https://github.com/swiftlang/swift-foundation-icu) | ICU with its data, which `FoundationInternationalization` needs for locales, calendars, time zones and formatting, and which Foundation uses to decode legacy property-list encodings (ADR-0134); `Sources/ObjCRuntime/build-frameworks` copies the library and its headers from the official toolchain of the pinned release beside the libraries it builds, where a Nashi process loads it (PROMPT.md §2.2 item 8, ADR-0041); neither source nor library is in the repository |
| swift-corelibs-foundation (CFString) | swift-6.4.3-RELEASE (commit 8ddfb630bbb581f71fba5960a821dbbd9215a70e, the pin of `toolchain/PINS.json`) | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-corelibs-foundation | Comparing, searching, character clusters, case mapping, the hash of `NSString` and localized numeric formatting, from `CFString.c`, `CFUniChar.c` and `CFUnicodeDecomposition.c` (ADR-0099) |
| swift-corelibs-foundation (CFNumber) | branch `main` as fetched on 2026-12-02 (the source `[CFN]` of `docs/spec/Foundation/NSNumber.md`) | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-corelibs-foundation | The stored type, the conversion to an integer of 128 bits and the hash of `NSNumber`, from `CFNumber.c` and `ForFoundationOnly.h` (ADR-0099) |
| swift-corelibs-foundation (CFBasicHash) | swift-6.4.3-RELEASE (commit 8ddfb630bbb581f71fba5960a821dbbd9215a70e, the pin of `toolchain/PINS.json`) | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-corelibs-foundation | The numbers of buckets and the capacities of a hash table by the index of its size, and how the table of `NSDictionary` and the set classes grows, shrinks and is made again by them, from `CFBasicHash.c` (ADR-0099) |
| swift-corelibs-foundation (CFLocaleIdentifier) | swift-6.4.3-RELEASE (commit 8ddfb630bbb581f71fba5960a821dbbd9215a70e, the pin of `toolchain/PINS.json`) | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-corelibs-foundation | Legacy locale and language identifier canonicalization and lookup tables, from `Sources/CoreFoundation/CFLocaleIdentifier.c` (ADR-0099) |
| swift-corelibs-foundation (CFDateFormatter) | swift-6.4.3-RELEASE (commit 8ddfb630bbb581f71fba5960a821dbbd9215a70e, the pin of `toolchain/PINS.json`) | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-corelibs-foundation | The ICU date pattern of the options of `ISO8601DateFormatter`, and how its ICU date format is set up, formats and parses (the locale, the calendar's week rules, the strict parse, the start year 12000 and the two-digit years), from `CFDateFormatter.c`; how the ICU date format of a `DateFormatter` is set up from its settings, formats, parses (the cleared calendar of a parse, its two-digit start, the default two-digit start and the reading of an ambiguous year), reads its symbols and turns a template into a pattern, from `CFDateFormatter.c`; what the formatter keeps, when it forgets an assigned format and the rule that only whitespace may be left unread, from `Sources/Foundation/DateFormatter.swift`; the cases of `Formatter.Context`, from `Sources/Foundation/Formatter.swift` (ADR-0092, ADR-0099) |
| swift (Foundation overlay) | swift-5.4-RELEASE | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift | The bridging of the Swift numeric types to `NSNumber`, whether a type holds a number exactly and the initializers of `Int`, `Double` and `Bool` from a number, from the Foundation overlay `stdlib/public/Darwin/Foundation/NSNumber.swift`; the equality, hash, description and bridging of `Notification`, from `stdlib/public/Darwin/Foundation/Notification.swift`; the String that `String(utf16CodeUnits:count:)` makes, from `stdlib/public/Darwin/Foundation/NSStringAPI.swift`; the conversion between `Data` and `NSData` and `Data.init(referencing:)`, from `stdlib/public/Darwin/Foundation/Data.swift` (ADR-0087); the bridging of `String`, `Substring`, `Array`, `Dictionary`, `Set` and `AnyHashable`, and the literals, variadic initializers, `Any` subscripts, iterators, mirrors and `AnyHashable` forms of `NSArray`, `NSDictionary`, `NSSet`, `NSEnumerator` and `NSString`, from `String.swift`, `NSArray.swift`, `NSDictionary.swift`, `NSSet.swift`, `Foundation.swift`, `NSFastEnumeration.swift` and `NSString.swift` of that directory; the positions, the union and the coding of `IndexSet`, its bridging and the iterator of `NSIndexSet`, from `IndexSet.swift` and `NSIndexSet.swift` there; the conformances of `NSRange`, its union and its intersection, from `NSRange.swift` there; the structure, conversion, operators, comparison, hash, descriptions, coding and bridging of `Measurement`, from `stdlib/public/Darwin/Foundation/Measurement.swift`; what a playground shows for an `NSDate`, from `stdlib/public/Darwin/Foundation/NSDate.swift`; the bridging between `Error` and `NSError` and the default members of `CustomNSError` and `RecoverableError`, and the matching of an error against the code of a bridged error, from `stdlib/public/Darwin/Foundation/NSError.swift`; all in `ThirdParty/swift-overlay/` (ADR-0099) |
| llvm-project (LLDB) | swift-6.4.3-RELEASE (commit fb5f84d903a3b4e7aea15cd5666598a46f56c833, the pin of `toolchain/PINS.json`) | Apache-2.0 WITH LLVM-exception | adapted | https://github.com/swiftlang/llvm-project | Which numbers, strings and dates iOS holds in a tagged pointer (the string lengths, the alphabet of 64 characters, the integer widths, the bits of a date), from LLDB's data formatters `lldb/source/Plugins/Language/ObjC/NSString.cpp` and `lldb/source/Plugins/Language/ObjC/Cocoa.cpp` (ADR-0099) |
| swift-foundation (Data+Bridging) | swift-6.4.3-RELEASE, the vendored release of the row swift-foundation | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-foundation | The object a `Data` converts to and the conversions back, from `Sources/FoundationEssentials/Data/Data+Bridging.swift` (ADR-0099) |
| swift-foundation (String+Path) | swift-6.4.3-RELEASE, the vendored release of the row swift-foundation | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-foundation | The components of a path, the last one and the path without it, its extension, the characters that may not hold and the path without it, and how a component or an extension is appended to a path, from `Sources/FoundationEssentials/String/String+Path.swift` (ADR-0099) |
| swift-foundation (String+Internals) | swift-6.4.3-RELEASE, the vendored release of the row swift-foundation | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-foundation | How a run of combining marks is put in the order of their canonical combining classes in a canonical decomposition, from `Sources/FoundationEssentials/String/String+Internals.swift`, and how a character bitmap is read, from `Sources/FoundationEssentials/String/BuiltInUnicodeScalarSet.swift` (ADR-0099) |
| swift-foundation (Date) | swift-6.4.3-RELEASE, the vendored release of the row swift-foundation | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-foundation | The four requirements of `_ObjectiveCBridgeable` of `Date` and what an `NSDate` is inside `AnyHashable`, from `Sources/FoundationEssentials/Date.swift` (ADR-0099) |
| swift-foundation (URLComponents) | swift-6.4.3-RELEASE, the vendored release of the row swift-foundation | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-foundation | The bridges of `URLComponents` and `URLQueryItem` and their concrete classes, from `Sources/FoundationEssentials/URL/URLComponents.swift` and `Sources/FoundationEssentials/URL/URLComponents_ObjC.swift` (ADR-0099) |
| swift-foundation (URL) | swift-6.4.3-RELEASE, the vendored release of the row swift-foundation | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-foundation | The bridge between `URL` and `NSURL` and the `AnyHashable` representation of `NSURL`, from `Sources/FoundationEssentials/URL/URL.swift` (ADR-0099) |
| swift-corelibs-foundation (CGFloat) | swift-6.4.3-RELEASE (commit 8ddfb630bbb581f71fba5960a821dbbd9215a70e, the pin of `toolchain/PINS.json`) | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-corelibs-foundation | The structure `CGFloat` over its native value, its conformances and how it is encoded, from `Sources/Foundation/CGFloat.swift` (ADR-0099) |
| swift-corelibs-foundation (CFError) | swift-6.4.3-RELEASE (commit 8ddfb630bbb581f71fba5960a821dbbd9215a70e, the pin of `toolchain/PINS.json`) | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-corelibs-foundation | How the localized description and the description of `NSError` are put together, the order in which its keys are looked up, its equality and its hash, from `Sources/CoreFoundation/CFError.c` (ADR-0099) |
| swift-corelibs-foundation (CFPropertyList) | swift-6.4.3-RELEASE (commit 8ddfb630bbb581f71fba5960a821dbbd9215a70e, the pin of `toolchain/PINS.json`) | Apache-2.0 WITH Swift-exception | adapted | https://github.com/swiftlang/swift-corelibs-foundation | What a property list is, writing the XML and binary forms and reading those and the old style, behind `PropertyListSerialization` and the file members of `NSArray` and `NSDictionary`, from `CFPropertyList.c`, `CFBinaryPList.c` and `CFOldStylePList.c` with what they use of `CFDate.c`, `CFNumber.c`, `CFStringScanner.c`, `CFBuiltinConverters.c`, `CFStringEncodingDatabase.c`, `CFStringUtilities.c` and `CFICUConverters.c` (ADR-0099) |
| Unicode Character Database | the mappings taken equal those of version 15.0.0 | Unicode-3.0 | adapted | https://www.unicode.org/Public/UCD/latest/ucd/UnicodeData.txt | The `<wide>` and `<narrow>` decomposition mappings of U+FF00 to U+FFEF, for the option `widthInsensitive` (ADR-0099) |
| ICU (Apple calendars) | ICU-76142.2 | Unicode-3.0 | adapted | https://github.com/apple-oss-distributions/ICU | The Vietnamese and nine Hindu calendars of iOS (`vietnamese`, `bangla`, `gujarati`, `kannada`, `malayalam`, `marathi`, `odia`, `tamil`, `telugu`, `vikram`): their astronomy and tables, their rules, and the generic machinery of ICU's `Calendar` that drives them, from `vietnamesecal.cpp`, `chnsecal.cpp`, `gregoimp.cpp`, `hinducal.cpp`, `astro.cpp` and `calendar.cpp`; the toolchain's ICU computes these identifiers otherwise (ADR-0083) |
| icu | ICU-76142.2 | Unicode-3.0 | vendored-apple-oss | https://github.com/apple-oss-distributions/ICU | Unmodified unit, rule-based number formatting and general locale bundles from `icu/icu4c/source/data/unit/`, `icu/icu4c/source/data/rbnf/` and `icu/icu4c/source/data/locales/`, under `ThirdParty/icu/LocaleData/` and embedded in Foundation (ADR-0197) |
| icu-devtools | system (tested with ICU 74.2) | Unicode-3.0 | toolchain | https://github.com/unicode-org/icu | Host `genrb` and `pkgdata` compile and package the pinned Apple ICU locale resources at build time (ADR-0199) |
| libpsl | 0.21.5 | MIT | vendored | https://github.com/rockdaboot/libpsl/releases/tag/0.21.5 | The C public-suffix lookup for Foundation (ADR-0180); its compiled-in Public Suffix List is snapshot `2026-12-13_18-26-49_UTC` from https://publicsuffix.org/list/public_suffix_list.dat (MPL-2.0). Source pins and regeneration instructions are in `ThirdParty/libpsl/README.md` |
| effective-tld-names | firefox-ios commit d1d60f1066993896af9778130ce3fb56ee87cfdd | MPL-2.0 | vendored | https://github.com/mozilla-mobile/firefox-ios | The list of domain suffixes `BrowserKit/Sources/Common/Constants/EffectiveTLDNames.swift`, unmodified, compiled apart as the module NashiPublicSuffixes and linked into UIKit for `UIImage(systemName:)` (ADR-0332, ADR-0365) |
| swift-cmark | swift-6.4.3-RELEASE (commit 924936d0427cb25a61169739a7660230bffa6ea6, `toolchain/PINS.json`) | BSD-2-Clause | vendored-apple-oss | https://github.com/swiftlang/swift-cmark | The inline Markdown of the texts of SwiftUI (ADR-0336): the sources of `src/` and `extensions/`, unchanged, built by `Sources/ObjCRuntime/build-frameworks` into a shared library of its own; the licenses of its parts are in `ThirdParty/swift-cmark/COPYING` |
| libpng | system (tested with 1.6.43) | libpng-2.0 | system | https://www.libpng.org/pub/png/libpng.html | PNG encoding for NashiHost, decoding and encoding for ImageIO, discovered through pkg-config (ADR-0251) |
| zlib | system (tested with 1.3) | Zlib | system | https://zlib.net/ | Compression for libpng and PNG chunk checksums for ImageIO, discovered through pkg-config (ADR-0251) |
| libjpeg | system (tested with libjpeg-turbo 2.1.5) | IJG | system | https://github.com/libjpeg-turbo/libjpeg-turbo; /usr/share/doc/libjpeg-turbo8-dev/copyright | ImageIO JPEG decoding and encoding, IJG-derived code and header `jpeglib.h` (ADR-0256) |
| libjpeg-turbo (SIMD) | system (2.1.5) | Zlib | system | Same as libjpeg | SIMD code in libjpeg (ADR-0256) |
| libjpeg-turbo (BSD portions) | system (2.1.5) | BSD-3-Clause | system | Same as libjpeg | libjpeg-turbo BSD terms (ADR-0256); the NTP-licensed rdppm.c, wrgif.c, rdgif.c and rdcolmap.c are command-line utility sources absent from the library, and the Expat files are documentation and test data |
| libwebp | system (tested with 1.3.2) | BSD-3-Clause | system | https://chromium.googlesource.com/webm/libwebp/; /usr/share/doc/libwebp-dev/copyright | ImageIO WebP decoding, header `webp/decode.h`, with upstream royalty-free patent grant (ADR-0256) |
| libwebpdemux | system (tested with 1.3.2) | BSD-3-Clause | system | Same as libwebp | ImageIO WebP container demultiplexing, header `webp/demux.h` (ADR-0256) |
| libgif | system (tested with giflib 5.2.2) | MIT | system | https://giflib.sourceforge.net/; /usr/share/doc/libgif-dev/copyright | ImageIO GIF decoding, header `gif_lib.h` (ADR-0256) |
| giflib (openbsd-reallocarray.c) | system (5.2.2) | ISC | system | Same as libgif | Allocation helper in giflib (ADR-0256) |
| GJS | system (tested with 1.80.2) | MIT OR LGPL-2.0-or-later | test-only | https://download.gnome.org/sources/gjs/ | Executes the profiler browser page in its tests (ADR-0127) |
| freetype2 | system (tested with FreeType 2.13.2, pkg-config 26.1.20) | FTL | system | https://freetype.org/; /usr/share/doc/libfreetype-dev/copyright | CoreGraphics outline coverage, ADR-0253 |
| harfbuzz | 8.3.0 | MIT | vendored | https://github.com/harfbuzz/harfbuzz/releases/download/8.3.0/harfbuzz-8.3.0.tar.xz | CoreText OpenType shaping, private static build with FreeType and platform C/math/thread and compiler runtime routines (libstdc++, libgcc_s); existing FreeType transitive dependencies on the development host are zlib, libpng, bzip2 (BSD-variant) and Brotli (MIT); ISC Unicode lookup and Unicode-DFS-2016 emoji data (see ThirdParty/harfbuzz/UNICODE-LICENSE.txt), ADR-0264 |
| clipper2 | Clipper2_2.0.1 (commit 21ebba05db8894f0c7217ad35ea518080f324946) | BSL-1.0 | vendored | https://github.com/AngusJohnson/Clipper2 | Polygon set operations, compiled with `USINGZ` into a private static library that is part of CoreGraphics, behind Nashi's C interface (`Sources/CoreGraphics/Clipper/`); the engine's source and the headers it includes, unmodified, from `CPP/Clipper2Lib`, with C++17 and the runtime libraries libstdc++ and libgcc_s; `ThirdParty/clipper2/LICENSE`, ADR-0289 |
| pixman-1 | system (tested with 0.42.2) | MIT | system | https://www.pixman.org/; /usr/share/doc/libpixman-1-dev/copyright | CoreGraphics compositing, ADR-0253 |
| libcurl | system (tested with 8.5.0, OpenSSL form) | curl | system | https://curl.se/; /usr/share/doc/libcurl4t64/copyright | HTTP and HTTPS for Foundation behind `Sources/Foundation/Curl`, found by pkg-config and linked dynamically (ADR-0313, ADR-0316) |
| openssl | system (tested with 3.0.13) | Apache-2.0 | system | https://www.openssl.org/; /usr/share/doc/libssl3t64/copyright | The TLS library of libcurl's OpenSSL form (ADR-0313) |
| libcrypto | system (tested with 3.0.13; OpenSSL 3 or later) | Apache-2.0 | system | https://www.openssl.org/; /usr/share/doc/libssl3t64/copyright | The message digests of CryptoKit behind `Sources/CryptoKit/Crypto`, found by pkg-config and linked dynamically (ADR-0313); its SHA-1, loaded at run time by the keychain of `Sources/Security` (ADR-0322) |
| libheif | system (tested with 1.17.6) | LGPL-3.0-or-later | system-optional | https://github.com/strukturag/libheif; /usr/share/doc/libheif1/copyright | Optional external dependency for reading HEIC through `ImageIO`, found with pkg-config and linked dynamically where present, nothing of it vendored or shipped; patent licensing of HEVC is the deployer's responsibility (PROMPT.md §2.3a, ADR-0389) |
| libde265 | system (tested with 1.0.15) | LGPL-3.0-or-later | system-optional | https://github.com/strukturag/libde265; /usr/share/doc/libde265-0/copyright | Optional external dependency, the HEVC decoder libheif loads as its plugin at run time; Nashi does not link it; patent licensing is the deployer's responsibility (ADR-0389) |
| libavcodec | system | LGPL-2.1-or-later | system-optional | https://ffmpeg.org/legal.html | Optional FFmpeg shared library for AAC (ADR-0406), no library shipped. LGPL-3.0-or-later builds are also accepted. AAC patent licensing is the deployer's responsibility (PROMPT.md §2.3a). |
| libavformat | system | LGPL-2.1-or-later | system-optional | https://ffmpeg.org/legal.html | Optional FFmpeg shared library for AAC (ADR-0406), no library shipped. LGPL-3.0-or-later builds are also accepted. AAC patent licensing is the deployer's responsibility (PROMPT.md §2.3a). |
| libavutil | system | LGPL-2.1-or-later | system-optional | https://ffmpeg.org/legal.html | Optional FFmpeg shared library for AAC (ADR-0406), no library shipped. LGPL-3.0-or-later builds are also accepted. AAC patent licensing is the deployer's responsibility (PROMPT.md §2.3a). |
| libswresample | system | LGPL-2.1-or-later | system-optional | https://ffmpeg.org/legal.html | Optional FFmpeg shared library for AAC (ADR-0406), no library shipped. LGPL-3.0-or-later builds are also accepted. AAC patent licensing is the deployer's responsibility (PROMPT.md §2.3a). |
| sqlite3 | system (tested with 3.45.1) | blessing | system | https://sqlite.org/copyright.html; /usr/share/doc/libsqlite3-0/copyright | SQLite, in the public domain: the module `SQLite3` of the Linux target and the store layer `Sources/NashiStore`, found by pkg-config and linked dynamically (ADR-0350) |
| miniaudio | 0.11.26 (commit 877ea4a7c2601c7b0f2a44e83dfac42e6470fea6) | Unlicense | vendored | https://github.com/mackron/miniaudio | Audio decoding and, when a device is asked for, output behind `Sources/ObjCRuntime/AudioBackend`, for AVFAudio; of the two licenses offered (the other is MIT-0) the Unlicense is chosen (ADR-0313) |
| sonic | none (commit b93885dcb70aae50c6f76b0fe4e0868f029a077e) | Apache-2.0 | vendored | https://github.com/waywardgeek/sonic | Changing the pace of audio with its pitch kept, for a changed `AVAudioPlayer.rate` on a sound device; `sonic.c` and `sonic.h`, unmodified, compiled into the library of `Sources/ObjCRuntime/AudioBackend`, `ThirdParty/sonic/LICENSE` (ADR-0323) |
| ffmpeg | system (not installed on the build machine of this entry) | LGPL-2.1-or-later, or GPL-2.0-or-later as the distribution builds it | test-only | https://ffmpeg.org/ | `ffmpeg` and `ffprobe`, run by `tools/app-scenario` to lay an app's AAC sounds in as WAV (ADR-0396); not linked, not part of the product |
| Blend2D | 0.11.4 | Zlib | test-only | https://blend2d.com/download/blend2d-0.11.4.zip | Raster trial JIT and no-JIT builds, ADR-0252 |
| AsmJit | 1.13.0 (bundled in Blend2D 0.11.4) | Zlib | test-only | Blend2D release archive, blend2d/3rdparty/asmjit/LICENSE.md | Blend2D JIT trial, ADR-0252 |
| BIZ-UDGothic | 1.05 | OFL-1.1 | test-only | Ubuntu package fonts-morisawa-bizud-gothic 1.05-2 (upstream https://github.com/googlefonts/morisawa-biz-ud-gothic) | Test fonts (Regular/Bold) in `conformance/fonts/` |
| Liberation Sans | 2.1.5 | OFL-1.1 | test-only | Ubuntu package fonts-liberation 1:2.1.5-3 (https://github.com/liberationfonts) | Regular and Bold test fonts in `conformance/fonts/`, license `LiberationSans-OFL.txt`, ADR-0264 |

| liberation-fonts | 2.1.5 | OFL-1.1 | vendored | Ubuntu package fonts-liberation 1:2.1.5-3 (https://github.com/liberationfonts) | Liberation Sans Regular, Bold, Italic and Bold Italic system faces and Liberation Mono Regular, Bold, Italic and Bold Italic monospaced system faces, `ThirdParty/liberation-fonts/LICENSE.txt`, ADR-0271, ADR-0307 |
| biz-udgothic | 1.05 | OFL-1.1 | vendored | Ubuntu package fonts-morisawa-bizud-gothic 1.05-2 (upstream https://github.com/googlefonts/morisawa-biz-ud-gothic) | BIZ UDGothic Regular and Bold, unmodified, the Japanese faces the system font falls back to, `ThirdParty/biz-udgothic/LICENSE.txt`, ADR-0295 |
| m-plus-rounded-1c | 1.060, google/fonts commit ba5b6e57f9ba58c967fbe54dafb5eaa12fcc77c9 | OFL-1.1 | vendored | https://github.com/google/fonts/tree/ba5b6e57f9ba58c967fbe54dafb5eaa12fcc77c9/ofl/mplusrounded1c | M PLUS Rounded 1c Regular, unmodified, the round gothic that stands for Hiragino Maru Gothic ProN asked for by name, `ThirdParty/m-plus-rounded-1c/LICENSE.txt`, ADR-0329 |
| material-symbols | 10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7 (2026-10-23) | Apache-2.0 | vendored | https://github.com/google/material-design-icons | Rounded-style SVG icons that stand for Apple's system icons, `ThirdParty/material-symbols/LICENSE`, ADR-0302 |

## Linked libraries

Every library a target of `Package.swift` links, by `.linkedLibrary` or by an `-l` flag, with the
row it belongs to; `tools/license-check` reads every line in the form of the lines below.

- linked library `SwiftSyntax`: swift-syntax
- linked library `SwiftParser`: swift-syntax

## Files under a license of their own

A file of a vendored directory whose header names another license than the row of its directory is
listed here, one line per file in the form the lines below have; `tools/license-check` reads every
line that begins like them. A file of `ThirdParty/objc4/` that names a license this list does not
give it fails the check, and so does `Apache-2.0 WITH <exception>` in any file that neither this
list nor the row of its vendored directory gives it.

The six files of objc4 below, LLVM's and part of objc4 as Apple releases it, keep licenses of their
own (ADR-0024). `NCSA` is the
University of Illinois/NCSA Open Source License, which is not on the allowlist of PROMPT.md §2.2
item 3: it is accepted for these files of Apple's official OSS only, where they stay with their
original headers.

- `ThirdParty/objc4/runtime/llvm-AlignOf.h`: NCSA
- `ThirdParty/objc4/runtime/llvm-DenseMap.h`: NCSA
- `ThirdParty/objc4/runtime/llvm-DenseMapInfo.h`: NCSA
- `ThirdParty/objc4/runtime/llvm-DenseSet.h`: NCSA
- `ThirdParty/objc4/runtime/llvm-MathExtras.h`: NCSA
- `ThirdParty/objc4/runtime/llvm-type_traits.h`: Apache-2.0 WITH LLVM-exception

The two files below are part of swift-foundation as Apple releases it and keep the notice of
their headers.

- `ThirdParty/swift-foundation/Sources/_FoundationCShims/uuid.c`: BSD-3-Clause
- `ThirdParty/swift-foundation/Sources/_FoundationCShims/include/uuid.h`: BSD-3-Clause

The Public Suffix List and its compiled representation keep the MPL-2.0. The Chromium code
shipped with libpsl keeps the BSD-3-Clause license.

- `ThirdParty/libpsl/public_suffix_list.dat`: MPL-2.0
- `ThirdParty/libpsl/src/suffixes_dafsa.h`: MPL-2.0
- `ThirdParty/libpsl/src/lookup_string_in_fixed_set.c`: BSD-3-Clause
- `ThirdParty/libpsl/src/psl-make-dafsa`: BSD-3-Clause

- `ThirdParty/harfbuzz/src/hb-ucd.cc`: ISC

## Code and data adapted into files under ThirdParty/

None of this is built or linked: it is source of Apple's official OSS and data of the Unicode
Character Database that files under `ThirdParty/` were written from (PROMPT.md §2.2 items 7 and
8, §2.3a). Each row of kind `adapted` above is one source; the lines below, which
`tools/license-check` reads, name each file that holds an adaptation, the row it is adapted
from, and the files of that source it was written from. `NOTICE` names the source, its license
and those files.

A file under `Sources/` that names a repository of Apple's official OSS (`<owner>/<repo>`) or
the Unicode Character Database names it only as a citation of facts, adapts no code from it, and
must have one line here that lists the sources, each with the files of it that the file names,
and says that it cites them without adapting. A file of such a source that a comment under
`Sources/` names, with or without the source, must be in that line. Code that takes, ports or
adapts what such a file holds, has its body, or does as it does belongs under `ThirdParty/`;
`tools/license-check`, which states those wordings in full, refuses a file under `Sources/` that
says so of itself, whatever line it has, and a line that records an adaptation anywhere else.

An adaptation lies in a directory of `ThirdParty/`, one for each source repository, and never
under `Sources/` (ADR-0099). Its line says that it is adapted from the row. Such a file is not one
of Nashi's own: its comments carry the license of the row, name the source and the whole path of
each upstream file, and say "Changed by Nashi"; its directory has the text of that license and a
`README.md` of what was taken. It may have a line that it cites another file as well. A directory
without a row of a vendored kind holds recorded adaptations only. `tools/license-check` states the rules in full.

- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFStringComparison.swift`: adapted from swift-corelibs-foundation (CFString): `Sources/CoreFoundation/CFString.c`, `Sources/CoreFoundation/CFUnicodeDecomposition.c`, `Sources/CoreFoundation/CFUniChar.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFStringClusters.swift`: adapted from swift-corelibs-foundation (CFString): `Sources/CoreFoundation/CFString.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFStringCase.swift`: adapted from swift-corelibs-foundation (CFString): `Sources/CoreFoundation/CFString.c`, `Sources/CoreFoundation/CFUniChar.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFStringLocalizedFormat.swift`: adapted from swift-corelibs-foundation (CFString): `Sources/CoreFoundation/CFString.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFStringHash.m`: adapted from swift-corelibs-foundation (CFString): `Sources/CoreFoundation/CFString.c`
- `ThirdParty/swift-corelibs-foundation/Tests/Strings/StringHashModel.swift`: adapted from swift-corelibs-foundation (CFString): `Sources/CoreFoundation/CFString.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFStringMembers.swift`: adapted from swift-corelibs-foundation (CFString): `Sources/CoreFoundation/CFStringTransform.c`, `Sources/CoreFoundation/CFUniChar.c`, `Sources/CoreFoundation/CFString.c`, `Sources/CoreFoundation/CFStringUtilities.c`, `Sources/CoreFoundation/CFStringEncodings.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/StringICU.swift`: adapted from swift-corelibs-foundation (CFString): `Sources/CoreFoundation/CFStringTransform.c`, `Sources/CoreFoundation/CFStringUtilities.c`, `Sources/CoreFoundation/CFString.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFNumber.swift`: adapted from swift-corelibs-foundation (CFNumber): `Sources/CoreFoundation/CFNumber.c`, `Sources/CoreFoundation/include/ForFoundationOnly.h`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFBasicHash.m`: adapted from swift-corelibs-foundation (CFBasicHash): `Sources/CoreFoundation/CFBasicHash.c`
- `ThirdParty/swift-corelibs-foundation/Sources/FoundationEssentials/CFLocaleIdentifier.c`: adapted from swift-corelibs-foundation (CFLocaleIdentifier): `Sources/CoreFoundation/CFLocaleIdentifier.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/ISO8601Pattern.swift`: adapted from swift-corelibs-foundation (CFDateFormatter): `Sources/CoreFoundation/CFDateFormatter.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/ICUDateFormat.swift`: adapted from swift-corelibs-foundation (CFDateFormatter): `Sources/CoreFoundation/CFDateFormatter.c`
- `ThirdParty/swift-corelibs-foundation/Sources/FoundationEssentials/ICUDateFormatter.swift`: adapted from swift-corelibs-foundation (CFDateFormatter): `Sources/CoreFoundation/CFDateFormatter.c`
- `ThirdParty/swift-corelibs-foundation/Sources/FoundationEssentials/DateFormatterState.swift`: adapted from swift-corelibs-foundation (CFDateFormatter): `Sources/Foundation/DateFormatter.swift`, `Sources/CoreFoundation/CFDateFormatter.c`
- `ThirdParty/swift-corelibs-foundation/Sources/FoundationEssentials/FormatterContext.swift`: adapted from swift-corelibs-foundation (CFDateFormatter): `Sources/Foundation/Formatter.swift`
- `ThirdParty/swift-corelibs-foundation/Sources/CoreGraphics/CGFloat.swift`: adapted from swift-corelibs-foundation (CGFloat): `Sources/Foundation/CGFloat.swift`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFError.swift`: adapted from swift-corelibs-foundation (CFError): `Sources/CoreFoundation/CFError.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFPropertyList.swift`: adapted from swift-corelibs-foundation (CFPropertyList): `Sources/CoreFoundation/CFPropertyList.c`, `Sources/CoreFoundation/CFNumber.c`, `Sources/CoreFoundation/CFDate.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFPropertyListXML.swift`: adapted from swift-corelibs-foundation (CFPropertyList): `Sources/CoreFoundation/CFPropertyList.c`, `Sources/CoreFoundation/CFStringScanner.c`, `Sources/CoreFoundation/include/ForFoundationOnly.h`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFOldStylePList.swift`: adapted from swift-corelibs-foundation (CFPropertyList): `Sources/CoreFoundation/CFOldStylePList.c`, `Sources/CoreFoundation/CFBuiltinConverters.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFBinaryPList.swift`: adapted from swift-corelibs-foundation (CFPropertyList): `Sources/CoreFoundation/CFBinaryPList.c`, `Sources/CoreFoundation/CFNumber.c`
- `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFStringEncodingNames.swift`: adapted from swift-corelibs-foundation (CFPropertyList): `Sources/CoreFoundation/CFStringEncodingDatabase.c`, `Sources/CoreFoundation/CFStringUtilities.c`, `Sources/CoreFoundation/CFICUConverters.c`
- `ThirdParty/swift-overlay/Sources/Foundation/NumberBridging.swift`: adapted from swift (Foundation overlay): `stdlib/public/Darwin/Foundation/NSNumber.swift`
- `ThirdParty/swift-overlay/Sources/Foundation/Notification.swift`: adapted from swift (Foundation overlay): `stdlib/public/Darwin/Foundation/Notification.swift`
- `ThirdParty/swift-overlay/Sources/Foundation/StringCodeUnits.swift`: adapted from swift (Foundation overlay): `stdlib/public/Darwin/Foundation/NSStringAPI.swift`
- `ThirdParty/swift-overlay/Sources/Foundation/DataBridging.swift`: adapted from swift (Foundation overlay): `stdlib/public/Darwin/Foundation/Data.swift`
- `ThirdParty/swift-overlay/Sources/Foundation/Bridging.swift`: adapted from swift (Foundation overlay): `stdlib/public/Darwin/Foundation/String.swift`, `stdlib/public/Darwin/Foundation/NSArray.swift`, `stdlib/public/Darwin/Foundation/NSDictionary.swift`, `stdlib/public/Darwin/Foundation/NSSet.swift`, `stdlib/public/Darwin/Foundation/Foundation.swift`
- `ThirdParty/swift-overlay/Sources/Foundation/CollectionMembers.swift`: adapted from swift (Foundation overlay): `stdlib/public/Darwin/Foundation/NSArray.swift`, `stdlib/public/Darwin/Foundation/NSDictionary.swift`, `stdlib/public/Darwin/Foundation/NSSet.swift`, `stdlib/public/Darwin/Foundation/NSFastEnumeration.swift`, `stdlib/public/Darwin/Foundation/NSString.swift`, `stdlib/public/Darwin/Foundation/String.swift`
- `ThirdParty/swift-overlay/Sources/Foundation/IndexSetMembers.swift`: adapted from swift (Foundation overlay): `stdlib/public/Darwin/Foundation/IndexSet.swift`, `stdlib/public/Darwin/Foundation/NSIndexSet.swift`
- `ThirdParty/swift-overlay/Sources/Foundation/NSRange.swift`: adapted from swift (Foundation overlay): `stdlib/public/Darwin/Foundation/NSRange.swift`
- `ThirdParty/swift-overlay/Sources/Foundation/Measurement.swift`: adapted from swift (Foundation overlay): `stdlib/public/Darwin/Foundation/Measurement.swift`
- `ThirdParty/swift-overlay/Sources/Foundation/NSDateQuickLook.swift`: adapted from swift (Foundation overlay): `stdlib/public/Darwin/Foundation/NSDate.swift`
- `ThirdParty/swift-overlay/Sources/Foundation/ErrorBridging.swift`: adapted from swift (Foundation overlay): `stdlib/public/Darwin/Foundation/NSError.swift`
- `ThirdParty/swift-overlay/Sources/Foundation/ErrorCodes.swift`: adapted from swift (Foundation overlay): `stdlib/public/Darwin/Foundation/NSError.swift`
- `ThirdParty/swift-foundation/Sources/Foundation/DataReference.swift`: adapted from swift-foundation (Data+Bridging): `Sources/FoundationEssentials/Data/Data+Bridging.swift`
- `ThirdParty/llvm-project/Sources/Foundation/TaggedPointerBounds.swift`: adapted from llvm-project (LLDB): `lldb/source/Plugins/Language/ObjC/NSString.cpp`, `lldb/source/Plugins/Language/ObjC/Cocoa.cpp`
- `ThirdParty/swift-foundation/Sources/Foundation/PathStrings.swift`: adapted from swift-foundation (String+Path): `Sources/FoundationEssentials/String/String+Path.swift`
- `ThirdParty/swift-foundation/Sources/Foundation/StringNormalization.swift`: adapted from swift-foundation (String+Internals): `Sources/FoundationEssentials/String/String+Internals.swift`, `Sources/FoundationEssentials/String/BuiltInUnicodeScalarSet.swift`
- `ThirdParty/swift-foundation/Sources/Foundation/DateBridging.swift`: adapted from swift-foundation (Date): `Sources/FoundationEssentials/Date.swift`
- `ThirdParty/swift-foundation/Sources/Foundation/URLComponentsBridging.swift`: adapted from swift-foundation (URLComponents): `Sources/FoundationEssentials/URL/URLComponents.swift`, `Sources/FoundationEssentials/URL/URLComponents_ObjC.swift`
- `ThirdParty/swift-foundation/Sources/Foundation/URLBridging.swift`: adapted from swift-foundation (URL): `Sources/FoundationEssentials/URL/URL.swift`
- `ThirdParty/ucd/Sources/Foundation/HalfwidthFullwidthForms.swift`: adapted from Unicode Character Database: `UnicodeData.txt`
- `ThirdParty/icu/Sources/FoundationInternationalization/HinduAstronomy.swift`: adapted from ICU (Apple calendars): `icu/icu4c/source/i18n/astro.cpp`, `icu/icu4c/source/i18n/astro.h`
- `ThirdParty/icu/Sources/FoundationInternationalization/HinduCalendars.swift`: adapted from ICU (Apple calendars): `icu/icu4c/source/i18n/hinducal.cpp`, `icu/icu4c/source/i18n/hinducal.h`
- `ThirdParty/icu/Sources/FoundationInternationalization/AppleCalendarEngine.swift`: adapted from ICU (Apple calendars): `icu/icu4c/source/i18n/calendar.cpp`, `icu/icu4c/source/i18n/hinducal.cpp`, `icu/icu4c/source/i18n/unicode/calendar.h`, `icu/icu4c/source/i18n/chnsecal.cpp`
- `ThirdParty/icu/Sources/FoundationInternationalization/VietnameseAstronomy.swift`: adapted from ICU (Apple calendars): `icu/icu4c/source/i18n/astro.cpp`
- `ThirdParty/icu/Sources/FoundationInternationalization/VietnameseCalendar.swift`: adapted from ICU (Apple calendars): `icu/icu4c/source/i18n/vietnamesecal.cpp`, `icu/icu4c/source/i18n/chnsecal.cpp`, `icu/icu4c/source/i18n/gregoimp.cpp`

- `Sources/Foundation/Array/NSArray.m`: cites without adapting: `swiftlang/swift-corelibs-foundation` (`Sources/CoreFoundation/CFArray.c`)
- `ThirdParty/swift-overlay/Sources/Foundation/Bridging.swift`: cites without adapting: `swiftlang/swift` (`stdlib/public/core/BridgeObjectiveC.swift`)
- `Sources/Foundation/Bridge/NSString.m`: cites without adapting: `swiftlang/swift` (`stdlib/public/core/StringBridge.swift`, `stdlib/public/core/StringStorageBridge.swift`, `stdlib/public/stubs/SwiftNativeNSXXXBase.mm.gyb`)
- `ThirdParty/swift-overlay/Sources/Foundation/NumberBridging.swift`: cites without adapting: `swiftlang/swift-evolution`
- `Sources/Foundation/Bridge/StandardLibrary.m`: cites without adapting: `swiftlang/swift` (`stdlib/public/core/StringBridge.swift`, `stdlib/public/core/StringStorageBridge.swift`, `stdlib/public/stubs/FoundationHelpers.mm`, `stdlib/public/stubs/SwiftNativeNSXXXBase.mm.gyb`)
- `Sources/Foundation/Calendar/CalendarBridging.swift`: cites without adapting: `swiftlang/swift-foundation` (`Sources/FoundationEssentials/Calendar/Calendar.swift`)
- `Sources/Foundation/Calendar/Internationalization/CalendarEngine.swift`: cites without adapting: `swiftlang/swift-foundation` (`Sources/FoundationInternationalization/Calendar/Calendar_ICU.swift`)
- `Sources/Foundation/DateComponents/DateComponentsBridging.swift`: cites without adapting: `swiftlang/swift-foundation` (`Sources/FoundationEssentials/Calendar/DateComponents.swift`)
- `Sources/Foundation/Calendar/NSCalendar.swift`: cites without adapting: `swiftlang/swift-foundation` (`Sources/FoundationInternationalization/Calendar/Calendar_ObjC.swift`, `Sources/FoundationEssentials/Calendar/Calendar.swift`)
- `Sources/Foundation/Coding/NSKeyedArchiver.swift`: cites without adapting: `swiftlang/swift` (`stdlib/public/stubs/SwiftNativeNSXXXBase.mm.gyb`), `swiftlang/swift-foundation` (`Sources/FoundationEssentials/PropertyList/PlistEncoder.swift`)
- `Sources/Foundation/Decimal/DecimalBridging.swift`: cites without adapting: `swiftlang/swift-foundation` (`Sources/FoundationEssentials/Decimal/Decimal+Compatibility.swift`)
- `Sources/Foundation/Dictionary/NSDictionary.m`: cites without adapting: `swiftlang/swift` (`stdlib/public/core/DictionaryBridging.swift`)
- `ThirdParty/swift-overlay/Sources/Foundation/ErrorBridging.swift`: cites without adapting: `swiftlang/swift` (`stdlib/public/core/ErrorType.swift`, `stdlib/public/runtime/ErrorObject.mm`)
- `Sources/Foundation/Error/ErrorSupport.m`: cites without adapting: `swiftlang/swift` (`stdlib/public/runtime/ErrorObject.mm`)
- `Sources/Foundation/Notification/ObjectIdentity.swift`: cites without adapting: `apple-oss-distributions/objc4` (`runtime/objc-internal.h`)
- `Sources/Foundation/Error/SystemErrorDomains.swift`: cites without adapting: `apple-oss-distributions/xnu` (`osfmk/mach/error.h`), `swiftlang/swift-corelibs-foundation` (`Sources/CoreFoundation/CFError.c`)
- `Sources/Foundation/Error/include/Foundation/NSError.h`: cites without adapting: `swiftlang/swift` (`stdlib/public/runtime/DynamicCast.cpp`, `stdlib/public/runtime/ErrorObject.mm`)
- `Sources/Foundation/IndexPaths/NSIndexPath.swift`: cites without adapting: `swiftlang/swift-foundation` (`Sources/FoundationEssentials/IndexPath.swift`)
- `Sources/Foundation/Formatter/NumberFormat.swift`: cites without adapting: `swiftlang/swift-corelibs-foundation` (`Sources/CoreFoundation/CFNumberFormatter.c`)
- `Sources/Foundation/Locale/LocaleBridging.swift`: cites without adapting: `swiftlang/swift-foundation` (`Sources/FoundationInternationalization/Locale/Locale_ObjC.swift`)
- `Sources/UIKit/InterfaceOrientation.swift`: cites without adapting: `swiftlang/swift-corelibs-foundation` (`Sources/CoreFoundation/CFBundle_InfoPlist.c`)
- `Sources/Foundation/Number/NSLocale.swift`: cites without adapting: `swiftlang/swift-foundation` (`Sources/FoundationInternationalization/Locale/Locale_ObjC.swift`)
- `Sources/Foundation/Measurement/NSMeasurement.swift`: cites without adapting: `swiftlang/swift-corelibs-foundation` (`Sources/Foundation/NSMeasurement.swift`)
- `Sources/Foundation/Measurement/Units.swift`: cites without adapting: `swiftlang/swift-corelibs-foundation` (`Sources/Foundation/Unit.swift`)
- `Sources/Foundation/Root/Description.swift`: cites without adapting: `apple-oss-distributions/objc4` (`runtime/objc-runtime-new.mm`), `swiftlang/swift-corelibs-foundation` (`Sources/Foundation/NSObject.swift`)
- `Sources/Foundation/Bridge/StringFormat.swift`: cites without adapting: `swiftlang/swift-corelibs-foundation` (`Sources/CoreFoundation/CFString.c`)
- `Sources/Foundation/RunLoop/RunLoopClock.swift`: cites without adapting: `swiftlang/swift-corelibs-foundation` (`Sources/CoreFoundation/CFRunLoop.c`)
- `Sources/Foundation/RunLoop/RunLoopSupport.m`: cites without adapting: `swiftlang/swift-corelibs-libdispatch` (`src/queue.c`)
- `Sources/NashiRuntime/SessionClock.swift`: cites without adapting: `swiftlang/swift-corelibs-libdispatch` (`dispatch/time.h`)
- `Sources/Foundation/Set/NSSet.m`: cites without adapting: `swiftlang/swift` (`stdlib/public/core/SetBridging.swift`)
- `Sources/Foundation/Set/include/Foundation/NSNull.h`: cites without adapting: `swiftlang/swift` (`stdlib/public/stubs/OptionalBridgingHelper.mm`)
- `Sources/Foundation/String/NSStringAdditions.swift`: cites without adapting: `swiftlang/swift` (`stdlib/public/Darwin/Foundation/NSRange.swift`)
- `Sources/Foundation/String/NSMutableString.m`: cites without adapting: `swiftlang/swift` (`stdlib/public/core/StringBridge.swift`)
- `Sources/Foundation/URL/Tests/Programs/URLs/main.swift`: cites without adapting: `swiftlang/swift-foundation` (`Sources/FoundationEssentials/URL/URLComponents_ObjC.swift`)
- `Sources/Foundation/UUID/NSUUID.swift`: cites without adapting: `apple/swift` (`stdlib/public/Darwin/Foundation/UUID.swift`)
- `Sources/Foundation/UUID/UUIDBridging.swift`: cites without adapting: `apple/swift` (`stdlib/public/Darwin/Foundation/UUID.swift`)
- `Sources/ObjCRuntime/ObjectiveC.swift`: cites without adapting: `swiftlang/swift` (`stdlib/public/core/StringBridge.swift`)
- `Sources/Foundation/String/StringProtocolMembers.swift`: cites without adapting: `swiftlang/swift` (`stdlib/public/Darwin/Foundation/NSStringAPI.swift`)
- `Sources/ObjCRuntime/build-frameworks`: cites without adapting: `swiftlang/swift` (`utils/availability-macros.def`), `swiftlang/swift-foundation` (`Sources/FoundationEssentials/Data/Representations/Data+LegacyRepresentation.swift`)
- `Sources/ObjCRuntime/include/objc/objc-api.h`: cites without adapting: `apple-oss-distributions/objc4` (`runtime/objc-api.h`)
- `Sources/ObjCRuntime/include/objc/objc-sync.h`: cites without adapting: `apple-oss-distributions/objc4` (`runtime/objc-sync.h`)
- `Sources/ObjCRuntime/include/objc/runtime.h`: cites without adapting: `apple-oss-distributions/objc4` (`runtime/runtime.h`)
- `Sources/SwiftUI/InputComparison.swift`: cites without adapting: `swiftlang/swift` (`stdlib/public/core/ReflectionMirror.swift`, `stdlib/public/core/OutputStream.swift`)
- `Sources/SwiftUI/ViewEngine.swift`: cites without adapting: `swiftlang/swift` (`stdlib/public/core/ReflectionMirror.swift`)
- `Sources/Security/GenericPasswords.swift`: cites without adapting: `apple-oss-distributions/Security` (`keychain/securityd/SecItemSchema.c`, `keychain/securityd/SecDbItem.c`, `OSX/sec/Security/SecItemConstants.c`), `swiftlang/swift-corelibs-foundation` (`Sources/CoreFoundation/include/CFBase.h`)

In more words:

swift-corelibs-foundation, tag swift-6.4.3-RELEASE (commit
8ddfb630bbb581f71fba5960a821dbbd9215a70e, the pin of `toolchain/PINS.json`), Apache-2.0 WITH
Swift-exception, Copyright Apple Inc. and the Swift project authors, with the years its files
state; https://github.com/swiftlang/swift-corelibs-foundation, the files
`Sources/CoreFoundation/CFString.c`, `Sources/CoreFoundation/CFUniChar.c`,
`Sources/CoreFoundation/CFUnicodeDecomposition.c`, `Sources/CoreFoundation/CFStringUtilities.c`,
`Sources/CoreFoundation/CFStringTransform.c` and `Sources/CoreFoundation/CFStringEncodings.c`.
Nothing of it is vendored or linked. Adapted from it, rewritten in Swift and Objective-C, in `ThirdParty/swift-corelibs-foundation/Sources/Foundation/`:

* `CFStringComparison.swift`: comparing and searching with options and the folding of a cluster of
  characters, from `CFStringCompareWithOptionsAndLocale`, `CFStringFindWithOptionsAndLocale` and
  `__CFStringFoldCharacterClusterAtIndex`, and the order of its marks, from `CFUniCharPrioritySort`.
* `CFStringMembers.swift` and `StringICU.swift` provide transform identifiers,
  normalization, folding, localized comparison, non-lossy ASCII byte counts and
  newline membership. Turkic case folding in
  `CFStringComparison.swift` uses
  `CFUniCharMapCaseTo` as its source.
* `CFStringClusters.swift`: the range of a composed character sequence, from
  `CFStringGetRangeOfCharacterClusterAtIndex` and `_CFStringInlineBufferGetComposedRange`.
* `CFStringCase.swift`: where a word begins when capitalizing and the
  condition of the final sigma, from `CFStringCapitalize` and
  `CFUniCharGetConditionalCaseMappingFlags`.
* `CFStringLocalizedFormat.swift`: ICU number formatter setup for localized format specifiers,
  from `__CFStringFormatLocalizedNumber`.
* `CFStringHash.m`: the hash of a string, from `__CFStrHashCharacters`, `__CFStrHashEightBit` and
  `CFStringHashNSString`.
* `StringHashModel.swift` in `ThirdParty/swift-corelibs-foundation/Tests/Strings/`, the function
  `modelHash`, with which a test program checks that hash: from `__CFStrHashCharacters` and
  `HashNextFourUniChars`.

swift-corelibs-foundation, branch `main` as fetched on 2026-12-02 (the source `[CFN]` of
`docs/spec/Foundation/NSNumber.md`), Apache-2.0 WITH Swift-exception, Copyright Apple Inc. and
the Swift project authors, with the years its files state;
https://github.com/swiftlang/swift-corelibs-foundation, the files
`Sources/CoreFoundation/CFNumber.c` and `Sources/CoreFoundation/include/ForFoundationOnly.h`.
Nothing of it is vendored or linked. Adapted from it, rewritten in Swift, in
`ThirdParty/swift-corelibs-foundation/Sources/Foundation/`:

* `CFNumber.swift`: the type a number is stored as (an unsigned integer above the largest signed
  one, a float that is not finite held as a double), from `_CFNumberCreate` and
  `CFSInt128Struct`; the low word of the signed integer of 128 bits a floating-point value
  converts to, from `cvtFloat64ToSInt128`; and the hash of a number, from `__CFNumberHash`,
  `_CFHashInt` and `_CFHashDouble`.

swift-corelibs-foundation, tag swift-6.4.3-RELEASE as above, the file
`Sources/CoreFoundation/CFBasicHash.c`. Nothing of it is vendored or linked. Adapted from it,
rewritten in Objective-C, in the same directory:

* `CFBasicHash.m`: the numbers of buckets and the capacities, from `__CFBasicHashTableSizes`,
  `__CFBasicHashTableCapacities`, `__CFBasicHashGetNumBucketsIndexForCapacity`,
  `CFBasicHashGetNumBuckets` and `CFBasicHashGetCapacity`; making a table again at another size,
  from `__CFBasicHashRehash`; and inserting and removing an entry, from `__CFBasicHashAddValue`
  and `__CFBasicHashRemoveValue`.

The in-place changes to the vendored FoundationEssentials comparison, URL and string
operations are recorded in `ThirdParty/swift-foundation/README.md` under
`use-foundationessentials-string-comparison`, `use-foundationessentials-url-and-string-blocks`
and `single-byte-string-conversion`. The Nashi percent-encoding adapter is in
`Sources/Foundation/String/StringPercentEncoding.swift`.

swift-corelibs-foundation, tag swift-6.4.3-RELEASE as above, the files
`Sources/CoreFoundation/CFDateFormatter.c`, `Sources/Foundation/DateFormatter.swift` and
`Sources/Foundation/Formatter.swift`. Nothing of it is vendored or linked. Adapted from it,
rewritten in Swift, in `ThirdParty/swift-corelibs-foundation/Sources/`:

* `Foundation/ISO8601Pattern.swift`: the ICU date pattern of the options of
  `ISO8601DateFormatter`, from `__createISO8601FormatString`.
* `Foundation/ICUDateFormat.swift`: how the ICU date format of an `ISO8601DateFormatter` is set
  up (`__CreateCFDateFormatter`, `__ResetUDateFormat`, `__SetCalendarProperties`), formats
  (`CFDateFormatterCreateStringWithAbsoluteTime`), parses and reads a two-digit year
  (`CFDateFormatterGetAbsoluteTimeFromString`, `__CFDateFormatterHandleAmbiguousYear`).
* `FoundationEssentials/ICUDateFormatter.swift`: how the ICU date format of a `DateFormatter` is
  set up from its settings (`__CreateCFDateFormatter`, `__ResetUDateFormat`,
  `__SetCalendarProperties`, `__ApplyUDateFormatSymbol`, `CFDateFormatterSetFormat`), formats a
  date (`CFDateFormatterCreateStringWithAbsoluteTime`), parses a string into a cleared calendar
  with its two-digit start and reads an ambiguous year
  (`CFDateFormatterGetAbsoluteTimeFromString`, `__CFDateFormatterHandleAmbiguousYear`), reads its
  properties and symbols (`CFDateFormatterCopyProperty`), and turns a template into a pattern
  (`CFDateFormatterCreateDateFormatFromTemplate`, `_CFDateFormatterStripAMPMIndicators`).
* `FoundationEssentials/DateFormatterState.swift`: what the formatter keeps, that setting a style
  forgets an assigned format and that only whitespace may be left unread by `date(from:)`, from
  the type `State` of `DateFormatter.swift`; the copy of a formatter, the text of two styles and
  the format of a template, from `copy(with:)`, `localizedString(from:dateStyle:timeStyle:)` and
  `setLocalizedDateFormatFromTemplate(_:)` of the same file; the default two-digit start of a
  Gregorian locale, from `__CreateCFDateFormatter` of `CFDateFormatter.c`.
* `FoundationEssentials/FormatterContext.swift`: the six cases of `Formatter.Context`, from the
  enumeration of `Formatter.swift`.

swift (the Swift compiler and standard library), tag swift-5.4-RELEASE (commit
3e4fab9bb6a56fc30d43e72eaff5b096cf160c55), Apache-2.0 WITH
Swift-exception, Copyright Apple Inc. and the Swift project authors, with the years its files
state; https://github.com/swiftlang/swift, the Foundation overlay as Apple published it then,
`stdlib/public/Darwin/Foundation/`. Nothing of it is vendored or linked. Adapted from it, rewritten
in Swift, in `ThirdParty/swift-overlay/Sources/Foundation/`, whose license text is
`ThirdParty/swift-overlay/LICENSE`:

* `NumberBridging.swift`, from `stdlib/public/Darwin/Foundation/NSNumber.swift`: the conformances
  of the Swift numeric types to `_ObjectiveCBridgeable`, whether a type holds the value of a number
  exactly, the initializers of `Int`, `Double` and `Bool` from a number, and what a number is
  inside `AnyHashable`.
* `Notification.swift`, from `stdlib/public/Darwin/Foundation/Notification.swift`: the structure
  `Notification` with its equality, hash, descriptions and mirror, its conformance to
  `_ObjectiveCBridgeable`, and what an `NSNotification` is inside `AnyHashable`.
* `StringCodeUnits.swift`, from `stdlib/public/Darwin/Foundation/NSStringAPI.swift`: the
  initializer `String(utf16CodeUnits:count:)` as the String of the NSString that
  `init(characters:length:)` makes of the same units.
* `DataBridging.swift`, from `stdlib/public/Darwin/Foundation/Data.swift`: the conformances of
  `Data` to `ReferenceConvertible` and `_ObjectiveCBridgeable`, `Data.init(referencing:)`, and what
  an `NSData` is inside `AnyHashable`.

* `Bridging.swift`, from `String.swift`, `NSArray.swift`, `NSDictionary.swift`, `NSSet.swift` and
  `Foundation.swift` of `stdlib/public/Darwin/Foundation/`: the conformances of `String`,
  `Substring`, `Array`, `Dictionary`, `Set` and `AnyHashable` to `_ObjectiveCBridgeable`.
* `CollectionMembers.swift`, from `NSArray.swift`, `NSDictionary.swift`, `NSSet.swift`,
  `NSFastEnumeration.swift`, `NSString.swift` and `String.swift` of the same directory: the literals
  and variadic initializers of `NSArray`, `NSDictionary` and `NSSet`, the subscripts with a key of
  type `Any`, these classes and `NSEnumerator` as sequences, their mirrors, what each and an
  `NSString` is inside `AnyHashable`, and the `String` of an `NSString`.
* `IndexSetMembers.swift`, from `IndexSet.swift` and `NSIndexSet.swift` of the same directory:
  `IndexSet.Index` with the members that make a position and move it, the union, the coding, the
  conformances of `IndexSet` to `ReferenceConvertible` and `_ObjectiveCBridgeable`, what an
  `NSIndexSet` is inside `AnyHashable`, and `NSIndexSetIterator`.
* `NSRange.swift`, from `stdlib/public/Darwin/Foundation/NSRange.swift`: the conformances of
  `NSRange` (equality and hash, the two descriptions, the mirror and the coding in an unkeyed
  container), and `NSUnionRange` and `NSIntersectionRange`, from its `union(_:)` and
  `intersection(_:)`.
* `Measurement.swift`, from `stdlib/public/Darwin/Foundation/Measurement.swift`: the structure, the
  conversion between units, the operators, the comparisons and the hash, the descriptions and the
  mirror, the coding with its three private enumerations of keys, and the conformance to
  `_ObjectiveCBridgeable`.
* `NSDateQuickLook.swift`, from `stdlib/public/Darwin/Foundation/NSDate.swift`:
  `NSDate.customPlaygroundQuickLook`, the text of the date in the medium style and the time in the
  short one.
* `ErrorBridging.swift`, from `stdlib/public/Darwin/Foundation/NSError.swift`:
  `_convertNSErrorToError` and `_convertErrorToNSError` with `_GenericObjCError`, the conformances
  of `NSError` and `CFError` to `Error`, the domain and code of a `CustomNSError`,
  `_getErrorDefaultUserInfo` with the provider it sets, the recovery attempter, the protocols
  `CustomNSError` and `RecoverableError` with their default members, and the localized description
  of an `Error`.

swift-foundation, the row above, the vendored release. Adapted from it in
`ThirdParty/swift-foundation/Sources/Foundation/`, as the changes `data-reference-object`,
`path-strings`, `string-normalization`, `date-bridging`, `url-components-bridging`,
`url-bridging` of
`ThirdParty/swift-foundation/README.md`:

* `DataReference.swift`, from `Sources/FoundationEssentials/Data/Data+Bridging.swift`: the object a
  `Data` converts to (`__NSSwiftData`, `__DataStorage.bridgedReference(_:)`,
  `Data._bridgeToObjectiveCImpl()`) and the value taken back from it
  (`Data._bridgeFromObjectiveCAdoptingNativeStorageOf(_:)`).
* `PathStrings.swift`, from `Sources/FoundationEssentials/String/String+Path.swift`: the components
  of a path (`pathComponents`), the last one (`lastPathComponent`) and the path without it
  (`deletingLastPathComponent()`), the characters a path extension may not hold
  (`invalidExtensionScalars`), whether a text may be one (`validatePathExtension(_:)`), the extension
  of a path (`pathExtension`) and the path without it (`deletingPathExtension()`), and appending a
  component (`_appendingPathComponent(_:)`, `_standardizingSlashes`) or an extension
  (`appendingPathExtension(_:)`).

* `StringNormalization.swift`, from `_decomposed(_:as:into:nullTerminated:)` of
  `Sources/FoundationEssentials/String/String+Internals.swift` and `contains(_:)` of
  `Sources/FoundationEssentials/String/BuiltInUnicodeScalarSet.swift`: the canonical decomposition of
  a string, with the order of a run of combining marks and the reading of the character bitmap.
* `DateBridging.swift`, from `Sources/FoundationEssentials/Date.swift`: the conformances of `Date` to
  `ReferenceConvertible` and `_ObjectiveCBridgeable`, and what an `NSDate` is inside `AnyHashable`.
* `URLComponentsBridging.swift`, from `Sources/FoundationEssentials/URL/URLComponents.swift` and
  `Sources/FoundationEssentials/URL/URLComponents_ObjC.swift`: the conversions of `URLComponents` and
  `URLQueryItem` to and from objects, the two concrete subclasses that copy their values,
  and the `AnyHashable` representation of `NSURLComponents`.
* `URLBridging.swift`, from `Sources/FoundationEssentials/URL/URL.swift`, bridges `URL` and
  `NSURL` and supplies the `AnyHashable` representation of `NSURL`.

swift-corelibs-foundation, tag swift-6.4.3-RELEASE as above, the files
`Sources/Foundation/CGFloat.swift` and `Sources/CoreFoundation/CFError.c`. Nothing of it is vendored
or linked. Adapted from it:

* `ThirdParty/swift-corelibs-foundation/Sources/CoreGraphics/CGFloat.swift`, from the file of that
  name: the structure over its native value and its conformances, with the coding of the native
  value through a single-value container.
* `ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFError.swift`, from `CFError.c`,
  rewritten in Swift: the lookup of a key in the user info and then
  at the provider of the domain (`_CFErrorCopyUserInfoKey`), the steps of the localized description
  (`_CFErrorCreateLocalizedDescription`), the failure reason and the recovery suggestion
  (`_CFErrorCreateLocalizedFailureReason`, `_CFErrorCreateLocalizedRecoverySuggestion`), the
  description with its underlying errors three levels deep (`_CFErrorFormatDebugDescriptionAux`,
  `userInfoKeyValueShow`), equality (`__CFErrorEqual`) and the hash (`__CFErrorHash`).

swift-corelibs-foundation, tag swift-6.4.3-RELEASE as above, of `Sources/CoreFoundation/` the files
`CFPropertyList.c`, `CFBinaryPList.c`, `CFOldStylePList.c`, `CFDate.c`, `CFNumber.c`,
`CFStringScanner.c`, `include/ForFoundationOnly.h`, `CFBuiltinConverters.c`,
`CFStringEncodingDatabase.c`, `CFStringUtilities.c` and `CFICUConverters.c`. Nothing of it is vendored or linked. Adapted
from it, rewritten in Swift, in `ThirdParty/swift-corelibs-foundation/Sources/Foundation/`:

* `CFPropertyList.swift`: the errors (`__CFPropertyListCreateError`), what a property list is
  (`__CFPropertyListIsValidAux`), the XML form (`_CFAppendXML0` and what it calls, the text of a real
  from `__CFNumberCreateFormattingDescriptionAsFloat64` and of a date from
  `CFAbsoluteTimeGetGregorianDate`), the encoding of XML data (`encodingForXMLData`) and the order in
  which the three formats are tried (`_CFPropertyListCreateWithData`,
  `_CFPropertyListCreateFromUTF8Data`).
* `CFPropertyListXML.swift`: the parser of the XML form, from the functions of `CFPropertyList.c`
  from `lineNumber` to `parseXMLPropertyList`, and the white space before a real, from
  `__CFStringScanDouble` and `__CFIsWhitespace`.
* `CFOldStylePList.swift`: the parser of the old style and of strings files, from
  `CFOldStylePList.c`, and the characters of the NeXTSTEP encoding, from `NSToPrecompUnicodeTable`.
* `CFBinaryPList.swift`: the binary form, written and read, from `CFBinaryPList.c`, and the one number
  that is not a number, from `CFNumberCreate`.
* `CFStringEncodingNames.swift`: the encoding a registered name stands for, from
  `__CFStringEncodingGetFromCanonicalName`, its tables, `CFStringConvertIANACharSetNameToEncoding`
  and `__CFStringEncodingGetFromICUName` using the toolchain's ICU alias data.

llvm-project, tag swift-6.4.3-RELEASE (commit fb5f84d903a3b4e7aea15cd5666598a46f56c833), Apache-2.0
WITH LLVM-exception, part of the LLVM Project; https://github.com/swiftlang/llvm-project, the data
formatters of LLDB. Nothing of it is vendored or linked. Adapted from it, rewritten in Swift, in
`ThirdParty/llvm-project/Sources/Foundation/`, whose license text is `ThirdParty/llvm-project/LICENSE`:

* `TaggedPointerBounds.swift`: the lengths and the alphabet of the strings iOS holds in a tagged
  pointer, from `NSTaggedString_SummaryProvider` of `lldb/source/Plugins/Language/ObjC/NSString.cpp`,
  and the types of the integers and the range of the dates, from `NSNumberSummaryProvider` and
  `decodeTaggedTimeInterval` of `lldb/source/Plugins/Language/ObjC/Cocoa.cpp`.

Unicode Character Database, `UnicodeData.txt`, Unicode-3.0, Copyright Unicode, Inc.;
https://www.unicode.org/Public/UCD/latest/ucd/UnicodeData.txt, described by
https://www.unicode.org/reports/tr44/.
`ThirdParty/ucd/Sources/Foundation/HalfwidthFullwidthForms.swift` (compiled into `Foundation`) holds
the `<wide>` and `<narrow>` decomposition mappings of U+FF00 to U+FFEF, 240 entries, equal to
those of version 15.0.0 of the database; it serves the option `widthInsensitive` of comparing
and searching. The copyright and permission notice of Unicode License V3, which the license
requires to appear with copies of the data or in associated documentation, is reproduced in
full in `NOTICE` and is `ThirdParty/ucd/LICENSE`.

ICU of Apple, tag ICU-76142.2, Unicode-3.0, Copyright Unicode, Inc. and others;
https://github.com/apple-oss-distributions/ICU. The files
`ThirdParty/icu/Sources/FoundationInternationalization/*.swift` are written from its
`icu/icu4c/source/i18n/hinducal.cpp`, `vietnamesecal.cpp`, `chnsecal.cpp`, `gregoimp.cpp`,
`astro.cpp` and `calendar.cpp` (the tags ICU-76133,
ICU-76142.2 and ICU-76142.3.1 hold the same `hinducal.cpp` and `astro.cpp`); they are compiled
into `FoundationInternationalization` (`Sources/ObjCRuntime/build-frameworks`). The same
Unicode License V3 notice in `NOTICE` covers them; `ThirdParty/icu/LICENSE` is the license file of
that tag, with the earlier ICU License of International Business Machines Corporation and others,
whose copyright the upstream files also state. `vietnamesecal.cpp` is Copyright (C) 2025 Apple Inc.

libffi, MIT (Expat), https://github.com/libffi/libffi.
The Linux target build discovers the system installation through pkg-config and
links it into Foundation to call Objective-C methods with object arguments
(ADR-0212).

PyYAML (the system package `python3-yaml`; 6.0.1 on the development host), MIT, copyright
2017-2019 Ingy döt Net and 2006-2016 Kirill Simonov; https://pyyaml.org/, license text in
/usr/share/doc/python3-yaml/copyright. The `nashi` script imports it to read an XcodeGen
project description (ADR-0319). Nothing of it is vendored.

GTK 4 (the system's development files and libraries; 4.14.5 on the development host), LGPL-2.1-or-later,
https://www.gtk.org/, license text in /usr/share/doc/libgtk-4-dev/copyright. Only `nashi-viewer-gtk`
(`viewer-gtk/`, behind `nashi view`) links it, dynamically, when it is compiled at first use; nothing else needs it
and nothing of it is vendored (ADR-0313, ADR-0375).
