# swift-foundation in Nashi

Apple's swift-foundation at the release `VERSION` names, placed here on 2026-11-30 as the value
types of Nashi's module `Foundation` (PROMPT.md §6.1, ADR-0041). The license is `LICENSE.md`,
Apache 2.0, with the Runtime Library Exception the headers of the files name; `NOTICE.txt` is
upstream's and names the code upstream derived from others. `Sources/ObjCRuntime/build-frameworks`
builds the modules for `<arch>-nashi-linux-gnu`.

## What was taken

Of the repository at that commit, and nothing else:

- `LICENSE.md`, `NOTICE.txt`;
- `Sources/_FoundationCShims`: the C sources and `include/`;
- `Sources/FoundationEssentials` and `Sources/FoundationInternationalization`: every Swift source
  that the `CMakeLists.txt` files below the directory name, at its path. The few Swift files those
  lists leave out are left out here, since the build takes every `*.swift` file it finds.

Not taken initially: the CMake and SwiftPM files, `Sources/FoundationMacros` (the plugin of `#Predicate`,
`#Expression` and `#bundle`, a program for the compiler's host, now added as described below), the documentation catalogs,
tests, benchmarks and proposals.

## What was changed

The target answers `os(iOS)` with true and `os(Linux)` with false, and its availability platform
is iOS, on glibc and the Linux kernel (`toolchain/README.md`). The changes below follow from
that, from the ICU library the target uses, from the calendars that ICU lacks, and from what the
simulator answers; each names the files it changes, and every other file is as upstream has it.

Conditions that ask `targetEnvironment(simulator)` or `os(macOS) || os(iOS)` are as upstream has
them and take the branch of the iOS simulator on the target.

Each change has a name, its heading, by which it is cited. The changes made before names were
given carry the number they were cited by (`change 4`, `item 6`) beside the name; a change added
later gets a name only, and is added at the end of this file. Each lists the files it changes and
the files Nashi added for it in the paragraphs `tools/license-check` reads, `Files changed:` and
`Files added:`, by their paths from this directory; what the text above them shortens is there in
full.

### `linux-condition` (change 1)

Every `os(Linux)` of a Swift source reads `(os(Linux) || (os(iOS) && canImport(Glibc)))`, the
condition the standard library of the target uses for the same question (patch 0020 of
`toolchain/patches/swift`): what the sources do for Linux's kernel, C library and file system
they do on the target.

Files changed: `Sources/FoundationEssentials/Data/Data+Reading.swift`,
`Sources/FoundationEssentials/Data/Data+Writing.swift`,
`Sources/FoundationEssentials/FileManager/FileOperations.swift`,
`Sources/FoundationEssentials/Platform.swift`,
`Sources/FoundationEssentials/ProcessInfo/ProcessInfo.swift`,
`Sources/FoundationEssentials/TimeZone/TimeZone_Cache.swift`,
`Sources/FoundationEssentials/URL/URL.swift`.

### `home-directory` (change 2)

`FileManager.homeDirectoryForCurrentUser` and `homeDirectory(forUser:)` are unavailable on iOS
and so on the target, where the compiler refuses the five calls the sources make outside the
framework build. Each call is replaced by what the called member does: the URL of
`String.homeDirectoryPath()` or of `String.homeDirectoryPath(forUser:)`: two calls in `URL.swift`,
three in `FileManager+XDGSearchPaths.swift`.

Files changed: `Sources/FoundationEssentials/URL/URL.swift`,
`Sources/FoundationEssentials/FileManager/SearchPaths/FileManager+XDGSearchPaths.swift`.

### `compare-options-frozen` (change 3)

`String.CompareOptions` is `@frozen` and states its conformance to `BitwiseCopyable`. On iOS
the type is the system's set of options, a C type, which has the conformance
(https://developer.apple.com/documentation/foundation/nsstring/compareoptions); upstream's
own declaration, used where the framework is not built, leaves it out, and no other module
can add it.

Files changed: `Sources/FoundationEssentials/String/String+Essentials.swift`.

### `toolchain-icu` (change 4)

ICU is the official toolchain's library (ADR-0041), which differs from the ICU of iOS, and
where the simulator's answer is recorded the target gives it
(`docs/spec/Foundation/Calendar.md`, "Answered by the oracle"): a time zone of a fixed offset
from GMT made from an identifier ("UTC", "GMT+8"), and the one of offset 0, describes itself
as its identifier, any other as upstream writes it, `GMT (<offset>)`; the code that the
framework build runs for the repeated-day field (upstream's FIXME naming that ICU's lack of
the field) runs on the target too, the field being answered by the calendar engine of
`calendar-engine` (0 for every calendar of the toolchain's ICU, as the ICU of iOS answers for them); and the
identifier `vietnamese`, for which that ICU has no type and computes a Gregorian calendar,
uses ICU's Chinese calendar for symbols.

Files changed: `Sources/FoundationInternationalization/TimeZone/TimeZone_GMTICU.swift`,
`Sources/FoundationInternationalization/Calendar/Calendar_ICU.swift`.

### `calendar-engine` (change 5)

`_CalendarICU` makes its `ucal_*` calls on a calendar engine instead of a UCalendar: the
toolchain's UCalendar for the identifiers it supports as iOS does, and for the nine Hindu
identifiers and `vietnamese`, Nashi's adaptation of the ICU of iOS
(`ThirdParty/icu/`, behind the engine of `Sources/Foundation/Calendar/Internationalization/`,
both compiled into this module by `Sources/ObjCRuntime/build-frameworks`; ADR-0083). The type of `ucalendar`, its two
creations, and the UCalendar handed to the daylight-saving search change.

Files changed: `Sources/FoundationInternationalization/Calendar/Calendar_ICU.swift`.

### `date-comparison-and-description` (change 6)

`Date`: the operators `<=` and `>=` are taken out of `FoundationEssentials/Date.swift`, so
that the defaults of `Comparable` answer, which give true with NaN on either side as the
simulator does (A7 of the memo). The package's own code keeps upstream's comparison of the
intervals: `Date` gains the package members `isAtOrBefore(_:)`, `isAtOrAfter(_:)` and
`later(_:_:)` (the standard library's `max` with upstream's `>=`), which every call of `<=`,
`>=` and `max` on dates in both modules now makes, as do `isValidForEnumeration`, `capped` and
the validity guard of `Calendar.compare(_:to:toGranularity:)` in place of
`ClosedRange.contains`; the comparisons of the C-library text of `description` with the
distant dates compare the intervals as well. `description` and `description(with:)`
(`FoundationEssentials/Calendar/Date+Locale.swift`) call `_dateDescription(_:locale:)`, a
`dynamic package` function whose body is upstream's C-library text, and the added file
`FoundationInternationalization/Date+Description.swift` (Nashi's, Apache-2.0) replaces it, as
upstream's other hooks of that module are replaced, with ICU's date formatter: the constant
pattern upstream's comment gives for the framework, in GMT, and with a locale the full date
and time styles of the locale in the default time zone, neither lenient, each given the
instant rounded to the nearest millisecond (A10 to A17, A25).

Files changed: `Sources/FoundationEssentials/Date.swift`,
`Sources/FoundationEssentials/DateInterval.swift`,
`Sources/FoundationEssentials/Calendar/Calendar.swift`,
`Sources/FoundationEssentials/Calendar/Calendar_Enumerate.swift`,
`Sources/FoundationEssentials/Calendar/Calendar_Gregorian.swift`,
`Sources/FoundationEssentials/Calendar/Calendar_Recurrence.swift`,
`Sources/FoundationEssentials/Calendar/Date+Locale.swift`,
`Sources/FoundationInternationalization/Calendar/Calendar_ICU.swift`,
`Sources/FoundationInternationalization/Formatting/Date/Date+AnchoredRelativeFormatStyle.swift`,
`Sources/FoundationInternationalization/Formatting/Date/DateFormatStyle.swift`,
`Sources/FoundationInternationalization/TimeZone/TimeZone_ICUResource.swift`,
`Sources/FoundationInternationalization/TimeZone/TimeZone_SingleDSTRule.swift`.

Files added: `Sources/FoundationInternationalization/Date+Description.swift`.

### `data-legacy-abi`

`Foundation/Data` (2026-12-08, `docs/spec/Foundation/Data.md`, "Observed"). `build-frameworks`
compiles FoundationEssentials with `DATA_LEGACY_ABI`, as upstream's `Package.swift` does for
iOS, so `Data` has the inline form of at most 14 bytes the goldens show. The file that holds the
representation of `Data` under that condition,
`FoundationEssentials/Data/Representations/Data+LegacyRepresentation.swift`, which the
`CMakeLists.txt` files leave out, is taken on 2026-12-08 from the same commit as the rest. Where
the goldens answer as the Foundation overlay Apple published does (swiftlang/swift,
swift-5.4-RELEASE, `stdlib/public/Darwin/Foundation/Data.swift`) and not as these sources do, the
sources follow the overlay, each place marked `Nashi:`: the hash of a value that is not inline
takes at most its first 80 bytes (`Data/Representations/Data+InlineSlice.swift`,
`Data+LargeSlice.swift`); the mirror has its `bytes` child below 64 bytes (`Data/Data.swift`);
`enumerateBytes(_:)` enumerates the representation (`Data/Data+Deprecated.swift`).

Files changed: `Sources/FoundationEssentials/Data/Representations/Data+InlineSlice.swift`,
`Sources/FoundationEssentials/Data/Representations/Data+LargeSlice.swift`,
`Sources/FoundationEssentials/Data/Data.swift`,
`Sources/FoundationEssentials/Data/Data+Deprecated.swift`.

### `data-option-aliases`

The five option sets of `Data` (`ReadingOptions`, `WritingOptions`, `Base64EncodingOptions`,
`Base64DecodingOptions`, `SearchOptions`) are aliases of C types, as on iOS, where they are the
imported `NSData` options: Nashi's header `_FoundationCShims/include/NashiDataOptions.h`
declares them as the module `_NashiDataOptions` of `_FoundationCShims/include/module.modulemap`,
and the structs upstream declares where the framework is not built are replaced by the
aliases (`Data/Data+Reading.swift`, `Data+Writing.swift`, `Data+Base64.swift`,
`Data+Searching.swift`); `FileManager/FileManager+Files.swift`
and `String/String+IO.swift` import the module for its members.

Files changed: `Sources/_FoundationCShims/include/module.modulemap`,
`Sources/FoundationEssentials/Data/Data+Reading.swift`,
`Sources/FoundationEssentials/Data/Data+Writing.swift`,
`Sources/FoundationEssentials/Data/Data+Base64.swift`,
`Sources/FoundationEssentials/Data/Data+Searching.swift`,
`Sources/FoundationEssentials/FileManager/FileManager+Files.swift`,
`Sources/FoundationEssentials/String/String+IO.swift`.

Files added: `Sources/_FoundationCShims/include/NashiDataOptions.h`.

### `cocoa-error-domain`

`CocoaError`, where the framework is not built, states `_domain` and `_code`, so that an
NSError made of it has the Cocoa domain and its code, as on iOS (`Error/CocoaError.swift`).

Files changed: `Sources/FoundationEssentials/Error/CocoaError.swift`.

### `data-nashi-bridging`

Nashi's added file `Data/Data+NashiBridging.swift` (Apache-2.0) gives the module Foundation,
compiled with the same package name, the `package` members its conversion between `Data` and
`NSData` needs: the storage and range of a value that is not inline, and a value over the bytes
of a reference, made as the overlay's `__DataStorage(immutableReference:offset:)` is; and the
reading and writing of a file by its path, which the file members of `NSData` use.

Files changed: none.

Files added: `Sources/FoundationEssentials/Data/Data+NashiBridging.swift`.

### `foundation-abi-name`

`Foundation/Data` (2026-12-08, the memo's N10). `build-frameworks` compiles
FoundationEssentials with the ABI name `Foundation`, so its types describe themselves as those
of iOS do (`Foundation.Data`). Two declarations would then have the symbols of Nashi's module
Foundation: the directory `FoundationEssentials/NotificationCenter` (upstream's class
`NotificationCenter` where the framework is not built, and its message API nested in it) is
left out, removed on 2026-12-08, since Nashi's module declares the class and shadows this one;
`NSDebugDescriptionErrorKey` is `public` instead of `package` (`Error/CocoaError.swift`) and
Nashi's module declares it no more.

Files changed: `Sources/FoundationEssentials/Error/CocoaError.swift`.

### `json-date-formatter`

The case `formatted(_:)` of `JSONEncoder.DateEncodingStrategy` and its branch in the encoder,
and the case `formatted(_:)` of `JSONDecoder.DateDecodingStrategy` and its branch in the decoder,
are compiled under `(FOUNDATION_FRAMEWORK && !NO_FORMATTERS) || NASHI_DATE_FORMATTER`; the
build defines `NASHI_DATE_FORMATTER` for FoundationEssentials, which also compiles Nashi's
`DateFormatter` (`Sources/Foundation/ValueTypes/Essentials`), the payload of both cases
(ADR-0091, ADR-0092). Nothing else of these files changes for this.

Files changed: `Sources/FoundationEssentials/JSON/JSONEncoder.swift`,
`Sources/FoundationEssentials/JSON/JSONDecoder.swift`.

### `url-oracle-behavior`

Behavior of `URL` that the oracle's goldens of `Foundation/URL` contradict (ADR-0090,
`docs/spec/Foundation/URL.md`), each place marked `Nashi:`: the parser ends the user at the
first colon, refuses a relative reference with a colon before its first slash whether or not
it needs encoding, and escapes the `%` of an escape in a component it encodes
(`URL/URL_Parsing.swift`, `URL/URLEncoder.swift`); the hash takes the relative string alone
(`URL/URL.swift`); in `URL/URL_Impl.swift` deleting the last component and appending an
extension follow `_SwiftURL` of `URL/URL_Swift.swift`, a not-directory hint keeps the
trailing slashes of appended text, standardizing runs RFC 3986's remove_dot_segments as
written with no `/.` before a leading `//`, and decoded path text that is not UTF-8 reads as empty; a file system
representation repairs ill-formed UTF-8 with U+FFFD (`URL/URL_Info.swift`); the text of a
file URL and URL's file system representation are decomposed on the target as the framework
build does it, while a path string handed to a system call stays as written, and
`FileManager.createFile(atPath:contents:attributes:)` writes through its path string rather than
a file URL (`URL/URL_File.swift`, `URL/URL_Impl.swift`, `String/String+Internals.swift`,
`FileManager/FileManager+Files.swift`).

Files changed: `Sources/FoundationEssentials/URL/URL.swift`,
`Sources/FoundationEssentials/URL/URLEncoder.swift`,
`Sources/FoundationEssentials/URL/URL_File.swift`,
`Sources/FoundationEssentials/URL/URL_Impl.swift`,
`Sources/FoundationEssentials/URL/URL_Info.swift`,
`Sources/FoundationEssentials/URL/URL_Parsing.swift`,
`Sources/FoundationEssentials/String/String+Internals.swift`,
`Sources/FoundationEssentials/FileManager/FileManager+Files.swift`.

### `jsondecoder-framework-build`

What the framework build makes for three things the `Foundation/JSONDecoder` area observes
(ADR-0091, `docs/spec/Foundation/JSONDecoder.md`, "What Nashi implements"):

- `Decimal` is the C structure `NSDecimal`, declared in the new header
  `_FoundationCShims/include/decimal_shims.h` (Nashi's, Apache-2.0) with the fields and
  widths upstream's `Decimal.swift` gives its storage, so that the type describes itself as
  `NSDecimal` (`__C.NSDecimal`) as on iOS. `Decimal.swift` makes the name a type alias of
  it, imported publicly; `Decimal+Conformances.swift` compares the fields as the framework build does; the
  files that use the members import `_FoundationCShims` publicly, which `MemberImportVisibility`
  asks for (`Decimal+Math.swift`). `_FoundationCShims.h` includes the header.
- The `dataCorrupted` error for data that is not valid JSON carries as its underlying error a
  `CocoaError` with the code and user info of the framework build's `NSError`
  (`JSON/JSONScanner.swift`, `JSON/JSONDecoder.swift`).
- `CocoaError` states its domain and code to the runtime (`_domain`, `_code`), so that the
  `NSError` Nashi's Foundation makes of it is in the Cocoa domain with that code
  (`Error/CocoaError.swift`).

Files changed: `Sources/_FoundationCShims/include/_FoundationCShims.h`,
`Sources/FoundationEssentials/Decimal/Decimal.swift`,
`Sources/FoundationEssentials/Decimal/Decimal+Conformances.swift`,
`Sources/FoundationEssentials/Decimal/Decimal+Math.swift`,
`Sources/FoundationEssentials/JSON/JSONScanner.swift`,
`Sources/FoundationEssentials/JSON/JSONDecoder.swift`,
`Sources/FoundationEssentials/Error/CocoaError.swift`.

Files added: `Sources/_FoundationCShims/include/decimal_shims.h`.

### `date-formatter-types`

The C types Nashi's `DateFormatter`, compiled into FoundationEssentials
(`Sources/Foundation/ValueTypes/Essentials`, ADR-0092, ADR-0096), names as iOS declares them: the
enumerations of `Formatter.Context`, `DateFormatter.Style` and `DateFormatter.Behavior`
(`NSFormattingContext`, `NSDateFormatterStyle`, `NSDateFormatterBehavior`) and the structure
`NSRange` (`_NSRange`). Nashi's header `_FoundationCShims/include/NashiFormatterTypes.h`
(Apache-2.0) declares them as the module `_NashiFormatterTypes` of
`_FoundationCShims/include/module.modulemap`; Nashi's Foundation header `NSRange.h` includes it,
so that both modules name one type.

Files changed: `Sources/_FoundationCShims/include/module.modulemap`.

Files added: `Sources/_FoundationCShims/include/NashiFormatterTypes.h`.

### `data-writing-options-algebra`

`Data.WritingOptions` is a plain option set, as the simulator answers (`Foundation/ValueClasses`,
the memo's O3: `fileProtectionMask` contains each protection constant, and two constants that share
a bit intersect). `FoundationEssentials/Data/Data+WritingOptions.swift`, whose set algebra treats
the protection constants as the cases of an enumeration, is left out.

Files changed: none.

### `posix-error-domain`

`POSIXError`, where the framework is not built, states `_domain` and `_code`, so that an NSError
made of it, such as the underlying error of a failed read or write, has the POSIX domain and the
number of the error, as on iOS (`Error/ErrorCodes+POSIX.swift`; `Foundation/ValueClasses`, F4 to F6).

Files changed: `Sources/FoundationEssentials/Error/ErrorCodes+POSIX.swift`.

### `data-reference-object`

The object a `Data` converts to and the value taken back from it, for Nashi's module `Foundation`:
`DataReference.swift` is written from `Sources/FoundationEssentials/Data/Data+Bridging.swift`
(`__NSSwiftData`, `__DataStorage.bridgedReference(_:)`, `Data._bridgeToObjectiveCImpl()`,
`Data._bridgeFromObjectiveCAdoptingNativeStorageOf(_:)`), which upstream compiles in Apple's
framework build only and which stays as upstream has it. It reads the storage through the `package`
members of `data-nashi-bridging`. `Sources/ObjCRuntime/build-frameworks` compiles
`Sources/Foundation/` into the module `Foundation`, together with Nashi's own sources of it, and not
into the modules of the value types; the files there are under this project's license.
`THIRD_PARTY_NOTICES.md` records this one under the row swift-foundation (Data+Bridging).

The class `NSData` is Nashi's own, in `Sources/Foundation/Data/NSData.swift` of the repository.

Files changed: none.

Files added: `Sources/Foundation/DataReference.swift`.

### `path-strings`

The components of a path, the last one and the path without it, its extension and the path without
it, the characters an extension may not hold, and how a component or an extension is appended, for
the path members of `NSString`: `PathStrings.swift` is written from
`Sources/FoundationEssentials/String/String+Path.swift` (`pathComponents`,
`deletingLastPathComponent()`, `_appendingPathComponent(_:)`, `lastPathComponent`,
`invalidExtensionScalars`, `deletingPathExtension()`, `validatePathExtension(_:)`,
`appendingPathExtension(_:)`, `pathExtension`, `_standardizingSlashes`), whose own members are not visible outside their module and which stays as
upstream has it. It is compiled into `Foundation`, as `DataReference.swift` is, and recorded under the
row swift-foundation (String+Path).

`path(withComponents:)` and `isAbsolutePath`, which have no counterpart in that file, are Nashi's
own, in `Sources/Foundation/String/StringPaths.swift` of the repository.

Files changed: none.

Files added: `Sources/Foundation/PathStrings.swift`.

### `string-normalization`

The canonical decomposition of a string, `decomposedStringWithCanonicalMapping`, for Nashi's module
`Foundation`: `StringNormalization.swift` is written from
`Sources/FoundationEssentials/String/String+Internals.swift` (`_decomposed(_:as:into:nullTerminated:)`,
the walk over the text and the order of a run of combining marks) and
`Sources/FoundationEssentials/String/BuiltInUnicodeScalarSet.swift` (`contains(_:)`, the reading of a
character bitmap), which are not visible outside their module. It is compiled into `Foundation`, as
`DataReference.swift` is, and recorded under the row swift-foundation (String+Internals).

Files changed: none.

Files added: `Sources/Foundation/StringNormalization.swift`.

### `date-bridging`

The conversion between `Date` and `NSDate` and what an `NSDate` is inside `AnyHashable`:
`DateBridging.swift` is written from the part of `Sources/FoundationEssentials/Date.swift` that
upstream compiles in Apple's framework build only. It is compiled into `Foundation`, as
`DataReference.swift` is, and recorded under the row swift-foundation (Date).

The class `NSDate` is Nashi's own, in `Sources/Foundation/Date/NSDate.swift` of the repository.

Files changed: none.

Files added: `Sources/Foundation/DateBridging.swift`.

### `url-userinfo-colon`

A table `URLComponentAllowedMask.userinfo`, upstream's user and password set plus `:` (the
`userinfo` set of RFC 3986 that the comment above the tables names), which `RFC3986Parser` uses
in place of `.user` and `.password` to percent-encode and to validate a user and a password: the
`user` and `password` setters of `URLComponents`, its `percentEncodedUser` and
`percentEncodedPassword` setters, and its parser. The iOS simulator keeps `:` unescaped there
(`docs/spec/Foundation/URLComponents.md`, T2 and A22 to A24, A29). The tables `.user` and
`.password` stay as upstream has them, so `addingPercentEncoding(withAllowedCharacters:)` with
`.urlUserAllowed` or `.urlPasswordAllowed` still escapes `:` (`Foundation/String`,
`percent_add_user_set` and `percent_add_password_set`).

Files changed: `Sources/FoundationEssentials/URL/URLParser.swift`.

### `url-components-bridging`

The conversions of `URLComponents` and `URLQueryItem` to and from their reference types
come from the framework-only part of `Sources/FoundationEssentials/URL/URLComponents.swift`.
The concrete classes and their copies come from
`Sources/FoundationEssentials/URL/URLComponents_ObjC.swift`. The adaptation builds in
`Foundation` with Nashi's `NSURLComponents` and `NSURLQueryItem` as base classes. The former's
concrete subclass stores an immutable value. The latter keeps the item in the base class so
its designated initializer can select the concrete class without changing the object layout.
Conversion of a caller's own `NSURLComponents` subclass awaits its component accessors
(`docs/spec/Foundation/URLComponents.md`, N10). The row swift-foundation (URLComponents)
records this adaptation.

Files changed: none.

Files added: `Sources/Foundation/URLComponentsBridging.swift`.

### `url-components-object-methods`

The concrete classes in `Sources/Foundation/URLComponentsBridging.swift` also take equality
and hashing from `Sources/FoundationEssentials/URL/URLComponents_ObjC.swift`. The components
description from that file is reached through an Objective-C category in Nashi's
`NSURLComponents.m` (see `docs/spec/Foundation/URLComponents.md`, N14).

Files changed: none.

Files added: `Sources/Foundation/URLComponentsBridging.swift`.

### `url-components-mutable-storage`

The concrete components object now uses the mutex from
`Sources/FoundationEssentials/URL/URLComponents_ObjC.swift`. Its snapshots serve the bridge
and copies. Nashi's reference accessors write through a key path under the same lock
(`docs/spec/Foundation/URLComponents.md`, U31).

Files changed: none.

Files added: `Sources/Foundation/URLComponentsBridging.swift`.

### `url-components-port-identity`

The concrete components object stores the integer port's `NSNumber` alongside its
value under the same mutex. This preserves the identity of an assigned integer
across reads while keeping the bridge's integer conversion
(`docs/spec/Foundation/URLComponents.md`, A31 and N15).

Files changed: none.

Files added: `Sources/Foundation/URLComponentsBridging.swift`.

### `url-components-port-subclasses`

The port setter checks for an exact `NSNumber` before reading `intValue`.
Assignment of a subclass remains unimplemented pending an oracle observation
(`docs/spec/Foundation/URLComponents.md`, N15).

Files changed: none.

Files added: `Sources/Foundation/URLComponentsBridging.swift`.

### `url-reference-storage`

The Nashi extension in `Sources/Foundation/ValueTypes/Essentials/NSURLSupport.swift` uses
the parsed URL fields and the same lock per value as the framework bridge. The cache
holds a class instance from the higher module. Copying the parsed fields without the
cache lets that instance use URL accessors without retaining itself. The resolver can
select the existing RFC 1808 mode, and file system bytes can take the existing CFURL
encoding path without UTF-8 repair (docs/spec/Foundation/NSURL.md B2, B4, F11, P11).

Files changed: `Sources/FoundationEssentials/URL/URL_Impl.swift`,
`Sources/FoundationEssentials/URL/URL_Info.swift`.

### `url-file-path-encoding`

Record when the file path initializer encoded the path, so the value's
data representation can recover the original path while the reference
uses the encoded relative text (docs/spec/Foundation/NSURL.md B1, N13).

Files changed: `Sources/FoundationEssentials/URL/URL_Info.swift`.

### `url-data-components`

Make the component parsing step visible inside FoundationEssentials so
`NSURLSupport.swift` can preserve the text and scheme of a data representation
that fails URL validation (docs/spec/Foundation/NSURL.md N12).

Files changed: `Sources/FoundationEssentials/URL/URL_Parsing.swift`.

### `url-bridging`

The Foundation module builds the URL bridge from the framework-only section of
`Sources/FoundationEssentials/URL/URL.swift`, using Nashi's `NSURL` and the cache
described in `url-reference-storage`. The `AnyHashable` conversion of `NSURLComponents`
from `Sources/FoundationEssentials/URL/URLComponents.swift` takes a snapshot
through the existing components bridge.

Files changed: none.

Files added: `Sources/Foundation/URLBridging.swift`,
`Sources/Foundation/URLComponentsBridging.swift`.

### `property-list-format`

FoundationEssentials uses the same imported open enumeration for the Codable property-list
APIs that Foundation uses for its serializer. Apple's framework build shares the type through
`PropertyListSerialization.PropertyListFormat`. Nashi shares the C declaration to keep the
dependency from Foundation to FoundationEssentials.
The encoder publicly imports the declaration’s module because its public outputFormat
property exposes that type.

Files changed: `Sources/FoundationEssentials/PropertyList/PlistEncoder.swift`,
`Sources/FoundationEssentials/PropertyList/PlistDecoder.swift`,
`Sources/_FoundationCShims/include/module.modulemap`.

Files added: `Sources/_FoundationCShims/include/NashiPropertyListFormat.h`.

### `uuid-parsing-and-debug-conformance`

The non-Darwin parser requires ASCII hexadecimal pairs and canonical separator positions.
It preserves C-string termination (Foundation/UUID, P1–P20). UUID declares
`CustomDebugStringConvertible` using its existing property (D-type).

Files changed: `Sources/_FoundationCShims/uuid.c`,
`Sources/FoundationEssentials/UUID.swift`.

### `date-components-validity`

`DateComponents.isValidDate(in:)` uses the effective time zone for both conversion and
comparison, discards fractional seconds after the upper-bound check, and compares an
explicit leap-month flag. See the oracle results in `docs/spec/Foundation/DateComponents.md`.

Files changed: `Sources/FoundationEssentials/Calendar/DateComponents.swift`.

### `date-components-fixed-zone-description`

The DateComponents mirror formats a fixed zone as `GMT (<offset>)`. The ICU
fixed-offset zone supplies its offset through the existing time-zone protocol.
`description_calendar_and_time_zone` in the DateComponents memo records the
fixed-zone field alongside the calendar's own zone text.

Files changed: `Sources/FoundationEssentials/Calendar/DateComponents.swift`,
`Sources/FoundationInternationalization/TimeZone/TimeZone_GMTICU.swift`.

### `ios-process-info`

Expose the process agent as an NSObject and report the pinned iOS runtime identity.
Use the original argument vector and its executable name, report online processor
counts and raw monotonic uptime, and generate a fresh UUID with a decimal PID and
a monotonic clock suffix. See the oracle results in `docs/spec/Foundation/ProcessInfo.md`.

Files changed: `Sources/FoundationEssentials/ProcessInfo/ProcessInfo+API.swift`,
`Sources/FoundationEssentials/ProcessInfo/ProcessInfo.swift`.

### `process-info-unique-string-pid-padding`

Pad the decimal PID field of the target's unique string to a minimum width of five
digits, preserving larger PIDs in full. The public `g2_shape` golden records the
minimum width and equality with the process identifier after decimal parsing.

Files changed: `Sources/FoundationEssentials/ProcessInfo/ProcessInfo.swift`.

### `process-info-unique-string-decimal-pid`

Remove zero padding from the decimal PID field. The refreshed `g2_contains_pid`
and `g2_shape` goldens record an exact match with the decimal PID text.

Files changed: `Sources/FoundationEssentials/ProcessInfo/ProcessInfo.swift`.

### `operating-system-version-fixed-layout`

Declare the fixed layout of `OperatingSystemVersion` so clients can lower local
values as bitwise-copyable across the library evolution boundary.

Files changed: `Sources/FoundationEssentials/ProcessInfo/ProcessInfo+API.swift`.

### `process-info-unique-string-elapsed-time`

Convert raw monotonic uptime using a nominal 24 MHz rate. The pinned simulator's
public suffix tick-rate golden classifies all three samples within 2% of that
rate. The UUID supplies uniqueness independently of the clock reading.

Files changed: `Sources/FoundationEssentials/ProcessInfo/ProcessInfo.swift`.

### `operating-system-version-description-conformances`

Remove the version struct's custom description. The simulator's dynamic casts
to both description protocols return false.

Files changed: `Sources/FoundationEssentials/ProcessInfo/ProcessInfo+API.swift`.

### `operating-system-version-type-name`

Name the version structure `NSOperatingSystemVersion` and expose
`OperatingSystemVersion` as its Swift alias. The public version-description
goldens record the Objective-C spelling in the default Swift description.

Files changed: `Sources/FoundationEssentials/ProcessInfo/ProcessInfo+API.swift`.

### `process-info-active-processor-platform-guard`

Keep the target's online processor count in a dedicated branch and use the
shared Linux condition for the cgroup lookup in the remaining platform branch.

Files changed: `Sources/FoundationEssentials/ProcessInfo/ProcessInfo.swift`.

### `comparison-result-objc`

Expose the vendored integer enum to Objective-C so the Swift overlay can dispatch
`NSIndexPath.compare(_:)` to subclass overrides (docs/spec/Foundation/IndexPath.md U20).

Files changed: `Sources/FoundationEssentials/ComparisonResult.swift`.

### `decimal-oracle-behavior`

Use raw-value rounding and calculation types with the names and case values
recorded in the Decimal memo (U12–U13). Narrow a multiplication's exponent
explicitly to the signed storage width after the upper-bound check (U4–U5).
Expose the existing separator-aware renderer as SPI for the Foundation
dictionary-locale entry point. Use a checked exponent sum for shifts and an
unsigned magnitude for integer powers so that extreme arguments stay within
the existing calculation and error paths.
Bound the rounding work by the 128-bit mantissa and the maximum stored exponent.

Files changed: `Sources/FoundationEssentials/Decimal/Decimal.swift`,
`Sources/FoundationEssentials/Decimal/Decimal+Math.swift`.

### `decimal-coarse-rounding-exponent`

Keep the maximum stored exponent for zero or NaN results at scales beyond
the stored exponent range. The Decimal memo records the coarse-scale goldens
and the precondition on the minimum integer scale.

Files changed: `Sources/FoundationEssentials/Decimal/Decimal+Math.swift`.

### `decimal-open-enums-and-zero-rounding`

Import the rounding modes and calculation errors as open C enums, so Swift
switches recognize both their named cases and unknown values. For zero and
NaN, coarsening writes the requested exponent up to the storage limit while
preserving the value. The C enums live in `decimal_shims.h`, added in
`jsondecoder-framework-build`. See U5, U12 and U13 in the Decimal memo.

Files changed: `Sources/FoundationEssentials/Decimal/Decimal.swift`,
`Sources/FoundationEssentials/Decimal/Decimal+Compatibility.swift`,
`Sources/FoundationEssentials/Decimal/Decimal+Math.swift`.

### `decimal-minimum-power-exponent`

Match the free Decimal power function's minimum-exponent precondition
(Foundation/Decimal memo, E5). Zero and NaN still return NaN for that exponent.

Files changed: `Sources/FoundationEssentials/Decimal/Decimal+Compatibility.swift`.

### `time-zone-oracle-parity`

Match the simulator's descriptions for fixed offsets, the magnitude precondition of
`TimeZone(secondsFromGMT:)`, and the GMT display-name styles. Use the complete
ordered identifier list and US English display names observed by the public oracle.
Use the virtual date for ICU's generic names and the host zone fallback. See `docs/spec/Foundation/TimeZone.md`.

Files changed: `Sources/FoundationEssentials/TimeZone/TimeZone.swift`,
`Sources/FoundationEssentials/TimeZone/TimeZone_Cache.swift`,
`Sources/FoundationInternationalization/TimeZone/TimeZone_GMTICU.swift`,
`Sources/FoundationInternationalization/TimeZone/TimeZone_ICU.swift`.

Files added: `Sources/FoundationInternationalization/TimeZone/NashiTimeZoneNames.swift`.

### `calendar-stored-zone-description`

Use the upstream Calendar formatting, which prints the stored time zone's
description. The `Foundation/TimeZone/calendar_description_zero_offset_zones`
golden records the distinctions between zero-offset zone representations after
the calendar changes zones.

Files changed: none.

### `DateComponents zero-offset zone descriptions`

Use the stored calendar's description and preserve the explicit zero-offset
zone's own description. See
`Foundation/TimeZone/datecomponents_description_zero_offset_calendar` and
`Foundation/DateComponents/description_calendar_and_time_zone`. Explicit
nonzero fixed offsets retain their numeric GMT description, as recorded by
`Foundation/DateComponents/description_fixed_offset_and_named_zone`.

Files changed: `Sources/FoundationEssentials/Calendar/DateComponents.swift`.

### `greenwich-standard-zone-names`

Use the short standard name for the UK and Irish identifiers and aliases
recorded in `Foundation/TimeZone/names_greenwich_standard_zones`. Keep ICU's
long standard name for other zones outside the US English name table.

Files changed: `Sources/FoundationInternationalization/TimeZone/TimeZone_ICU.swift`.

### `time-zone-name-style-open-enum`

Import an open integer enumeration on the Nashi target so both NameStyle
spellings support unknown raw values and unknown switch cases. See
`docs/spec/Foundation/TimeZone.md` (U27 and U46).

Files changed: `Sources/FoundationEssentials/TimeZone/TimeZone.swift`,
`Sources/_FoundationCShims/include/module.modulemap`.

Files added: `Sources/_FoundationCShims/include/NashiTimeZoneNameStyle.h`.

### `icu-named-time-zone-display-names`

Use ICU display names for every locale, including the current locale for
abbreviations. Remove the US English name table. Select the short standard form
using the canonical zone's CLDR metazone and ICU daylight saving adjustment.
See `docs/spec/Foundation/TimeZone.md` (U45 and U47).

Files changed: `Sources/FoundationInternationalization/TimeZone/TimeZone_ICU.swift`.

File removed: `Sources/FoundationInternationalization/TimeZone/NashiTimeZoneNames.swift`.

Files added: `Sources/FoundationInternationalization/TimeZone/NashiTimeZoneIdentifiers.swift`.

### `regional-time-zone-display-names`

Use the complete observed six-style names for the known zones in US English,
US English (POSIX), and Canadian English, with ICU supplying names outside
that data. For dated abbreviations, use the pinned host's US English (POSIX)
short names when the current locale is unlocalized.
See `docs/spec/Foundation/TimeZone.md` (U10, U13, and U49).

Files changed: `Sources/FoundationInternationalization/TimeZone/TimeZone_ICU.swift`.

Files added: `Sources/FoundationInternationalization/TimeZone/NashiTimeZoneNames.swift`.

### `time-zone-bridging`

Build the TimeZone and NSTimeZone bridging conformances with Foundation, where
NSTimeZone is defined. The conformances adapt Apple's swift-foundation bridge to
Nashi's NSTimeZone storage and archive classes. See
`docs/spec/Foundation/TimeZone.md` for declarations and observations.

Files added: `Sources/Foundation/TimeZoneBridging.swift`.


### `sort-descriptor-comparators`

Use localized-standard string defaults, locale-aware string comparators, and the
selector-based descriptor coding observed in Foundation/SortDescriptor. Integrate
selector evaluation with the NSObject overlay and use an open Objective-C comparison
result to preserve unknown integer raw values.

Files changed: `Sources/FoundationInternationalization/String/SortDescriptor.swift`,
`Sources/FoundationInternationalization/String/String+SortComparator.swift`,
`Sources/FoundationInternationalization/String/KeyPathComparator.swift`,
`Sources/FoundationEssentials/ComparisonResult.swift`,
`Sources/FoundationEssentials/Decimal/Decimal+Math.swift`,
`Sources/_FoundationCShims/include/module.modulemap`.

Files added: `Sources/_FoundationCShims/include/NashiComparisonResult.h`.

### `shared-sort-collation`

Use the same localized comparison for the Foundation selectors and Swift
comparators. Preserve locale collation with literal options and use numeric
run length and collation for forced ties. See
`docs/spec/Foundation/SortDescriptor.md`.

Files changed: `Sources/FoundationInternationalization/String/String+SortComparator.swift`.

### `optional-sort-descriptor-key`

Carry the optional key of decoded selector comparisons to the Foundation
overlay. See `docs/spec/Foundation/SortDescriptor.md` for the simulator
observation and the comparison behavior used by the overlay.

Files changed: `Sources/FoundationInternationalization/String/SortDescriptor.swift`.

### `require-selector-comparison-key`

Require a KVC key when evaluating a selector-based Swift sort descriptor, as
observed during descriptor conversion in `docs/spec/Foundation/SortDescriptor.md`.
Keep decoding independent of that comparison precondition.

Files changed: `Sources/FoundationInternationalization/String/SortDescriptor.swift`.

### `package-sort-descriptor-bridge`

Keep selector evaluation within the SwiftFoundation package shared by
Foundation and FoundationInternationalization.

Files changed: `Sources/FoundationInternationalization/String/SortDescriptor.swift`.

### `locale-target-behavior`

The observations below are recorded in `docs/spec/Foundation/Locale.md`.

- `Calendar.swift` exposes the existing calendar identifier parser through the
  Foundation implementation SPI.
- `Locale+Language.swift` builds the ordered system language list directly from the
  recorded language, script, and region subtags (U6). It also adds a helper to omit
  an explicit default script when the ICU lookup is available.
- `Locale.swift` routes the legacy locale and language canonicalizers through the
  C shims to the adapted `CFLocaleIdentifier.c` documented in
  [swift-corelibs-foundation](../swift-corelibs-foundation/README.md) (U3). It exposes
  the locale canonicalizer through the Foundation implementation SPI and uses it
  after default-script elision in the language-components initializer. It also
  uses the imported open language direction enum and omits preferences when
  encoding the current-locale sentinels (U24).
- `Locale_Cache.swift` supplies the pinned current locale and preferred language
  (U6).
- `Locale+Components_ICU.swift` uses the observed ISO language code and numbering
  system lists (U17, U18). It supplies the ICU-backed default-script lookup by
  inferring a script with the explicit script removed, and imports the open
  language direction enum where the formatter types module is available.
- `Locale_ICU.swift` imports the Foundation implementation SPI and returns a
  fresh shuffle of the complete available identifier list on each read (U17).
- `NashiFormatterTypes.h` declares the open language direction enum so it can
  represent unnamed raw values (`nslocale_language_direction_values`).
- `_FoundationCShims.h` declares the legacy canonicalization function and its
  output buffer capacity function for the Nashi target.
- `Locale+AvailableIdentifiers.swift` stores the complete identifier membership
  recorded by the simulator (U17).

Files changed: `Sources/FoundationEssentials/Calendar/Calendar.swift`,
`Sources/FoundationEssentials/Locale/Locale+Language.swift`,
`Sources/FoundationEssentials/Locale/Locale.swift`,
`Sources/FoundationEssentials/Locale/Locale_Cache.swift`,
`Sources/FoundationInternationalization/Locale/Locale+Components_ICU.swift`,
`Sources/FoundationInternationalization/Locale/Locale_ICU.swift`,
`Sources/_FoundationCShims/include/_FoundationCShims.h`.

Files added: `Sources/FoundationInternationalization/Locale/Locale+AvailableIdentifiers.swift`,
`Sources/_FoundationCShims/include/NashiFormatterTypes.h`.

### `legacyCanonicalIdentifier`

`Locale.swift` validates every byte of the input against the ASCII and 256-byte
limits before calling the legacy C canonicalizers. On valid input the C
string ends at the first NUL (U44–U46, U48–U49).

Files changed: `Sources/FoundationEssentials/Locale/Locale.swift`.

### `locale-collator-identifier`

Open ICU's collator with the locale's collator identifier so comparisons honor its
collation and language preferences. Fixed locales without preferences use their
identifier. See U57 in `docs/spec/Foundation/Locale.md`.

Files changed: `Sources/FoundationInternationalization/String/String+SortComparator.swift`.

### `file-manager-compatibility`

Use NSObject identity and the documented delegate protocol shape. Preserve source
modification times on file copies, allow moves to the same path, and report a
regular-file ancestor when creating intermediate directories. On the target,
read Linux inode metadata and store settable creation dates and extension visibility
as extended attributes. The FileManager memo records the public oracle cases.

Files changed: `Sources/FoundationEssentials/FileManager/SwiftFileManager.swift`,
`Sources/FoundationEssentials/FileManager/SwiftFileManagerDelegate.swift`,
`Sources/FoundationEssentials/FileManager/FileOperations.swift`,
`Sources/FoundationEssentials/FileManager/FileManager+Directories.swift`,
`Sources/FoundationEssentials/FileManager/FileManager+Files.swift`,
`Sources/_FoundationCShims/include/filemanager_shims.h`.

### `directory-enumeration-options-layout`

Expose the fixed unsigned-integer layout of the bitwise-copyable directory
enumeration options to modules built with library evolution.

Files changed: `Sources/FoundationEssentials/FileManager/SwiftFileManager.swift`.

### `file-manager-delegate-lock`

Guard weak delegate storage with a mutex. Accessors release the mutex before
callers can invoke delegate methods, allowing delegate callbacks to reenter FileManager.

Files changed: `Sources/FoundationEssentials/FileManager/SwiftFileManager.swift`.

### `url-package-resource-key`

Give the target's URL resource key identity and expose the documented package key.

Files changed: `Sources/FoundationEssentials/URL/URL.swift`.

### `url-resource-key-raw-representation`

Make URL resource keys string-backed RawRepresentable values and carry typed
unset resource keys in the FileManager Cocoa error. The Foundation overlay
bridges them to NSString objects when forming the NSError payload (U37, U39).

Files changed: `Sources/FoundationEssentials/URL/URL.swift`,
`Sources/FoundationEssentials/FileManager/FileManager+Files.swift`.

### `file-manager-persistent-creation-date`

On the Linux-backed iOS target, skip the vendored catalog setter. Store creation
dates and extension visibility in separate user xattrs, and report failures
through the existing file-write error conversion. Extension visibility writes
require ordinary write access and include the unset resource key on failure
(FileManager U32–U34, U37).

Store creation dates in seconds relative to the Foundation epoch with a `ref:`
prefix. Map NaN to the Unix epoch and clamp other values to the inferred signed
64-bit nanosecond bounds. Read older unprefixed values as seconds since 1970
(FileManager U36, U38).

Files changed: `Sources/FoundationEssentials/FileManager/FileManager+Files.swift`.

### `locale-application-preferred-languages`

Allow Foundation to publish the standard UserDefaults argument-domain language
override to Locale. User-wide and default preferences retain their existing source.
See `docs/spec/Foundation/URLProtocol.md`, U3.

Files changed: `Sources/FoundationEssentials/Locale/Locale.swift`,
`Sources/FoundationEssentials/Locale/Locale_Cache.swift`.

### `file-manager-creation-date-permissions`

Keep successful creation-date writes in a process-wide inode metadata table.
Writes denied by the file mode on an owned item use that table alone. Key dates
by device, inode and birth timestamp to distinguish reused inodes. Neither the
read nor the write changes the item's permissions (FileManager U34, U35, U40,
U41). Accessible user xattrs still provide persistent storage.

Files changed: `Sources/FoundationEssentials/FileManager/FileManager+Files.swift`,
`Sources/_FoundationCShims/include/filemanager_shims.h`.

### `file-manager-creation-date-xattr-precedence`

Read the persistent creation-date xattr before the process-local fallback so
writes by other processes are visible. Successful xattr writes clear an older
fallback entry. Keep an in-memory date when an eligible write returns
`EACCES` or when a FileManager permission change makes the xattr unreadable
with `EACCES` (FileManager U34, U35, U40, U41).

Files changed: `Sources/FoundationEssentials/FileManager/FileManager+Files.swift`.

### `file-manager-creation-date-write-only`

Update the inode fallback after a successful creation-date xattr write when
Linux denies read access to the xattr on the owned item. Keep xattr precedence
when read access is available (FileManager U35).

Files changed: `Sources/FoundationEssentials/FileManager/FileManager+Files.swift`.

### `FileManager search path and relationship raw values`

`SearchPathDirectory` and `URLRelationship` store their raw integer so their
failable initializers can preserve unnamed values, as observed by the
`SearchPathDirectory_raw_values` and `URLRelationship_raw_values` public probes.
These types, `SearchPathDomainMask`, and `ItemReplacementOptions` explicitly
export their documented `BitwiseCopyable` conformances.

Files changed: `Sources/FoundationEssentials/FileManager/SwiftFileManager.swift`.

### `FileManager file type attribute bridging`

Use the Swift standard library's Objective-C string bridge for the item type
attribute on the Nashi target, matching the representation used by the Darwin
branch. This supports both the string check recorded in FileManager U21 and
casts to `FileAttributeType`, as exercised by the path enumerator in U44.

Files changed: `Sources/FoundationEssentials/FileManager/FileManager+Files.swift`.

### `iOS application sandbox directories`

Use Nashi's application-container search paths for FileManager lookups and its
temporary directory, and share that container with URL home lookups. See
`docs/spec/Foundation/SandboxDirectories.md` for the oracle records. Build the
existing URL search-directory initializer on the Nashi target as it delegates
directly to FileManager.

Files changed: `Sources/FoundationEssentials/FileManager/FileManager+Directories.swift`, `Sources/FoundationEssentials/URL/URL.swift`.

### `locale-number-symbols-from-icu`

Restore the vendored ICU implementation of decimal and grouping separators.
String formatting also takes grouping widths from its ICU formatter (ADR-0156).

Files changed: none.

### `use-foundationessentials-string-comparison`

Make the vendored comparison and search operations, including the Unicode scalar view's
character search, available within the SwiftFoundation package. Nashi's Foundation supplies their Core Foundation scalar operations for
width conversion, canonical decomposition and case folding through dynamic replacements.

Files changed: `Sources/FoundationEssentials/String/String+Comparison.swift`,
`Sources/FoundationEssentials/String/UnicodeScalar.swift`.

### `use-foundationessentials-url-and-string-blocks`

Expose the existing URL encoder, decoder, component masks, and string block
bounds within the SwiftFoundation package. The Foundation adapters use these
operations for percent coding and for line and paragraph enumeration.

Files changed: `Sources/FoundationEssentials/URL/URLEncoder.swift`,
`Sources/FoundationEssentials/URL/URLParser.swift`,
`Sources/FoundationEssentials/String/StringProtocol+Essentials.swift`.

The Nashi CharacterSet and StringProtocol adapters live in
the repository’s `Sources/Foundation/String/StringPercentEncoding.swift`.

### `single-byte-string-conversion`

Route strict ASCII and both ISO Latin 1 and Mac Roman conversion modes through
the Foundation encoding hook to share canonical composition with the byte-count
and convertibility queries. The hook uses the vendored Mac Roman scalar mapping.

Files changed: `Sources/FoundationEssentials/String/StringProtocol+Essentials.swift`.

### `FileManager file size attribute bridging`

Bridge the item size to an Objective-C number on the Nashi target so it can
cast to either Swift integer type when representable. The UserDefaults
`storage_application_location` oracle completes a scan that requires the
size of every regular file to cast to `Int`.

Files changed: `Sources/FoundationEssentials/FileManager/FileManager+Files.swift`.

### `CombineCoderConformances`

Nashi declares the four Combine coder conformances in Foundation. Its build defines
`NASHI_FOUNDATION_COMBINE_OVERLAY` to skip the duplicate declarations in FoundationEssentials,
which can also find Nashi's Combine module.

Files changed: `Sources/FoundationEssentials/Codable.swift`.

### `attributed-string-foundation-scope`

Enable scoped initialization and ordinary Codable on Nashi using reflected Swift
scope fields. Give the Objective-C bridge SPI access to typed storage, UTF-16
indices, and scalar-aligned run construction. Use checked addition for the UTF-16
range end, as in the upstream framework branch. Strip diacritics with Swift's
canonical decomposition and the upstream framework branch's cutoff. See
`docs/spec/Foundation/AttributedString.md` and ADR-0099.

Files changed: `Sources/FoundationEssentials/AttributedString/AttributeContainer.swift`,
`Sources/FoundationEssentials/AttributedString/AttributeScope.swift`,
`Sources/FoundationEssentials/AttributedString/AttributedString.swift`,
`Sources/FoundationEssentials/AttributedString/AttributedStringAttributeStorage.swift`,
`Sources/FoundationEssentials/AttributedString/AttributedStringCodable.swift`,
`Sources/FoundationEssentials/AttributedString/Conversion.swift`,
`Sources/FoundationEssentials/String/UnicodeScalar.swift`.

### `gregorian-negative-month-clamp`

Adjust the year used to cap the day when carrying a negative month in Gregorian
date arithmetic by subtracting the month quotient before the day clamp. The oracle
regressions and century-boundary probe are recorded in `docs/spec/Foundation/Calendar.md`.

Files changed: `Sources/FoundationEssentials/Calendar/Calendar_Gregorian.swift`.

### `predicate-localized-search`

Build the vendored localized-standard-contains expression in the Foundation overlay,
where StringProtocol's localizedStandardContains method uses the locale-aware
range search. The other localized comparison expression remains under the
upstream framework condition. The pinned host toolchain builds FoundationMacros
and loads it through its external plugin server (ADR-0265).

File removed: `Sources/FoundationInternationalization/Predicate/LocalizedString.swift`.

Files added: `Sources/Foundation/PredicateLocalizedString.swift`.

### `predicate-framework-macro-host`

Take the Swift sources listed below from `Sources/FoundationMacros` at the pinned
commit and build the shared library for the compilation host with
`FOUNDATION_FRAMEWORK` and `FOUNDATION_MACROS_LIBRARY`. The framework configuration
permits localizedStandardContains in predicate closures and names Foundation in
its generated expressions. Retain the unsupported-component result for any
keypath component other than property, optional and subscript; the host SwiftSyntax also has a method case
which it does not expose publicly. The official toolchain provides
SwiftSyntax and the external plugin server (ADR-0265).

Files added: `Sources/FoundationMacros/FoundationMacros.swift`,
`Sources/FoundationMacros/BundleMacro.swift`, `Sources/FoundationMacros/PredicateMacro.swift`.

### `session-clock`

`Date()` and `ProcessInfo.systemUptime` read the virtual clock of a session of
`nashi run` where there is one (`docs/spec/NashiHost/VirtualClock.md`), through
the functions NashiRuntime exports, and the machine's clocks otherwise. The
functions are looked up by name, so that FoundationEssentials links nothing more.

Files changed: `Sources/FoundationEssentials/Date.swift`,
`Sources/FoundationEssentials/ProcessInfo/ProcessInfo.swift`.
