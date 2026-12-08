# swift-foundation in Nashi

Apple's swift-foundation at the release `VERSION` names, placed here on 2026-11-30 as the value
types of Nashi's module `Foundation` (PROMPT.md §6.1, ADR-0041). The license is `LICENSE.md`,
Apache 2.0, with the Runtime Library Exception the headers of the files name; `NOTICE.txt` is
upstream's and names the code upstream derived from others. `Sources/ObjCRuntime/build-frameworks`
builds the modules for `<arch>-nashi-linux-gnu`.

## What was taken

Of the repository at that commit, and nothing else:

- `LICENSE.md`, `NOTICE.txt`;
- `Sources/_FoundationCShims`: the three C sources and `include/`;
- `Sources/FoundationEssentials` and `Sources/FoundationInternationalization`: every Swift source
  that the `CMakeLists.txt` files below the directory name, at its path. The few Swift files those
  lists leave out are left out here, since the build takes every `*.swift` file it finds.

Not taken: the CMake and SwiftPM files, `Sources/FoundationMacros` (the plugin of `#Predicate`,
`#Expression` and `#bundle`, a program for the compiler's host), the documentation catalogs,
tests, benchmarks and proposals.

## What was changed

The target answers `os(iOS)` with true and `os(Linux)` with false, and its availability platform
is iOS, on glibc and the Linux kernel (`toolchain/README.md`). Three kinds of change follow from
that, and a fourth from the ICU library the target uses; they are in the eleven files below, and
every other file is as upstream has it.

1. Every `os(Linux)` of a Swift source reads `(os(Linux) || (os(iOS) && canImport(Glibc)))`, the
   condition the standard library of the target uses for the same question (patch 0020 of
   `toolchain/patches/swift`): what the sources do for Linux's kernel, C library and file system
   they do on the target.
   `FoundationEssentials/Data/Data+Reading.swift`, `Data/Data+Writing.swift`,
   `FileManager/FileOperations.swift`, `Platform.swift`, `ProcessInfo/ProcessInfo.swift`,
   `TimeZone/TimeZone_Cache.swift`, `URL/URL.swift`.
2. `FileManager.homeDirectoryForCurrentUser` and `homeDirectory(forUser:)` are unavailable on iOS
   and so on the target, where the compiler refuses the five calls the sources make outside the
   framework build. Each call is replaced by what the called member does: the URL of
   `String.homeDirectoryPath()` or of `String.homeDirectoryPath(forUser:)`.
   `FoundationEssentials/URL/URL.swift` (two), `FileManager/SearchPaths/FileManager+XDGSearchPaths.swift`
   (three).
3. `String.CompareOptions` is `@frozen` and states its conformance to `BitwiseCopyable`. On iOS
   the type is the system's set of options, a C type, which has the conformance
   (https://developer.apple.com/documentation/foundation/nsstring/compareoptions); upstream's
   own declaration, used where the framework is not built, leaves it out, and no other module
   can add it.
   `FoundationEssentials/String/String+Essentials.swift`.
4. ICU is the official toolchain's library (ADR-0041), which differs from the ICU of iOS, and
   where the simulator's answer is recorded the target gives it
   (`docs/spec/Foundation/Calendar.md`, "Answered by the oracle"): a time zone of a fixed offset
   from GMT describes itself as its identifier, as every other zone does, where upstream writes
   `GMT (<offset>)`; outside the framework build `dateComponents(_:from:)` of an ICU calendar
   answers `isRepeatedDay` false when the set asks for it and the calendar is none of the five
   that `Calendar` itself counts as having repeated days (that ICU has no repeated-day field,
   upstream's FIXME, and upstream answers nil); and the identifier `vietnamese`, for which that
   ICU has no type and computes a Gregorian calendar, opens ICU's Chinese calendar.
   `FoundationInternationalization/TimeZone/TimeZone_GMTICU.swift`,
   `FoundationInternationalization/Calendar/Calendar_ICU.swift`.

Conditions that ask `targetEnvironment(simulator)` or `os(macOS) || os(iOS)` are as upstream has
them and take the branch of the iOS simulator on the target.
