<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/ValueClasses

Spec memo for the classes `NSData` and `NSMutableData` (creating from bytes, with and without a
copy, reading the bytes and the length, ranges, searching, appending, replacing and resizing,
`isEqual`, hashing and copying, the hexadecimal description, Base64, writing to and reading from
files), for the five option sets nested in `NSData` that those members take, for the class
`NSDate` (the time interval since the reference date and since 1970, comparing, `isEqual`,
`hash`, `description`, the current time, the two distant dates, the legacy members), for the
constant `NSTimeIntervalSince1970`, for `NSTemporaryDirectory()` and for the bridges
`Data as NSData` and `Date as NSDate` in both directions (PROMPT.md §7.6 step 2). `NSURL` is the area `Foundation/NSURL`.

Every statement under "Documented behavior" is an own-words summary of the cited source; nothing
is quoted. "Unspecified" marks what the sources do not say; each such item states the inputs that
make the open answers differ and the value that tells them apart. The oracle's first run of the
area refused some spellings at build time ("What the oracle's build refused") and ended its
process on some calls ("Ended the process"); every other probe of that run has a golden, and the
goldens are the answers of the items whose probes they are. The statements that rest on an
observation are those two sections, and every sentence that says "the oracle answered",
"Answer" or names a golden (in K1 to K5, K12, C4, C8, C10, G5, G12, G13, M3, E1 to E8, F1 to F11,
T4, T13, S3, S7, S8, S9, B7, R1, R2 and X3). Everything else rests on the cited pages. Where the memo names what the oracle found for another area
(`Foundation/NSArray`), that is a fact about that area's classes only and a reason to keep a
case apart, not an answer. Where a documented statement and a golden disagree, the golden
decides (PROMPT.md §3), and the statement is then marked so.

`Foundation/ValueClassesListing` lists this area in `conformance/TARGET_AREAS.txt`.
The public probes now run against Nashi's Foundation (ADR-0055).

In short, the pages say: a data object wraps a buffer of bytes without type; creation copies the
bytes unless a member named "no copy" is used, and a mutable data object copies even then; which
members raise on a range outside the bytes; that searching answers `{NSNotFound, 0}` for a miss
and for an empty needle; that two data objects are equal when length and bytes agree; that the
description is a hexadecimal rendering; how the Base64 line options combine; that an atomic
write goes through an auxiliary file; that a failed read or write answers `nil`, `false` or
throws, by the form used; that the length of a mutable data object can be set and that new bytes
are zero; how the replacing members grow and shrink it. A date object is an immutable number of
seconds from 00:00:00 UTC on 1 January 2001; comparison and equality are exact to the fraction;
`earlierDate` and `laterDate` answer the receiver on a tie; `description(with:)` with no locale
gives year-month-day, time and a zone offset. The overlay's open source shows how the two value
types bridge. No source gives the exact text of `NSData.description`, the value of any `hash`,
the raw values of the option constants, the error of a failed read or write, what the members do
at the edges no exception is stated for (an empty range at the end, a `nil` pointer with length
0, a negative length), whether a copy is the same object, how `NSDate.description` renders the
zone, fractions and far years, the two distant dates' values, or what a date of a non-finite
interval does.

## Sources

Fetched 2026-12-07, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guide was read as the HTML
pages named; the open source was read as the files named, at the tag named. The exact URL of
each symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [ND] | https://developer.apple.com/documentation/foundation/nsdata (overview: a static byte buffer, the size limit, bridging to `Data`, atomic writes and their caution for public directories; lists of members and conformances) |
| [NDm] | the member pages under [ND] that `api-docs` lists for `NSData`: `init(bytes:length:)`, `init(bytesnocopy:length:)`, `init(bytesnocopy:length:deallocator:)`, `init(bytesnocopy:length:freewhendone:)`, `init(data:)`, `init(contentsoffile:)`, `init(contentsoffile:options:)`, `init(contentsof:)`, `init(contentsof:options:)`, `init(contentsofurl:)-5gfaw`, `init(contentsofurl:)-8xwu9`, `init(contentsofurl:options:)-2ansm`, `init(contentsofurl:options:)-39obs`, `init(contentsofmappedfile:)`, `datawithcontentsofmappedfile(_:)`, `init(base64encoded:options:)-3ksry`, `init(base64encoded:options:)-4t5yq`, `init(base64encodedstring:options:)`, `init(base64encodeddata:options:)`, `init(base64encoding:)`, `init(coder:)`, `length`, `bytes`, `getbytes(_:)`, `getbytes(_:length:)`, `getbytes(_:range:)`, `enumeratebytes(_:)`, `subdata(with:)`, `range(of:options:in:)`, `isequal(to:)`, `description`, `write(tofile:atomically:)`, `write(tofile:options:)`, `write(to:atomically:)`, `write(to:options:)`, `base64encodedstring(options:)`, `base64encodeddata(options:)`, `base64encoding()`, and the list page `nsdata-implementations` |
| [RO] | https://developer.apple.com/documentation/foundation/nsdata/readingoptions and its pages `mappedifsafe`, `uncached`, `alwaysmapped`, `datareadingmapped`, `mappedread`, `uncachedread`, `init(rawvalue:)` |
| [WO] | https://developer.apple.com/documentation/foundation/nsdata/writingoptions and its pages `atomic`, `withoutoverwriting`, `nofileprotection`, `completefileprotection`, `completefileprotectionunlessopen`, `completefileprotectionuntilfirstuserauthentication`, `completefileprotectionwhenuserinactive`, `fileprotectionmask`, `atomicwrite`, `init(rawvalue:)` |
| [SO] | https://developer.apple.com/documentation/foundation/nsdata/searchoptions and its pages `backwards`, `anchored`, `init(rawvalue:)` |
| [BE] | https://developer.apple.com/documentation/foundation/nsdata/base64encodingoptions and its pages `linelength64characters`, `linelength76characters`, `endlinewithcarriagereturn`, `endlinewithlinefeed`, `base64urlalphabet`, `omitpaddingcharacter`, `init(rawvalue:)` |
| [BD] | https://developer.apple.com/documentation/foundation/nsdata/base64decodingoptions and its pages `ignoreunknowncharacters`, `init(rawvalue:)` |
| [NM] | https://developer.apple.com/documentation/foundation/nsmutabledata (overview: a dynamic byte buffer, which inherited initializers copy; lists of members and conformances) |
| [NMm] | the member pages under [NM]: `init(capacity:)`, `init(length:)`, `length`, `mutablebytes`, `append(_:length:)`, `append(_:)`, `increaselength(by:)`, `replacebytes(in:withbytes:)`, `replacebytes(in:withbytes:length:)`, `resetbytes(in:)`, `setdata(_:)` |
| [NT] | https://developer.apple.com/documentation/foundation/nsdate (overview: a point in time independent of calendar and zone, the reference date, subclassing notes; lists of members and conformances) |
| [NTm] | the member pages under [NT]: `init()`, `init(timeintervalsincereferencedate:)`, `init(timeintervalsince1970:)`, `init(timeintervalsincenow:)`, `init(timeinterval:since:)`, `init(timeinterval:sincedate:)-758u9` and `-7wnfb`, `init(coder:)`, `timeintervalsincereferencedate-swift.property`, `timeintervalsincereferencedate-swift.type.property`, `timeintervalsince1970`, `timeintervalsincenow`, `timeintervalsince(_:)`, `addingtimeinterval(_:)`, `compare(_:)`, `isequal(to:)`, `earlierdate(_:)`, `laterdate(_:)`, `distantfuture`, `distantpast`, `now`, `description`, `description(with:)`, `customplaygroundquicklook`, `addtimeinterval(_:)`, `init(string:)`, `date(with:)`, `date(withnaturallanguagestring:)`, `date(withnaturallanguagestring:locale:)`, `date(withcalendarformat:timezone:)`, `description(withcalendarformat:timezone:locale:)`, and the list page `nsdate-implementations` |
| [T70] | https://developer.apple.com/documentation/foundation/nstimeintervalsince1970 |
| [OE] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:) |
| [OH] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/hash |
| [WFT] | https://developer.apple.com/documentation/swift/working-with-foundation-types (bridged value types have the functionality of their reference types; casting with `as`) |
| [RC] | https://developer.apple.com/documentation/foundation/referenceconvertible |
| [G-DO] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/BinaryData/Concepts/DataObjects.html (archived "Binary Data Programming Guide", "Data Objects") |
| [G-WB] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/BinaryData/Tasks/WorkingBinaryData.html ("Working With Binary Data": creating, accessing and comparing, copying, saving) |
| [G-WM] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/BinaryData/Tasks/WorkingMutableData.html ("Working With Mutable Binary Data": the primitive methods, appending, replacing) |
| [OSS-D] | https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/Data.swift (Apple's Swift overlay of Foundation, the last tag that holds it: the bridging conformance of `Data`, the representations of a `Data`, `init(referencing:)`, the custom `AnyHashable` form of `NSData`) |
| [OSS-DP] | https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/NSData+DataProtocol.swift (`NSData` as a `DataProtocol`: `startIndex`, `endIndex`, the byte subscript, `regions`) |
| [OSS-T] | https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/Date.swift (the bridging conformance of `Date`, the custom `AnyHashable` form of `NSDate`) |
| [OSS-NT] | https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/NSDate.swift (`customPlaygroundQuickLook`) |

The guide [G-*] was last updated in 2013 and written for Objective-C; it names the methods by
their selectors (`dataWithBytes:length:` is `init(bytes:length:)`, `subdataWithRange:` is
`subdata(with:)`, `isEqualToData:` is `isEqual(to:)`, `setLength:` is the setter of `length`,
`replaceBytesInRange:withBytes:` is `replaceBytes(in:withBytes:)`). Its statements about release
describe memory management and are not taken as behavior. The open source [OSS-*] is of Swift
5.4; what the installed overlay does today may differ, so every statement that rests on it alone
is also an item under "Unspecified" until a golden confirms it.

## Scope

### The declarations

The inventory covers 215 entries, including 25 shared with other areas. The entries of the three classes themselves were added earlier by
`Foundation/Data` (`NSData`, `NSMutableData`) and `Foundation/Date` (`NSDate`) by type only;
this unit removes their flag `"membersTranscribed": false` now that their members are entries,
and leaves their area and compile probes as they are (as `Foundation/NSCoding` did for the two
protocols).

- `NSData` [ND], 42 members.
  - 20 initializers and one class method: `init(bytes:length:)`, `init(bytesNoCopy:length:)`,
    `init(bytesNoCopy:length:deallocator:)`, `init(bytesNoCopy:length:freeWhenDone:)`,
    `init(data:)`; `init(contentsOfFile:)`, `init(contentsOfFile:options:)`,
    `init(contentsOf:)`, `init(contentsOf:options:)`; `init(contentsOfURL:)` (two pages: one
    declaration with `convenience`, one without) and `init(contentsOfURL:options:)` (two, the
    same way), which only the list page "NSData Implementations" names; the deprecated
    `init(contentsOfMappedFile:)` and `dataWithContentsOfMappedFile(_:)`;
    `init(base64Encoded:options:)` (two: one taking a `String`, one a `Data`),
    `init(base64EncodedString:options:)`, `init(base64EncodedData:options:)`, the deprecated
    `init(base64Encoding:)`; `init(coder:)`.
  - `length`, `bytes`; the deprecated `getBytes(_:)`, `getBytes(_:length:)`,
    `getBytes(_:range:)`, `enumerateBytes(_:)`; `subdata(with:)`, `range(of:options:in:)`;
    `isEqual(to:)`; `description`; `write(toFile:atomically:)`, `write(toFile:options:)`,
    `write(to:atomically:)`, `write(to:options:)`; `base64EncodedString(options:)`,
    `base64EncodedData(options:)`, the deprecated `base64Encoding()`.
  - `startIndex`, `endIndex`, `subscript(_:)` and `regions`, recorded as requirements of
    `Collection` and `DataProtocol` with the URL of [OSS-DP]: they have no page under [ND], and
    the open source gives their declarations and bodies whole (R6).
  - 15 conformances: `BidirectionalCollection`, `CVarArg`, `Collection`,
    `CustomDebugStringConvertible`, `CustomStringConvertible`, `DataProtocol`, `Equatable`,
    `Hashable`, `NSCoding`, `NSCopying`, `NSMutableCopying`, `NSObjectProtocol`,
    `NSSecureCoding`, `RandomAccessCollection`, `Sequence`.
- The five option sets, each of kind `struct`, with its constants, `init(rawValue:)` and the 8
  conformances `BitwiseCopyable`, `Equatable`, `ExpressibleByArrayLiteral`, `OptionSet`,
  `RawRepresentable`, `Sendable`, `SendableMetatype`, `SetAlgebra`:
  - `NSData.ReadingOptions` [RO]: `mappedIfSafe`, `uncached`, `alwaysMapped`, and the
    deprecated names `dataReadingMapped`, `mappedRead`, `uncachedRead`.
  - `NSData.WritingOptions` [WO]: `atomic`, `withoutOverwriting`, `noFileProtection`,
    `completeFileProtection`, `completeFileProtectionUnlessOpen`,
    `completeFileProtectionUntilFirstUserAuthentication`,
    `completeFileProtectionWhenUserInactive`, `fileProtectionMask`, and the deprecated
    `atomicWrite`.
  - `NSData.SearchOptions` [SO]: `backwards`, `anchored`.
  - `NSData.Base64EncodingOptions` [BE]: `lineLength64Characters`, `lineLength76Characters`,
    `endLineWithCarriageReturn`, `endLineWithLineFeed`.
  - `NSData.Base64DecodingOptions` [BD]: `ignoreUnknownCharacters`.
- `NSMutableData` [NM], 11 members: `init(capacity:)`, `init(length:)`; `length` with a setter;
  `mutableBytes`; `append(_:length:)`, `append(_:)`, `increaseLength(by:)`;
  `replaceBytes(in:withBytes:)`, `replaceBytes(in:withBytes:length:)`, `resetBytes(in:)`,
  `setData(_:)`; and 17 conformances: the 15 of `NSData`, `Sendable` and `SendableMetatype`,
  which [NM] lists and [ND] does not.
- `NSDate` [NT], 30 members: `init()`, `init(timeIntervalSinceReferenceDate:)`,
  `init(timeIntervalSince1970:)`, `init(timeIntervalSinceNow:)`, `init(timeInterval:since:)`,
  `init(timeInterval:sinceDate:)` (two pages with one declaration, which only the list page
  "NSDate Implementations" names; one entry), `init(coder:)`; `timeIntervalSinceReferenceDate`
  (two: the instance property and the class property), `timeIntervalSince1970`,
  `timeIntervalSinceNow`, `timeIntervalSince(_:)`, `addingTimeInterval(_:)`; `compare(_:)`,
  `isEqual(to:)`, `earlierDate(_:)`, `laterDate(_:)`; the class properties `distantFuture`,
  `distantPast`, `now`; `description`, `description(with:)`; the deprecated
  `customPlaygroundQuickLook`; the seven deprecated legacy members `addTimeInterval(_:)`,
  `init(string:)`, `date(with:)`, `date(withNaturalLanguageString:)`,
  `date(withNaturalLanguageString:locale:)`, `date(withCalendarFormat:timeZone:)`,
  `description(withCalendarFormat:timeZone:locale:)`; and 11 conformances: `CVarArg`,
  `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
  `NSCoding`, `NSCopying`, `NSObjectProtocol`, `NSSecureCoding`, `Sendable`,
  `SendableMetatype`.
- `NSTimeIntervalSince1970`, kind `property` [T70] (a global, as `NSNotFound` is recorded).
- `NSTemporaryDirectory()`, a global function returning `String`
  ([Apple reference](https://developer.apple.com/documentation/foundation/nstemporarydirectory())).
- 16 entries of the bridges, from the open source alone, without a compile probe and with an
  empty availability, as the earlier bridges are recorded (`Foundation/Bridge`,
  `Foundation/NSNumber`): for `Data` [OSS-D] and for `Date` [OSS-T] the conformance to
  `_ObjectiveCBridgeable`, `_ObjectiveCType`, `_bridgeToObjectiveC()`,
  `_forceBridgeFromObjectiveC(_:result:)`, `_conditionallyBridgeFromObjectiveC(_:result:)`,
  `_unconditionallyBridgeFromObjectiveC(_:)`; for `NSData` and `NSDate` the conformance to
  `_HasCustomAnyHashableRepresentation` and `_toCustomAnyHashable()`. They are what the
  compiler calls for `as`; no probe calls one by name (PROMPT.md §2.3a). `_ObjectiveCType` is
  not written out in either file; it is the type the compiler infers from
  `_bridgeToObjectiveC()`.

Of the 190 entries assigned to `Foundation/ValueClasses` in `api-docs/Foundation.json`,
170 name a compile probe. The other 20 cover 16 refused spellings and four bridge entries.

### Decisions taken from the pages

- Availability and deprecation are as each page gives them. iOS 2.0 for the classes and most
  members; 4.0 for `range(of:options:in:)`, `SearchOptions`, and three protection constants;
  5.0 for `alwaysMapped` and two protection constants; 6.0 for `withoutOverwriting`; 7.0 for
  `enumerateBytes(_:)`, the deallocator initializer and the Base64 members and option sets
  (the two deprecated Base64 members: 4.0, deprecated in 7.0); 13.0 for `NSDate.now`; 17.0 for
  `completeFileProtectionWhenUserInactive`. The deprecated option names carry the page's
  "deprecated in 27.3". The seven legacy members of `NSDate` and the two mapped-file members
  are deprecated since 8.0 (`addTimeInterval(_:)` since 4.0) and their pages list no macOS,
  tvOS or watchOS for some; the entries hold the platforms the pages list, except those the
  oracle's build refused, which carry `null` for every platform ("What the oracle's build
  refused").
- The declarations are the Swift declarations of the pages. Several take or return the value
  type where the class would be expected: `init(data:)`, `isEqual(to:)`, `append(_:)`,
  `setData(_:)` and `range(of:options:in:)` take a `Data`; `subdata(with:)` and
  `base64EncodedData(options:)` return one; `compare(_:)`, `isEqual(to:)`,
  `timeIntervalSince(_:)`, `earlierDate(_:)`, `laterDate(_:)` and `init(timeInterval:since:)`
  take a `Date`; `earlierDate(_:)`, `laterDate(_:)`, `distantFuture`, `distantPast` and `now`
  return one. `addingTimeInterval(_:)` returns `Self`. `bytes` is a non-optional
  `UnsafeRawPointer` although its page speaks of `nil` for an empty object (K10).
- `isEqual(_:)`, `hash`, `copy()`, `mutableCopy()`, `copy(with:)`, `mutableCopy(with:)`,
  `encode(with:)` and `supportsSecureCoding` get no entry here: they are the members of
  `NSObject`, `NSObjectProtocol`, `NSCopying`, `NSMutableCopying`, `NSCoding` and
  `NSSecureCoding` (`Foundation/Root`, `Foundation/NSCoding`), which the classes override or
  satisfy. Their behavior on these classes is specified here (groups Q, H, R).
- Not in `api-docs`: `Copyable` and `Escapable`, which [ND] and [NT] list; the compiler derives
  them. The seven `SetAlgebra` members the page [WO] lists with the parameter type
  `Data.WritingOptions` (`contains(_:)`, `insert(_:)`, ...) are the protocol's own members and
  get no entry, as for the other option sets of the module.
- Not used: `base64URLAlphabet` and `omitPaddingCharacter` of `Base64EncodingOptions`, whose
  pages give iOS 26.4; `Foundation/Data` left them out for the same reason and no entry is
  added.

### Not in this area

- `compressed(using:)`, `decompressed(using:)`, `NSMutableData.compress(using:)`,
  `decompress(using:)`, `NSData.CompressionAlgorithm` and the four compression error constants
  ([ND], [NM]): they need four codecs and a decision on each (PROMPT.md §2.2); they are not
  transcribed and belong to an area of their own. `docs/known-gaps.md` names them.
- `init(SRAbsoluteTime:)` and `srAbsoluteTime` of `NSDate` (SensorKit), the conformances to
  `CKRecordValue` and `CKRecordValueProtocol` (CloudKit), `NSPurgeableData`, and the
  notification `NSSystemClockDidChange`.
- `Data` and `Date` themselves (`Foundation/Data`, `Foundation/Date`), `Data(referencing:)`
  among them; `NSURL` (`Foundation/NSURL`); `NSCalendarDate`, which one deprecated member
  returns and no entry declares; toll-free bridging with `CFData` and `CFDate`.
- The property-list and archive formats: this area observes only that the classes archive and
  come back (group R); the formats are `Foundation/NSCoding` and `Foundation/PropertyList`.

### Entries shared with Foundation/Data and Foundation/Date (to be settled)

While this unit was open, `Foundation/Data` and `Foundation/Date` landed entries for 25 of the
symbols this unit had added. On rebasing, `api-docs/Foundation.json` keeps their entries as they
are on `main`. The differences are recorded here for review:

- Area and compile probe. `main` gives these entries the area of `Foundation/Data` or
  `Foundation/Date` and, where it names one, that area's compile probe; this unit had given
  `"area": "Foundation/ValueClasses"` and the compile probe in parentheses (under
  `Foundation/ValueClasses/`): `NSData.init(bytes:length:)` (`compile_NSData_init_bytes_length`),
  `NSData.length` (`compile_NSData_length`), `NSData.bytes` (`compile_NSData_bytes`),
  `NSData:NSCopying` (`compile_NSData_conforms_nscopying`), `NSData:NSMutableCopying`
  (`compile_NSData_conforms_nsmutablecopying`), `NSData.ReadingOptions`,
  `NSData.WritingOptions`, `NSData.SearchOptions`, `NSData.Base64EncodingOptions`,
  `NSData.Base64DecodingOptions` (`compile_NSData_<name>` each), `NSMutableData.append(_:length:)`
  (`compile_NSMutableData_append_length`), `NSMutableData.replaceBytes(in:withBytes:)`
  (`compile_NSMutableData_replaceBytes_in_withBytes`), `NSDate:NSCopying`
  (`compile_NSDate_conforms_nscopying`); and, with no compile probe, the five `Data` bridging
  entries (`Data:_ObjectiveCBridgeable`, `_bridgeToObjectiveC()`,
  `_forceBridgeFromObjectiveC(_:result:)`, `_conditionallyBridgeFromObjectiveC(_:result:)`,
  `_unconditionallyBridgeFromObjectiveC(_:)`), the five `Date` bridging entries of the same
  names, `NSData:_HasCustomAnyHashableRepresentation` and `NSData._toCustomAnyHashable()`. The
  probes named here stay in the tree; api-docs no longer names them.
- The five option sets: `main` marks them `"membersTranscribed": false`; this unit had no flag.
- The source of the five `Date` bridging entries: `main` cites
  https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/Date.swift ;
  this unit cited
  https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/Date.swift .

The removal of `"membersTranscribed": false` from `NSData`, `NSMutableData` and `NSDate`
(above) is kept: `main` had not changed those three entries.

## Documented behavior

### Data objects

- D1. A data object wraps a buffer of bytes and gives it object behavior; it knows nothing of
  what the bytes mean and swaps no byte order. `NSData` is immutable, `NSMutableData` can be
  changed after creation. The possible size is bounded only by a theoretical limit of about
  8 exabytes [ND], [NM], [G-DO].
- D2. The two classes are abstract faces of a class cluster: an object is an instance of a
  private subclass [G-WB]. `bytes` and `length` are the primitives of `NSData`, `mutableBytes`
  and the setter of `length` those of `NSMutableData`; the other members rest on them [G-WB],
  [G-WM].

### Creating

- D3. `init(bytes:length:)` copies `length` bytes from the buffer; the object owns the copy and
  the caller keeps the original [NDm], [G-WB]. The pointer is optional in the declaration; no
  page says what `nil` means.
- D4. `init(bytesNoCopy:length:)` does not copy; the object takes the buffer, which must come
  from `malloc`, and frees it when it is deallocated. `init(bytesNoCopy:length:freeWhenDone:)`
  does the same when the flag is true and neither copies nor frees when it is false.
  `init(bytesNoCopy:length:deallocator:)` calls the given block with the buffer and its length
  when the object is deallocated; the block's default is `nil`. `length` must not exceed the
  buffer [NDm], [G-WB].
- D5. On `NSMutableData` the three no-copy initializers copy the bytes at once and then free
  the buffer [NM], [G-WB].
- D6. `init(data:)` makes an object with the contents of the given `Data` [NDm].
- D7. `NSMutableData(capacity:)` answers an object of length 0 that can hold that many bytes;
  the capacity is a hint, memory is taken as needed and later growth is not limited by it; a
  capacity above four memory pages may be rounded up to a page. `NSMutableData(length:)`
  answers an object of that many zero bytes. Both are failable [NMm].

### Reading

- D8. `length` is the number of bytes [NDm].
- D9. `bytes` points to the contents; the pointer stays valid until the object is deallocated,
  and for a mutable object also only until it is changed. For an object of length 0 the page
  says the property is `nil` [NDm] (the Swift type has no `nil`: K10).
- D10. `getBytes(_:length:)` copies from the start as many bytes as the smaller of its argument
  and `length`. `getBytes(_:range:)` copies the bytes of the range and raises a range exception
  when the range is not inside the bytes. The deprecated `getBytes(_:)` copies all bytes
  [NDm].
- D11. `enumerateBytes(_:)` calls the block once for each contiguous region, with a pointer to
  the region, the region's range in the data, and a stop flag the block may set to end the
  enumeration; an object whose bytes are contiguous gets one call [NDm].
- D12. `subdata(with:)` answers the bytes of the range as a `Data` and raises a range exception
  when the range is not inside the bytes [NDm].
- D13. `range(of:options:in:)` answers the range of the first occurrence of the given bytes
  inside the search range, or of the last with `.backwards`; with `.anchored` only an
  occurrence at the start of the search range counts (at its end with `.backwards` too). It
  answers `{NSNotFound, 0}` when nothing is found and when the needle is empty, and raises a
  range exception when the search range is not inside the bytes. The page's sentence on what
  the answered location is relative to can be read two ways (G9) [NDm], [SO].
- D14. `description` is a string with a hexadecimal rendering of the contents "in a property
  list format"; the page gives no example [NDm].
- D15. As a `DataProtocol` an `NSData` has `startIndex` 0 and `endIndex` `length`; its
  subscript answers the byte at a position by enumerating the regions; `regions` holds one
  `Data` per region of `enumerateBytes(_:)`, each without a copy [OSS-DP].

### Equality, hashing, copying

- D16. `isEqual(to:)` is true when both hold the same number of bytes and each position holds
  the same byte [NDm], [G-WB].
- D17. `isEqual(_:)` answers false for `nil`; objects that are equal must have equal `hash`
  values; the hash of a mutable object must not change while it is in a collection, which for
  an object hashed by its contents means it must not be changed there [OE], [OH].
- D18. Both classes adopt `NSCopying` and `NSMutableCopying`: `copy()` gives a read-only
  object, `mutableCopy()` a mutable one, from either class [G-WB].

### Changing a mutable data object

- D19. The setter of `length` extends or truncates; bytes added by extending are zero. Any
  change of length makes earlier `bytes` and `mutableBytes` pointers invalid.
  `increaseLength(by:)` adds that many zero bytes [NMm], [G-WM].
- D20. `mutableBytes` points to the object's own bytes and may be written through when the
  length is not 0; for length 0 the pointer may or may not be null and may differ between
  releases [NMm].
- D21. `append(_:length:)` appends that many bytes from the buffer, `append(_:)` the contents
  of a `Data` [NMm], [G-WM].
- D22. `replaceBytes(in:withBytes:)` overwrites the range with bytes from the buffer (as many
  as the range is long); it raises a range exception when the location of the range is not
  inside the bytes and grows the object when the new bytes need it [NMm].
- D23. `replaceBytes(in:withBytes:length:)` replaces the range with `length` bytes; when the
  two lengths differ the object is resized and the bytes after the range move. A `nil` buffer
  with length 0 deletes the range; an empty range with a positive length inserts [NMm].
- D24. `resetBytes(in:)` sets the bytes of the range to zero; it raises a range exception when
  the location is not inside the bytes and grows the object when needed [NMm].
- D25. `setData(_:)` replaces the whole contents with those of the given `Data` [NMm].

### Base64

- D26. `base64EncodedString(options:)` and `base64EncodedData(options:)` (the same text as
  UTF-8 bytes) insert no line ending by default. With `lineLength64Characters` or
  `lineLength76Characters` a line ending follows each line of that length; it is carriage
  return plus line feed unless the options name one: `endLineWithCarriageReturn`,
  `endLineWithLineFeed`, or both [NDm], [BE]. The oracle makes an exception for text that
  fills exactly one line. Neither `e3_exact_line_64` nor `e3_exact_line_76` has a trailing
  line ending (E3).
- D27. The decoding initializers answer `nil` when the input cannot be decoded. By default a
  character outside the alphabet, a line break included, makes the input undecodable;
  `ignoreUnknownCharacters` skips such characters [NDm], [BD].
- D28. The deprecated `base64Encoding()` equals `base64EncodedString(options:)` without
  options; the deprecated `init(base64Encoding:)` decodes as
  `init(base64EncodedString:options:)` does but ignores unknown characters [NDm].

### Files

- D29. `write(toFile:atomically:)` and `write(to:atomically:)` write the bytes and answer
  whether they succeeded. With the flag true the bytes go to an auxiliary file first, which is
  renamed to the destination only if the write succeeded, so the destination holds either all
  the bytes or what it held before. Only file URLs are supported, and the URL form then equals
  the path form. A tilde in a path is not expanded [ND], [NDm].
- D30. `write(toFile:options:)` and `write(to:options:)` do the same and throw on failure;
  `.atomic` equals the true flag; `.withoutOverwriting` makes the write fail with an error
  when the destination exists and cannot be combined with `.atomic`; the file-protection
  constants choose when the file is readable on a locked device, and `fileProtectionMask` is
  the mask the system uses to read those constants out of a set [NDm], [WO].
- D31. `init(contentsOfFile:)` and `init(contentsOf:)` answer `nil` when the file cannot be
  read (a malformed URL or a missing file among the reasons); the forms with `options` throw
  instead; the path form without options equals the form with empty options. The path is
  absolute [NDm], [G-WB].
- D32. `.mappedIfSafe` and `.alwaysMapped` are hints to map the file (the second wins when
  both are given), `.uncached` a hint to keep the file out of the file-system cache;
  `dataReadingMapped` is the old name of `mappedIfSafe`, `mappedRead` of `dataReadingMapped`,
  `uncachedRead` of `uncached` [RO].
- D33. The deprecated `init(contentsOfMappedFile:)` and `dataWithContentsOfMappedFile(_:)` read
  a file by mapping it; the class method answers `nil` when no object could be made [NDm].

### Date objects

- D34. A date object is immutable and holds one point in time as an interval in seconds from
  the absolute reference date, 00:00:00 UTC on 1 January 2001, independent of calendar and
  time zone [NT].
- D35. `init(timeIntervalSinceReferenceDate:)` is a designated initializer and makes the date
  that many seconds from the reference date, earlier for a negative number. The instance
  property `timeIntervalSinceReferenceDate` is that interval and the primitive a subclass
  overrides. `init()` is the other designated initializer and makes the current time [NTm].
- D36. `init(timeIntervalSince1970:)` counts from 00:00:00 UTC on 1 January 1970, and
  `timeIntervalSince1970` is the interval from then; `NSTimeIntervalSince1970` is the number of
  seconds between the two reference dates [NTm], [T70]. (By the calendar that is 11,323 days,
  978,307,200 seconds; the page does not print the number: T3.)
- D37. `init(timeInterval:since:)` makes the date that many seconds after the given one;
  `init(timeIntervalSinceNow:)` that many after the current time;
  `addingTimeInterval(_:)` answers a new date that many seconds after the receiver, whose
  representation may differ from the receiver's [NTm].
- D38. `timeIntervalSince(_:)` is the receiver's time minus the argument's, negative when the
  receiver is earlier; `timeIntervalSinceNow` is the same against the current time. The class
  property `timeIntervalSinceReferenceDate` is the current time as an interval; `now` equals
  `NSDate()` and does not change after it is read [NTm].
- D39. `compare(_:)` answers `.orderedSame` when the two are exactly equal,
  `.orderedDescending` when the receiver is later, `.orderedAscending` when it is earlier, and
  sees differences below a second. `isEqual(to:)` is true only for exactly equal dates
  [NTm].
- D40. `earlierDate(_:)` and `laterDate(_:)` answer the earlier and the later of the two,
  decided with `timeIntervalSince(_:)`, and the receiver when both are the same time [NTm].
- D41. `distantFuture` and `distantPast` are dates centuries away, meant as "never" and "long
  ago" [NTm].
- D42. `description` is a text for debugging. `description(with:)` with `nil` formats as
  `description` does, and its page gives that format as year-month-day, a space, the time as
  hours:minutes:seconds, a space and the zone offset from UTC as a sign and four digits; with
  an `NSLocale` it formats for that locale [NTm].
- D43. The legacy members: `init(string:)` and `date(with:)` read the format of D42, all fields
  required, the offset with its sign; `description(withCalendarFormat:timeZone:locale:)`
  formats with conversion specifiers, a `nil` format meaning the format of D42 and a `nil`
  zone the default zone; `date(withCalendarFormat:timeZone:)` answers an `NSCalendarDate`; the
  two natural-language members read colloquial English phrases with the user's defaults and
  are discouraged; `addTimeInterval(_:)` is the old `addingTimeInterval(_:)` [NTm]. None of
  these seven builds for iOS ("What the oracle's build refused"), so this statement has no
  observable part.
- D44. `customPlaygroundQuickLook` is the `.text` case holding the date formatted by a
  `DateFormatter` of medium date style and short time style [OSS-NT]. Implemented in
  `ThirdParty/swift-overlay/Sources/Foundation/NSDateQuickLook.swift`, adapted from that file.
- D45. A subclass must override the instance property `timeIntervalSinceReferenceDate` and
  `init(timeIntervalSinceReferenceDate:)`, in terms of the absolute reference date, and the
  copying and coding protocols; comparisons with other dates then work [NT]. The oracle's run
  showed that NSDate's own `init(timeIntervalSinceReferenceDate:)` is abstract: an override
  that forwards to it ends the process ("Ended the process", T13), so a subclass's
  initializers end in `NSDate.init()`. A subclass of that form is made, and the members of
  T13 then follow its overridden property (the `t13_subclass_` goldens).

### Bridging

- D46. `Data` bridges to `NSData` and `NSMutableData`, `Date` to `NSDate`; a value and its
  reference type have the same functionality and are cast into each other with `as`
  [ND], [NM], [NT], [WFT], [RC].
- D47. `Data` to `NSData` [OSS-D]: an empty value gives `NSData()`; a value whose bytes the
  value holds inline (up to 14 bytes on a 64-bit host in that source) gives a new object with
  a copy of the bytes; a larger value gives an object of a private subclass that shares the
  value's storage, whose `copy()` is itself and whose `mutableCopy()` is a new
  `NSMutableData` with a copy of the bytes.
- D48. `NSData` to `Data` [OSS-D]: the three bridging functions all answer
  `Data(referencing:)` of the object, which for length 0 is the empty value and otherwise
  wraps `copy()` of the object, so a later change of a mutable source is not seen; the
  conditional cast never fails; a `nil` reference bridged unconditionally is the empty value.
- D49. `Date` to `NSDate` makes `NSDate(timeIntervalSinceReferenceDate:)` of the value's
  interval; `NSDate` to `Date` makes the value from the object's
  `timeIntervalSinceReferenceDate`, never fails, and so works for a subclass too [OSS-T].
- D50. In an `AnyHashable` an `NSData` stands as the `Data` it bridges to and an `NSDate` as
  the `Date` it bridges to [OSS-D], [OSS-T].

### Temporary directory

- D51. [NSTemporaryDirectory()](https://developer.apple.com/documentation/foundation/nstemporarydirectory())
  gives the path of the current user's temporary directory. The file probes use this path
  as the parent of their own directories (K12, F1).

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- **Record Swift values only.** `Bool`, `Int`, `String`, `Double`, and arrays and string-keyed
  dictionaries of them. Bytes are recorded as an array of `Int` (0 to 255) read with
  `getBytes(_:length:)` into a buffer the probe owns, or from the `Data` a member answers;
  never a pointer, an address, an `NSData`, a `Data` or an `NSDate` handed to the recorder. A
  `Double` is rounded to 6 decimals by the recorder (R22), so an interval whose exact value is
  the question is also recorded as a `Bool` (`ti == expected`), and a non-finite one as
  `isNaN` and `isInfinite`.
- **The usual data.** "The bytes 1 to n" is an `NSData` made with `init(bytes:length:)` from
  a Swift `[UInt8]` inside `withUnsafeBytes`; a mutable one is `NSMutableData` made the same
  way. Items of group B say which objects come from `as` instead.
- **`NSNotFound`** is recorded as the `Bool` `location == NSNotFound`, never as the number.
- **Hash values** are recorded as equalities between two hashes or against a value the item
  names, never as numbers.
- **Identity** is observed with `===` on two objects that are both alive; every object whose
  identity matters is kept in a constant to the end of the probe (R67). Identity is asked only
  of data objects, never of `NSDate` objects (N7).
- **Class and mutability** are recorded through `is NSMutableData`, and, because a class
  cluster may answer that for an object that cannot be changed, also through independence:
  the bytes of one object after the other was changed.
- **Deallocators.** The flag a deallocator block sets lives in an object the probe holds; the
  data object is made and released inside an `autoreleasepool` the probe drains, and the flag
  is read after it (R67). A buffer handed to a no-copy initializer comes from `malloc`.
- **Files.** A probe makes a directory of its own under `NSTemporaryDirectory()`, named by a
  constant of the probe, removes it first if it is there and again at the end, and names files
  inside it. No path, URL or error text is recorded: a path is absolute and differs by host
  (R20). An error is recorded as `(error as NSError).domain`, `.code`, and for
  `userInfo[NSUnderlyingErrorKey]` the same two; a directory listing as the sorted names.
- **Time.** No probe records the current time. The members that read the clock are recorded
  only as a `Bool` relation with a wide margin (T11). A description is recorded only after the
  probe has set `NSTimeZone.default` to a named zone that is not UTC and has no daylight time
  (`Asia/Tokyo`), and it restores the earlier value before it ends (R20).
- **May end the process.** Items so marked can raise an Objective-C exception, which Swift
  cannot catch, or trap. Each such call is alone in its probe, made after every other value of
  its case has been recorded, and handled by R64 if it ends the process. The calls the pages
  say raise are not made at all (N1).
- **Building on Linux.** The baseline used the toolchain's Foundation. The listed area builds
  against the Nashi target, including the global function in K12.
- An item is a group for reference, not one behavior. Each case an item lists (one input, one
  member on one kind of receiver) is a behavior with an answer of its own (R19).

## What the oracle's build refused

The oracle's first build of this area (PROMPT.md §7.2 step 1) refused these spellings, each alone in
its compile probe or in a probe that called it. Each is a fact of the compiler, not of the pages,
and the compiler decides what source can use (PROMPT.md §7.5). The probes that held them were
removed, and no probe calls them. Each entry named below carries `null` availability for every
platform, `"deprecated": false`, and no compile probe, the form `Foundation/NSArray` and
`Foundation/NSDictionary` use for their like, unless it is said to be removed.

- Renamed in Swift, the old spelling unavailable: `NSData(contentsOfURL:)` (both entries) and
  `NSData(contentsOfURL:options:)` (both entries), refused with the new names
  `init(contentsOf:)` and `init(contentsOf:options:)`, on `NSData` and on `NSMutableData`
  alike; `NSData(base64EncodedString:options:)` and `NSData(base64EncodedData:options:)`,
  refused with the new name `init(base64Encoded:options:)`; `NSDate(timeInterval:sinceDate:)`,
  refused with the new name `init(timeInterval:since:)`. Each new name has an entry and probes
  of its own (F, E5, T4).
- Unavailable in iOS: `base64Encoding()` and `init(base64Encoding:)` of `NSData` (the
  diagnostic names `base64EncodedString(options:)` and `init(base64Encoded:options:)` as the
  replacements), and `addTimeInterval(_:)` of `NSDate` (the diagnostic names
  `addingTimeInterval(_:)`).
- Not declared at all for the iOS build: `NSDate(string:)`, `NSDate.date(with:)`,
  `NSDate.date(withNaturalLanguageString:)`, `NSDate.date(withNaturalLanguageString:locale:)`,
  `date(withCalendarFormat:timeZone:)` and `description(withCalendarFormat:timeZone:locale:)`:
  each call is refused as passing arguments to a member that takes none, or as calling the
  `description` property, so no declaration of these names is visible to an iOS app.
- `NSMutableData` where `Sendable` is required: refused, the conformance of `NSData` to
  `Sendable` being unavailable and `NSMutableData` inheriting it, as for `NSMutableArray`. The
  entry `NSMutableData:Sendable` is removed; `NSMutableData:SendableMetatype`, `NSDate:Sendable`
  and `NSDate:SendableMetatype` keep their entries and compile probes, which built.

## Unspecified: confirm with a probe

### K: what the compiler decides

Each spelling below is alone in a compile probe, so that a refused one fails nothing else. The
oracle's build refused some; the entries are corrected from the diagnostics (R28) and the facts
are in "What the oracle's build refused".

- K1. `NSData(contentsOfURL:)` and `NSData(contentsOfURL:options:)`: the list page names them,
  twice each, without text. Open: they build, or only `init(contentsOf:)` and
  `init(contentsOf:options:)` do. (The like spelling of `NSArray` was refused by the oracle's
  build; a fact of that class.)
  Answer: none of the four builds ("What the oracle's build refused"); `init(contentsOf:)` and
  `init(contentsOf:options:)` build (their compile probes have goldens).
- K2. `NSData(base64EncodedString:options:)` and `NSData(base64EncodedData:options:)` beside
  the two `init(base64Encoded:options:)`: all four build, or only the two with the short
  label.
  Answer: only the two with the short label build ("What the oracle's build refused").
- K3. `NSDate(timeInterval:sinceDate:)` beside `init(timeInterval:since:)`.
  Answer: only `init(timeInterval:since:)` builds ("What the oracle's build refused").
- K4. `NSMutableData` as `Sendable`, and `NSDate` as `Sendable`: a function generic over
  `T: Sendable` takes the class without a diagnostic, or not. `NSData` is not listed as
  `Sendable`; no probe can show a missing conformance, so that side stays with the page.
  Answer: `NSMutableData` is refused as `Sendable` ("What the oracle's build refused");
  `NSDate` builds as `Sendable` (golden `compile_NSDate_conforms_sendable`).
- K5. The deprecated members each build with a warning or are refused: `getBytes(_:)`,
  `base64Encoding()`, `init(base64Encoding:)`, `init(contentsOfMappedFile:)`,
  `dataWithContentsOfMappedFile(_:)`, the three old names of `ReadingOptions`,
  `WritingOptions.atomicWrite`, `customPlaygroundQuickLook`, and the seven legacy members of
  `NSDate`. `date(withCalendarFormat:timeZone:)` is called without naming its result type.
  Answer: `base64Encoding()`, `init(base64Encoding:)`, `addTimeInterval(_:)` and the six other
  legacy members of `NSDate` (`init(string:)`, `date(with:)`, the two natural-language
  members, `date(withCalendarFormat:timeZone:)`, `description(withCalendarFormat:timeZone:locale:)`)
  are refused ("What the oracle's build refused"); every other member of the list builds, and
  its compile probe has a golden.
- K6. The requirement members of [OSS-DP]: `startIndex`, `endIndex`, the `Int` subscript
  answering a `UInt8`, and `regions` as `[Data]`, each on a value typed `NSData`.
- K7. The default arguments: `options:` may be left out of the two reading initializers, the
  two writing methods, the Base64 members and `range(of:in:)`; `deallocator:` may be left
  out, which then is the spelling of `init(bytesNoCopy:length:)` and must not be ambiguous.
- K8. The result types of "Decisions taken from the pages": `subdata(with:)` and
  `base64EncodedData(options:)` assign to a `Data`, `earlierDate(_:)`, `laterDate(_:)`,
  `distantFuture`, `distantPast`, `now` to a `Date`, `addingTimeInterval(_:)` on a subclass
  of the probe to that subclass, `dataWithContentsOfMappedFile(_:)` to an `Any?`.
- K9. The failable initializers: `NSMutableData(capacity:)` and `NSMutableData(length:)`
  assign to an optional and need unwrapping; `NSData(contentsOfFile:)` likewise;
  `NSData(bytes:length:)` and `NSData(data:)` do not.
- K10. `bytes` assigns to a non-optional `UnsafeRawPointer`, for an empty object too (the
  value of that pointer is N4).
- K11. `NSData` and `NSDate` values compare with `==` and enter a `Set` without any
  declaration of the probe (`Equatable`, `Hashable`); `NSDate` values do not order with `<`
  (no page lists `Comparable`; not probed, a refusal cannot be a probe).
- K12. Can a caller use `NSTemporaryDirectory()` in a closure of type `() -> String`?
  The golden `compile_func_NSTemporaryDirectory` records `compiled = true`. The closure is
  never called there. In `k12_temporary_directory_slash`, the returned path is nonempty
  and ends in `/`. In `k12_temporary_directory_url_equal`, constructing a URL with
  `URL(fileURLWithPath: p, isDirectory: true)` from that path gives a URL equal to
  `FileManager.default.temporaryDirectory`. Their `path` strings are equal too, and
  the file manager URL's `absoluteString` ends in `/`.
  In `f1_write_to_file_atomically_true` the probe appends a directory
  name to the returned path, writes a file there and reads back all five bytes (F1).

### C: creating data

- C1. `init(bytes:length:)` copies: after the source array is overwritten the object still
  holds the first bytes. Inputs: 4 bytes; 1 byte; 300 bytes.
- C2. `NSData(bytes: nil, length: 0)` and `NSData(bytes: p, length: 0)` with a valid pointer:
  `length`. Open: an empty object, or the process ends for the `nil` one. May end the process.
- C3. `NSData()` and `NSMutableData()`: `length` 0, equal to each other by `isEqual(_:)`.
- C4. `init(bytesNoCopy:length:freeWhenDone:)` with `false` on `NSData`: after a byte of the
  buffer is changed, the object's bytes. Open: the change is seen (no copy, D4), or not.
  The probe frees the buffer after the object is gone.
  Answer: the change is seen (golden `c4_no_copy_sees_change`). `init(bytesNoCopy:length:)`
  and the form with `freeWhenDone: true` over a `malloc` buffer of 4 and of 0 bytes hold that
  length and those bytes (goldens `c4_bytes_no_copy_length_4`, `c4_bytes_no_copy_length_0`,
  `c4_free_when_done_true_4`, `c4_free_when_done_true_0`). On `NSMutableData`, both forms over
  the 3 bytes 1, 2, 3 take an append of 8, 9 and then hold the 5 bytes (goldens
  `c4_bytes_no_copy_length_mutable_append`, `c4_free_when_done_true_mutable_append`). None of
  these six observes when the buffer is freed.
- C5. `init(bytesNoCopy:length:deallocator:)` on `NSData`: the block has not run while the
  object lives; after the pool is drained it has run exactly once, its pointer equals the
  buffer's (`Bool`) and its length is the given length. Inputs: 8 bytes; 0 bytes with a valid
  buffer (open: the block runs for an empty object, or never).
- C6. The same initializer on `NSMutableData` (D5): whether the block has run when the
  initializer returns, while the object still lives, and how often it has run after the pool
  is drained (once). Open: run at once (the copy of D5), or only at deallocation. The buffer
  is not touched by the probe after the call.
- C7. `init(data:)` with a `Data` of 5 bytes and with the empty `Data`: bytes and length; with
  a `Data` made by `as` from an `NSMutableData` that is changed afterwards: unchanged, or not.
- C8. `NSMutableData(capacity:)` with 0, 16 and 100000: non-`nil`, `length` 0; then 20 bytes
  appended to the one of capacity 16: `length` 20 and the bytes (the capacity is no limit,
  D7). With -1: May end the process; open: `nil`, an empty object, or the process ends.
  Answer for -1: the process ends ("Ended the process"); the probe was removed.
- C9. `NSMutableData(length:)` with 0, 1 and 4096: non-`nil`, `length`, every byte 0 (the sum
  of the bytes).
- C10. The inherited initializers on the subclass: `NSMutableData(bytes:length:)`,
  `NSMutableData(data:)` and `NSMutableData(contentsOfFile:)` each answer an object that
  `is NSMutableData` and that `append` extends.
  The goldens `c10_inherited_bytes_length`, `c10_inherited_data` and
  `c10_inherited_contents_of_file` all report a mutable object with bytes 1, 2, 3, 4
  after the append.

### G: reading data

- G1. `length` of 0, 1 and 70000 bytes.
- G2. `getBytes(_:length:)` into a buffer of 8 bytes preset to 0xAA from an object of 4
  bytes: with length 4, 2, 0 and 8, the buffer afterwards. Open for 8: the first 4 bytes
  are copied and the rest untouched (D10), or more is written.
- G3. `getBytes(_:range:)` with a range inside (1, 2), the whole range, the empty range at 0
  and the empty range in the middle: the buffer. The empty range at the end (`length`, 0), and
  on an empty object (0, 0): open: nothing is copied, or the process ends. May end the
  process.
- G4. The deprecated `getBytes(_:)`: a buffer of exactly `length` bytes receives all (K5).
- G5. `enumerateBytes(_:)` on an object of 6 bytes: the number of calls, each range, the bytes
  read through the pointer. On an empty object: open: no call, or one call with an empty
  range. Setting the stop flag in the first call: no later call. On a `Data` of 100 bytes
  bridged with `as`: the number of calls and the ranges.
  Answer for an `NSMutableData` built by three appends of the bytes 1, 2 and 3: one call with
  the range (0, 3) and the bytes 1, 2, 3 (golden `g5_enumerate_mutable_appends`).
- G6. `subdata(with:)`: a range inside; the whole range; the empty range at 0 and in the
  middle (count 0). The empty range at the end and on an empty object: open: an empty `Data`,
  or the process ends. May end the process.
- G7. `subdata(with:)` of an `NSMutableData`, which is changed afterwards: the `Data` keeps
  the old bytes, or shows the new ones.
- G8. `range(of:options:in:)` in the bytes `1 2 3 1 2 3 1 2` over the whole range: the needle
  `1 2` with no option (first), `.backwards` (last), `.anchored`, both; the needle `2 3` with
  `.anchored` (a miss although present); the needle `3 1 2` with `.anchored` and `.backwards`
  (a hit at the end); a needle that is absent; the empty needle (a miss, D13); a needle equal
  to the whole; a needle longer than the whole. Recorded: `location == NSNotFound`, and
  otherwise location and length.
- G9. The same data, search range (2, 5), needle `1 2`: the location. Open: 3, counted from
  the start of the data, or 1, counted from the start of the search range. With `.backwards`
  and a needle that straddles the end of the search range (`1 2` in the range (2, 5) ends at
  5, the occurrence at 6 lies outside): found at 3, or a miss.
- G10. Overlapping occurrences: the needle `7 7` in `7 7 7` forwards (0) and backwards (1, or
  0).
- G11. The empty search range in the middle and at the end, with a non-empty needle: a miss,
  or the process ends for the one at the end. May end the process.
- G12. `description` of data of 0, 1, 4, 5, 8, 9, 16, 24, 32, 33 and 1024 bytes (the byte at
  index i is i modulo 256, plus one object of the single byte 0x0a and one of 0xff). Open: the
  bracket characters; lower or upper case digits; whether bytes are grouped and by how many;
  whether the length is printed; whether a long object is cut and at which count; whether an
  empty object prints brackets alone. `debugDescription`, `String(describing:)` and `"\(x)"`
  of the 4-byte object: equal to `description`, or not. The same of an `NSMutableData` and of
  a bridged `Data` of 4 and of 100 bytes: the same text as the plain object of those bytes, or
  not.
  Answer (the `g12_` goldens): the text is `{length = N, bytes = 0x…}`, braces around it, the
  length printed in decimal, the bytes in lower-case hexadecimal digits with no separator up
  to 24 bytes (golden `g12_description_24`); the empty object gives `{length = 0, bytes = 0x}`.
  At 32, 33, 100 and 1024 bytes the bytes are cut: the first 16 bytes in four groups of four,
  each group followed by a space, then `... `, then the last 8 bytes in two groups of four,
  each followed by a space, before the closing brace (goldens `g12_description_32`,
  `g12_description_33`, `g12_description_1024`, `g12_bridged_description_100`).
  `String(describing:)`, `"\(x)"`, the mutable object and the bridged value give the same
  text as `description`; `debugDescription` does not, being `<00010203>` (golden
  `g12_debug_description_4`).
  Answer for `debugDescription` (the ten goldens `g12_debug_description_{0,5,8,9,24,25,1024}`,
  `g12_mutable_debug_description_4` and `g12_bridged_debug_description_{4,100}`): angle
  brackets around the bytes in lower-case hexadecimal digits, a space after each group of four
  bytes except the last, a short last group printed as it is (`<00010203 04>` at 5 bytes,
  `<00010203 04050607 08>` at 9, `<00010203 04050607 08090a0b 0c0d0e0f 10111213 14151617 18>`
  at 25), and the empty object gives `<>`. Nothing is cut: 25, 100 and 1024 bytes print every
  byte (goldens `g12_debug_description_25`, `g12_bridged_debug_description_100`,
  `g12_debug_description_1024`), and no length is printed. The text differs from
  `description` at every length recorded, the empty object among them (`equal` false in each
  of the seven plain goldens). The mutable object of 4 bytes and the bridged `Data` of 4 and of
  100 bytes give the same text as the plain object of the same bytes (`equal_to_plain` true).
  The cut begins at 25 bytes: 24 bytes print whole (golden `g12_description_24`), and 25 bytes
  and each length to 31 print the first 16 and the last 8 bytes in the cut form (goldens
  `g12_description_25` to `g12_description_31`). So an object of more than 24 bytes is cut.
- G13. The collection face [OSS-DP]: `startIndex`, `endIndex`, `count`, the subscript at 0
  and at the last index, `Array(data)`, the bytes of `for` over the object, `regions.count`
  and the bytes of each region, for objects of 0 and of 5 bytes; `first` and `last`; the
  subscript at `endIndex` is not made (N1).
  Answer for an `NSMutableData` built by three appends of the bytes 1, 2 and 3: `startIndex` 0,
  `endIndex` 3, `count` 3, `Array`, `for`, `first` and `last` give 1, 2, 3, 1 and 3 (golden
  `g13_collection_mutable_appends`), and `regions` holds one region of the bytes 1, 2, 3
  (golden `g13_regions_mutable_appends`).

### Q: equality and copying of data

- Q1. `isEqual(to:)`: equal bytes; one byte different at the start, at the end; a prefix (a
  different length); two empty objects.
- Q2. `isEqual(_:)`: an `NSData` against an `NSData`, an `NSMutableData`, and a `Data` passed
  as `Any`, all of the same bytes (open for each: true, or false for the mixed kinds); against
  `nil` (false, D17), an `NSString` of the same UTF-8 bytes, an `NSNull`, an `NSArray` of the
  byte values; an `NSMutableData` against an `NSData` (the other direction).
- Q3. `==` between two `NSData` constants of equal bytes that are distinct objects, and `!=`
  of different bytes: `==` follows `isEqual(_:)`, or identity.
- Q4. `copy()` of an `NSData` made from bytes: `===` the receiver, or a new object; equal by
  `isEqual(_:)`. `copy()` of an `NSMutableData`: not identical; after the original is
  appended to, the copy's bytes are the old ones; whether the copy `is NSMutableData`.
- Q5. `mutableCopy()` of an `NSData` and of an `NSMutableData`: `is NSMutableData`, not
  identical, equal; after the copy is appended to, the original is unchanged, and the other
  way for the mutable original.
- Q6. `copy()` and `mutableCopy()` of an object bridged from a `Data` of 100 bytes (D47):
  identical to the receiver for `copy()`, or not; the mutable copy independent of the value.

### H: hashes

- H1. Two distinct `NSData` of equal bytes: equal `hash`. An `NSData` and an `NSMutableData`
  of equal bytes: equal, or not (it follows Q2 when that is true). Two empty objects.
- H2. How much of the contents the hash reads. Two objects of 200 bytes that differ only in
  byte 0; only in byte 79; only in byte 80; only in byte 199; and two that share the first
  200 bytes and differ in length (200 and 201): for each pair whether the hashes are equal.
  Open: the whole contents are hashed, or a prefix and perhaps the length.
- H3. An `NSMutableData` before and after a byte is appended: the hash changed, or not.
  Answer (the oracle's sixth run, the goldens of the four public probes named here): an empty
  `NSData` hashes equal to an `NSData` of the single byte 0 (`h3_empty_vs_one_zero`) and to one
  of the two bytes 0, 0 (`h3_empty_vs_two_zeros`), and the one-byte and two-byte zero objects
  hash equal (`h3_one_zero_vs_two_zeros`); appending the byte 0 to an `NSMutableData` of the
  bytes 7, 8 changes its hash (`h3_mutable_zero_append_nonempty`). What zero bytes do to the
  hash beyond these inputs is not probed (N14).
  The toolchain's Foundation on Linux passes all four.
- H4. `hashValue == hash` for an `NSData` and for an `NSDate`; a `Set<NSData>` of three
  objects, two of equal bytes: count 2.
- H5. `NSDate.hash`: equal for two objects of the same interval. For the intervals 0, 1,
  1.25, 1.75, -1.25, 86400 and 700000000.5: whether `hash == Int(ti)` (truncation), whether
  `hash == Int(ti.rounded(.down))`, whether `hash == Int(bitPattern: UInt(ti.bitPattern))`,
  and whether the hashes of 1.25 and 1.75 are equal. Open: the hash is the integer part of the
  interval, a function of all its bits, or something else; the four `Bool`s of each input tell
  those apart without recording a number.
  Answer: two objects of the same interval hash equal (`h5_same_interval`); the reference date
  hashes to 0, which is all three candidates at once (`h5_hash_0`); for each of the other six
  intervals the hash is none of the three (`h5_hash_1`, `h5_hash_1_25`, `h5_hash_1_75`,
  `h5_hash_minus_1_25`, `h5_hash_86400`, `h5_hash_700000000_5`); 1.25 and 1.75 hash differently
  (`h5_fractions_equal`). Which function it is stays open (N21).

### M: changing a mutable data object

Each case records `length` and the bytes afterwards. The receiver is the bytes 1 to 5 unless
said.

- M1. `append(_:length:)` with 3 bytes; with length 0 and a valid pointer; onto an empty
  object. `append(_:)` with a `Data` of 3 bytes; with the empty `Data`; with the receiver
  itself bridged (`m.append(m as Data)`): the contents doubled once, or not.
- M2. The setter of `length`: to 8 (three zero bytes, D19); to 2; to 0; to its own value; to 2
  and then to 5: the last three bytes are zero, or the old 3, 4, 5 return. A negative value is
  not set (N3).
- M3. `increaseLength(by:)` with 3; with 0; on an empty object. With -1: open: the object
  shrinks, nothing happens, or the process ends. May end the process.
  Answer for -1: the process ends ("Ended the process"); the probe was removed.
- M4. `replaceBytes(in:withBytes:)`: the range (1, 2) with two new bytes; the whole range;
  the empty range at 2 (nothing changes, or not). The range (3, 4), which starts inside and
  reaches 2 bytes past the end, with four new bytes: open: `length` 7 with the new bytes at
  3 to 6 (grown, D22), or the process ends. The range (5, 2), whose location is the length:
  open: appended (`length` 7), or the process ends. Both: May end the process.
- M5. `replaceBytes(in:withBytes:length:)`: the range (1, 2) with 2 bytes (same size); with 4
  bytes (grows to 7, the tail 4, 5 moved); with 1 byte (shrinks to 4); with `nil` and 0
  (deletes, `length` 3, D23); the empty range (2, 0) with 2 bytes (inserts); the empty range
  (0, 0) with 2 bytes (prepends); the whole range with `nil` and 0 (empties). The empty range
  at the end (5, 0) with 2 bytes: open: appends, or the process ends. The range (1, 2) with
  `nil` and length 3: open: three zero bytes are put in, or the process ends. Both: May end
  the process.
- M6. `resetBytes(in:)`: the range (1, 3) (zeros there, the rest kept); the whole range; the
  empty range (2, 0). The range (3, 4), past the end by 2: open: `length` 7, bytes 3 to 6
  zero (D24), or the process ends. The range (5, 3) at the length: open: three zero bytes
  appended, or the process ends. Both: May end the process.
- M7. `setData(_:)` with a `Data` of 2 bytes; with the empty `Data`; with the receiver itself
  bridged (unchanged, or not).
- M8. `mutableBytes`: a byte written through it shows in `getBytes` and in `subdata(with:)`;
  written through the `mutableBytes` of a `mutableCopy()`, the original keeps its byte. The
  pointer of an empty object is not read (D20).
- M9. The inherited members on a mutable receiver after a change: `isEqual(to:)`,
  `range(of:options:in:)`, `subdata(with:)` and `base64EncodedString()` all see the new
  bytes.
- M10. A long run: 1000 times `append` of one byte to `NSMutableData(capacity: 4)`: `length`
  1000 and the sum of the bytes.

### E: Base64

- E1. Without options, `e1_encode_empty` gives the empty string. For the first one, two
  and three bytes starting at zero, `e1_encode_1`, `e1_encode_2` and `e1_encode_3` give
  `AA==`, `AAE=` and `AAEC`. The texts in `e1_encode_48`, `e1_encode_57` and
  `e1_encode_256` have no line breaks. The last uses both `+` and `/`.
- E2. Line options on 100 bytes: `lineLength64Characters` alone and `lineLength76Characters`
  alone (the ending is CR LF, D26); each with `endLineWithLineFeed`, with
  `endLineWithCarriageReturn`, with both. The text is recorded with CR and LF replaced by
  visible marks.
  Answer: `e2_line_64` and `e2_line_76` show CR followed by LF at each break, as do
  `e2_line_64_cr_lf` and `e2_line_76_cr_lf`. The `_cr` and `_lf` variants of both line
  lengths show only the requested mark. The probes use separate calls to
  `StringProtocol.replacingOccurrences(of:with:)` to mark CR first, then LF.
  The [String](String.md) probes `replacing_crlf_cr` and `replacing_crlf_lf` confirm
  that either scalar can be replaced while the pair is still intact.
- E3. Open cases of the line options: an input whose text is exactly one line long (48 bytes
  with 64, 57 bytes with 76): a line ending after it, or none; both length options together:
  lines of 64, of 76, or none; an ending option without a length option: ignored, or not.
  Answer: `e3_exact_line_64` and `e3_exact_line_76` have no trailing break.
  `e3_both_lengths`, `e3_ending_without_length_cr` and `e3_ending_without_length_lf`
  have no breaks.
- E4. Both goldens record that `base64EncodedData(options:)` equals the UTF-8 bytes of
  the corresponding string. In `e4_data_no_option`, 40 input bytes produce 56 bytes.
  In `e4_data_line_64`, 100 input bytes produce 140 bytes, consistent with the two
  CR LF pairs in `e2_line_64`.
- E5. With default options, both the string and data initializers recover the original
  bytes in `e5_round_trip_1`, `e5_round_trip_2`, `e5_round_trip_3` and `e5_round_trip_256`.
  Both return an object of length zero in `e5_round_trip_empty`. The data initializer
  returns `nil` for the UTF-8 bytes of `QUJD\nREVG` and `QQ` in `e5_decode_data_line_break`
  and `e5_decode_data_no_padding_2`.
- E6. The table compares the string initializer with and without `ignoreUnknownCharacters`.
  Each suffix names the corresponding probe in each column. An empty array means the
  initializer succeeded with zero bytes. N16 covers padding patterns beyond these inputs.

  | Probe suffix | Input | `e5_decode_` | `e6_ignore_` |
  |---|---|---|---|
  | `empty` | `""` | `[]` | `[]` |
  | `line_break` | `QUJD\nREVG` | `nil` | `[65, 66, 67, 68, 69, 70]` |
  | `space` | `QUJD REVG` | `nil` | `[65, 66, 67, 68, 69, 70]` |
  | `url_alphabet` | `-_-_` | `nil` | `[]` |
  | `no_padding_2` | `QQ` | `nil` | `nil` |
  | `no_padding_3` | `QUI` | `nil` | `nil` |
  | `extra_padding` | `QQ===` | `[65]` | `nil` |
  | `padding_middle` | `QQ==QUJD` | `nil` | `[65, 0, 0, 65, 66, 67]` |
  | `length_5` | `QUJDR` | `nil` | `nil` |
  | `unused_bits` | `QR==` | `[65]` | `[65]` |

  In addition, `e6_ignore_unknown_only` gives zero bytes for `"\n \n"`.
- E7. With `Data` input, `e7_data_form_valid` decodes the UTF-8 bytes of `AQID` to
  `[1, 2, 3]` and `e7_data_form_not_utf8` returns `nil` for `[0xff, 0xfe]`.
  In `e7_data_form_not_utf8_ignore`, `ignoreUnknownCharacters` skips a leading
  `0xff` before `AQID` and the result is `[1, 2, 3]`.
- E8. The deprecated pair (K5): `base64Encoding()` equals `base64EncodedString()`;
  `init(base64Encoding:)` of a text with a line break decodes (D28).
  Answer: neither member builds for iOS ("What the oracle's build refused"); E8 has no probe.

### F: files

- F1. `write(toFile:atomically:)` with `false` and with `true`, of 5 bytes: the result `true`,
  the directory listing (one name: no auxiliary file is left, D29), and
  `NSData(contentsOfFile:)` of the path: its bytes. The same with `write(to:atomically:)` and
  a file URL, read back with `NSData(contentsOf:)`.
  The four `f1_write_to_{file,url}_atomically_{false,true}` goldens all give
  `true`, list only `f` and read back 1, 2, 3, 4, 5.
- F2. An empty object written: the file exists with size 0 and reads back as a non-`nil`
  object of length 0, or as `nil`.
  The goldens `f2_write_empty_atomically_false` and `f2_write_empty_atomically_true` both
  succeed, record size 0 and read a non-nil object of length 0.
- F3. Writing 2 bytes over a file of 5, with and without the atomic flag: the file then holds
  2 bytes.
  The goldens `f3_overwrite_atomically_false` and `f3_overwrite_atomically_true` both return
  `true`, read back just 8, 9 and list only `f`.
- F4. A destination whose directory does not exist: `write(toFile:atomically:)` answers
  `false` for both flags; `write(toFile:options:)` throws: domain and code, and those of the
  underlying error. A destination that is an existing directory: the same readings.
  The goldens `f4_missing_dir_atomically_{false,true}` and `f4_is_directory_atomically_{false,true}`
  all return `false`. With either option choice, `f4_missing_dir_options_{no_option,atomic}`
  report `NSCocoaErrorDomain` 4 with underlying `NSPOSIXErrorDomain` 2, and
  `f4_is_directory_options_{no_option,atomic}` report 512 with underlying 21 in those domains.
  Answer for `.withoutOverwriting` into a missing directory: it throws `NSCocoaErrorDomain` 4
  with the underlying `NSPOSIXErrorDomain` 2, and the path reads back as `nil` (golden
  `f4_missing_dir_options_without_overwriting`).
  Answer for `write(to:options:)` with a file URL: with no option and with `.atomic` it does
  not throw and the 3 bytes read back; an empty object reads back with length 0; one byte over
  an existing file leaves that byte alone (goldens `f4_url_write_roundtrip`,
  `f4_url_write_atomic`, `f4_url_write_empty`, `f4_url_write_overwrites`); into a missing
  directory it throws `NSCocoaErrorDomain` 4 (golden `f5_url_missing_directory`, which does
  not record the underlying error).
- F5. `.withoutOverwriting`: onto a missing file (written); onto an existing file: throws,
  domain and code, and the file keeps its old bytes. `[.atomic, .withoutOverwriting]` onto a
  missing file: open: written, throws (domain and code), or the process ends. May end the
  process.
  Answer: onto a missing file the write succeeds (golden `f5_without_overwriting_missing`);
  onto an existing file it throws `NSCocoaErrorDomain` 516 with the underlying
  `NSPOSIXErrorDomain` 17, and the file keeps its bytes (golden
  `f5_without_overwriting_existing`). `[.atomic, .withoutOverwriting]` ends the process
  ("Ended the process"); the probe was removed, and `.atomic` alone onto a missing file is the
  public probe `f5_atomic_missing`, which does not throw and leaves the file with the three
  bytes 1, 2, 3 (golden `f5_atomic_missing`).
  `write(to:options: .withoutOverwriting)` with a file URL: onto a missing file it writes
  (golden `f5_url_without_overwriting_missing`); onto an existing file it throws
  `NSCocoaErrorDomain` 516 and the file keeps its bytes (golden
  `f5_url_without_overwriting_existing`, which does not record the underlying error).
- F6. Reading a missing file: `init(contentsOfFile:)` and `init(contentsOf:)` answer `nil`;
  the forms with `options` throw: domain and code, and those of the underlying error.
  Reading a directory: the same readings. Reading with the empty path `""`: `nil`, and what
  the throwing form throws.
  The goldens `f6_read_missing_{file,url}`, `f6_read_directory_{file,url}` and
  `f6_read_empty_path_file` all return `nil`. Their `_options` counterparts throw
  `NSCocoaErrorDomain` errors. For a missing file the code is 260 with underlying
  `NSPOSIXErrorDomain` 2. For a directory it is 256 with underlying `NSPOSIXErrorDomain` 21.
  For the empty path it is 258 with no recorded underlying domain or code.
  Answer for the throwing form on a missing file in a missing directory, with no option and
  with `.alwaysMapped`, and on a missing file with `.alwaysMapped` and with `.mappedIfSafe`:
  each throws `NSCocoaErrorDomain` 260 with the underlying `NSPOSIXErrorDomain` 2 (goldens
  `f6_read_missing_dir_file`, `f6_read_missing_dir_file_options_mapped`,
  `f6_read_missing_file_options_always_mapped`,
  `f6_read_missing_file_options_mapped_if_safe`).
- F7. The reading options: `.mappedIfSafe`, `.alwaysMapped`, `.uncached`, and the first two
  together, on a file of 5 bytes and on a file of 100000 bytes: the bytes equal those
  written (length, first and last byte, sum).
  The goldens `f7_{mapped_if_safe,always_mapped,uncached,mapped_both}_{5,100000}` all read
  the original length and compare equal to the input. These readings do not distinguish
  a mapping from a copy.
  Answer for `init(contentsOf:options:)` with a file URL: with no option, `.mappedIfSafe`,
  `.alwaysMapped` and `.uncached`, each alone, a file of 5 bytes reads back whole (goldens
  `f7_url_read_default_5`, `f7_url_read_mapped_if_safe_5`, `f7_url_read_always_mapped_5`,
  `f7_url_read_uncached_5`), and an empty file reads as an object of length 0 (golden
  `f7_url_read_empty_file`). The bytes 0, 255, 128, 1, 2, 3 written with
  `write(to:options:)` and read back by the same URL, both with no option, come back the same
  without a throw, and what is read is equal to what was written (golden
  `f7_url_write_then_read`).
- F8. What is read is immutable or not: `NSData(contentsOfFile:)` cast with
  `as? NSMutableData` is `nil`, or not; `NSMutableData(contentsOfFile:)` is mutable (C10).
  The golden `f8_read_is_immutable` records a non-nil object that fails the mutable type
  check. In `f8_mutable_read_is_mutable` the cast succeeds and appending 4 gives 1, 2, 3, 4.
- F9. The protection options on a missing file, each alone: `noFileProtection`,
  `completeFileProtection`, `completeFileProtectionUnlessOpen`,
  `completeFileProtectionUntilFirstUserAuthentication`,
  `completeFileProtectionWhenUserInactive`: the write succeeds and reads back, or throws
  (domain and code).
  The goldens `f9_no_file_protection`, `f9_complete_file_protection` and its
  `_unless_open`, `_until_first_user_authentication` and `_when_user_inactive` variants
  all write without throwing and read back 1, 2, 3. N8 covers protection on a locked device.
  Answer for `completeFileProtection` with `.atomic` onto a missing file: written, the bytes
  1, 2, 3 read back (golden `f9_complete_file_protection_with_atomic`); into a missing
  directory: it throws `NSCocoaErrorDomain` 4 with the underlying `NSPOSIXErrorDomain` 2 and
  the path reads back as `nil` (golden `f9_complete_file_protection_missing_dir`).
- F10. An `NSMutableData` written, then changed: the file keeps the bytes written.
  The golden `f10_mutable_written_then_changed` records a successful write and reads back 1, 2, 3.
- F11. The deprecated mapped-file members (K5): both read a file of 5 bytes; both answer
  `nil` for a missing file.
  The goldens `f11_mapped_file_class` and `f11_mapped_file_init` both read 1, 2, 3, 4, 5.
  Both `_missing` variants report `nil`.
- The errors: each failure has a domain and a code no page gives and no rule generates; this
  group records them for the kinds of failure named (missing directory, destination is a
  directory, destination exists, missing file, directory read, empty path) and for no other.
  The failure kinds a file system can produce are not a domain a page bounds, so they cannot
  be recorded whole (R68); a kind not listed here is "Not probed" (N8).

### O: the option sets

- O1. The raw value of every constant of the five option sets, the deprecated names among
  them. No page gives a number, and no rule generates them: the domain (the 22 constants) is
  recorded whole, in public probes (R68).
- O2. The old names equal the new ones: `dataReadingMapped == mappedIfSafe`,
  `mappedRead == mappedIfSafe`, `uncachedRead == uncached` (D32), `atomicWrite == atomic`
  (open).
- O3. `fileProtectionMask` against each of the five protection constants: whether the mask
  contains it, and whether two protection constants intersect.
- O4. The set algebra of one set: `[.backwards, .anchored]` contains each, its raw value is
  the union; `init(rawValue:)` with 0 is empty and with a bit no constant has keeps the bit.

### T: dates

- T1. `NSDate(timeIntervalSinceReferenceDate:)` and the property back, for 0, 1, -1, 0.5,
  1e-9, 700000000.123456, -63114076800 and 1e15: the value, and `==` with the input.
- T2. Non-finite intervals: `.nan`, `.infinity`, `-.infinity`: the property's `isNaN` and
  `isInfinite`; open: kept as given, or changed. May end the process.
- T3. `NSTimeIntervalSince1970`: the value (D36 gives it by its meaning only).
  `timeIntervalSince1970` of the dates of T1 equals the interval plus the constant (`Bool`),
  and `NSDate(timeIntervalSince1970:)` of 0, of 978307200, of 0.1 and of -0.1: the reference
  interval, and whether it equals the input minus the constant exactly.
- T4. `init(timeInterval:since:)` with (10, the date 5), (-10, the date 5), (0.25, the date
  1e9) and (0, a date): the interval. `addingTimeInterval(_:)` with the same pairs: the
  interval of the result; the receiver unchanged; with 0: a date equal to the receiver.
  The old label `sinceDate:` and `addTimeInterval(_:)` do not build ("What the oracle's build
  refused"); their two probes were removed and T4 is observed through the new spellings only.
- T5. `timeIntervalSince(_:)`: (10, 4), (4, 10), a date and itself, and two dates 1e-7 apart
  near 7e8: the value.
- T6. `compare(_:)`, recorded as the raw value of the result: (1, 2), (2, 1), (1, 1); (0,
  1e-9); (7e8, 7e8 + 1e-6); a date and the `Date` bridged from it. With a NaN date on either
  side and on both, and +infinity against +infinity: open: which of the three results. May end
  the process.
- T7. `isEqual(to:)`: the pairs of T6. `isEqual(_:)`: against an `NSDate` of the same
  interval that is another object (true, or not), a `Date` of the same interval passed as
  `Any`, `nil` (false, D17), an `NSNumber` of the same number, an `NSString` of the
  description, an `NSNull`. A NaN date against itself: true, or false.
- T8. `==` between two `NSDate` constants of the same interval; `!=` of different ones.
- T9. `earlierDate(_:)` and `laterDate(_:)`: (1, 2) and (2, 1): the interval of the answer;
  equal dates (the interval; which object is not observable through a `Date`); a NaN date as
  the receiver and as the argument: open: the receiver's interval, the argument's. May end the
  process.
- T10. `distantFuture` and `distantPast`: the interval of each (open: the page says
  "centuries"); that the past is below 0 and the future above; two reads are equal; whether
  each equals `Date.distantFuture` and `Date.distantPast`.
- T11. The clock, as relations only, each `Bool` with a margin of 10 seconds:
  `NSDate().timeIntervalSinceReferenceDate`, `NSDate.now.timeIntervalSinceReferenceDate` and
  the class property `NSDate.timeIntervalSinceReferenceDate` each lie within the margin of
  `Date().timeIntervalSinceReferenceDate`; `NSDate().timeIntervalSinceNow` lies in
  (-10, 10); `NSDate(timeIntervalSinceNow: 1000).timeIntervalSinceNow` lies in (990, 1010);
  `NSDate(timeIntervalSinceNow: -1000)` is earlier than `NSDate()` by `compare(_:)`.
- T12. `copy()` of an `NSDate`: equal to the receiver, same interval. Identity is not asked
  (N7).
- T13. A subclass of the probe (one stored `Double`, the two overrides of D45): `compare(_:)`
  against a plain date both ways, `isEqual(to:)`, `timeIntervalSince1970`,
  `timeIntervalSince(_:)`, `earlierDate(_:)`, `addingTimeInterval(_:)` (the interval, and
  whether the result is of the subclass), `description`, `hash` against the plain date's
  (`Bool`), and the `Date` it bridges to: each follows the overridden property, or not. The
  number of times the property is read is not recorded.
  The first form of the subclass, whose initializers forwarded to
  `super.init(timeIntervalSinceReferenceDate:)`, ended the process at construction ("Ended the
  process"). The probes now end the subclass's initializers in `super.init()`, the nearest
  form; `t13_subclass_declared` declares the subclass and makes no object of it (one step
  short of the construction).
  Answer (the `t13_subclass_` goldens, the subclass made with 10): it is made, and every
  member follows the overridden property. `compare(_:)` against the plain date 20 answers -1,
  and the plain date against it 1 (`t13_subclass_compare`); `isEqual(to:)` the date 10 and the
  plain date 10's `isEqual` of it are true (`t13_subclass_is_equal_to`); the hash equals the
  plain date 10's (`t13_subclass_hash`); `timeIntervalSince1970` is 978307210
  (`t13_subclass_since_1970`); `timeIntervalSince(_:)` the date 4 is 6
  (`t13_subclass_since`); `earlierDate(_:)` answers the interval 10 (`t13_subclass_earlier`);
  `addingTimeInterval(5)` gives 15 and an object of the subclass (`t13_subclass_adding`);
  `description` is `2001-01-01 00:00:10 +0000`, equal to the plain date's
  (`t13_subclass_description`); the bridged `Date` has the interval 10
  (`t13_subclass_bridged`); `t13_subclass_declared` records that the class is a subclass.

### S: describing a date

With the default zone set to `Asia/Tokyo` (see "Means of observation").

- S1. `description` of the interval 0. Open: the fields and separators of D42; and the zone:
  the text shows the time in UTC with the offset `+0000`, or in the default zone with `+0900`.
- S2. `description(with: nil)` of the same date: equal to `description` (D42), or not.
- S3. Fractions: the intervals 0.5, 0.999999, -0.5 and -0.000001: open: the fraction is
  dropped toward the earlier second, toward zero, rounded, or printed.
  Answer for the first four inputs (the `s3_` goldens): 0.5 and -0.000001 print the second
  0 (`00:00:00`), 0.999999 prints the second 1, -0.5 prints `23:59:59` of the day before; no
  fraction is printed. That fits none of the four answers alone (neither a plain cut toward
  the earlier second, nor toward zero, nor rounding half up) and fits more than one rule
  (rounding half toward the earlier second; or rounding to a finer unit first and then cutting
  toward the earlier second). The public probes `s3_fraction_0_25`, `_0_4`, `_0_6`, `_0_75`,
  `_0_9`, `_0_9994`, `_0_9999994`, `_30_75`, `_minus_0_25`, `_minus_0_4`, `_minus_0_6`,
  `_minus_0_75` and `_minus_30_75`, each alone, give the inputs at which those rules part.
  Answer (their goldens): 0.25, 0.4, 0.6, 0.75, 0.9 and 0.9994 print the second 0;
  0.9999994 prints the second 1; 30.75 prints `00:00:30`; -0.25, -0.4, -0.6 and -0.75 print
  `23:59:59` of the day before, and -30.75 prints `23:59:29`. Rounding half toward the earlier
  second is ruled out (0.6 and 0.75 print 0). The goldens fit one rule: the interval is first
  rounded to a unit finer than the second, then cut toward the earlier second. 0.999999 and
  -0.000001 reaching the whole second bound the unit below by 2 microseconds; 0.9994 staying
  in second 0 bounds it above by 1.2 milliseconds.
  Answer for the unit (the oracle's third run): 0.9996, 0.99996 and 0.999996 each print the
  second 1 (`2001-01-01 00:00:01 +0000`, goldens `s3_fraction_0_9996`, `s3_fraction_0_99996`
  and `s3_fraction_0_999996`). 0.9996 reaching the whole second bounds the unit below by 0.8
  milliseconds, so the unit is at least 0.8 and below 1.2 milliseconds; the millisecond is the
  one decimal unit in that bracket. Which unit within the bracket is not probed (N12).
- S4. Far dates: -63114076800 (year 1), -63145612800 (a year before it), -1e11 (before year
  0), 253402300800 (year 10000), 1e12, `distantPast`, `distantFuture`: the text. Open: the
  width and sign of the year, the calendar used before 1582.
- S5. Extremes: 1e18, -1e18, `Double.greatestFiniteMagnitude`, NaN, +infinity: the text,
  open. May end the process.
  Answer (the `s5_extreme_` goldens): all five answer the empty string. S4 shows text at 1e12
  (`33689-09-27 01:46:40 +0000`) and at -1e11, so the bound at which `description` stops
  printing a date lies in (1e12, 1e18) on the positive side and (-1e18, -1e11) on the
  negative side. The public probes `s5_bound_1e13` to `s5_bound_1e17`, `s5_bound_6e16`,
  `s5_bound_7e16` (2^31 years is about 6.8e16 seconds, the bound if the year is held in 32
  bits) and `s5_bound_minus_1e12` to `s5_bound_minus_1e17`, `s5_bound_minus_6e16`,
  `s5_bound_minus_7e16`, each alone, bracket it by a decade.
  Answer for the bound (the oracle's fifth run, the `s5_bound_` goldens): 1e13 prints
  `318888-05-20 17:46:40 +0000` and 1e14 `3170874-11-07 09:46:40 +0000`; 1e15, 1e16, 6e16,
  7e16 and 1e17 print the empty string. -1e12 prints `-29688-11-16 22:13:20 +0000`, -1e13
  `-314880-02-02 06:13:20 +0000` and -1e14 `-3166808-03-08 14:13:20 +0000`; -1e15, -1e16,
  -6e16, -7e16 and -1e17 print the empty string. The bound lies in (1e14, 1e15) on the
  positive side and in (-1e15, -1e14) on the negative side, so it is not a 32-bit year (6e16
  and 7e16 answer alike). Which value inside each bracket is not probed (N13). The toolchain's
  Foundation on Linux gives the same fifteen answers (each `s5_bound_` probe PASS).
- S6. `debugDescription`, `String(describing:)` and `"\(d)"` of the interval 0: equal to
  `description`, or not.
- S7. `description(with:)` with `Locale(identifier: "en_US")`, `"fr_FR"` and `"ja_JP"` for
  the intervals 0 and 700000000: the text. Open: everything but that it is localized; it also
  shows which zone is used.
  Answer (the `s7_` goldens): the text is the date and the time in the default zone
  (`Asia/Tokyo`), with the weekday, the month spelled out and the long name of the zone, in
  the locale's own order: en_US `Monday, January 1, 2001 at 9:00:00 AM Japan Standard Time`
  for 0 (a narrow no-break space before `AM`/`PM`, the hour in 12-hour form, 12 for noon and
  midnight: goldens `s7_locale_en_us_10800`, `s7_locale_en_us_minus_32400`); fr_FR
  `lundi 1 janvier 2001 à 09:00:00 heure normale du Japon` (24-hour form, two-digit hour);
  ja_JP `2001年1月1日 月曜日 9時00分00秒 日本標準時` (24-hour form, the hour without a leading
  zero: golden `s7_locale_ja_jp_400000000`). The other times, months and weekdays follow the
  same forms (goldens `s7_locale_en_us_18000`, `_200000000`, `_400000000`, `_600000000`,
  `_700000000`, `s7_locale_fr_fr_18000`, `_400000000`, `_700000000`,
  `s7_locale_ja_jp_18000`, `_700000000`).
- S8. `String(format: "%@", d)` and of an `NSData` of 4 bytes: equal to `description`
  (`CVarArg`).
  Answer for an `NSMutableData` of the 4 bytes 1 to 4: `String(format: "%@", m)` equals its
  `description`, `{length = 4, bytes = 0x01020304}` (golden `s8_format_mutable_data`).
- S9. The legacy members, if K5 builds them: `NSDate(string:)` of
  `2001-03-24 10:45:32 +0600` and of `2001-01-01 00:00:00 +0000`: the interval; of a text
  without the offset and of `""`: `nil`, or not.
  `description(withCalendarFormat: nil, timeZone: TimeZone(identifier: "UTC"), locale: nil)`
  of the interval 0, and with the format `%Y/%m/%d`: the text.
  `date(with:)` of the first text: the interval of the result cast to `NSDate`.
  Answer: none of these members builds for iOS ("What the oracle's build refused"); the seven
  `s9_` probes were removed and S9 has no probe.
- S10. `customPlaygroundQuickLook` (K5): the case is `.text` (`Bool`); its text is not
  recorded (N6).

### B: bridging

- B1. `Data` to `NSData` with `as`, for values of 0, 1, 14, 15 and 100 bytes (both sides of
  the inline bound of D47): `length` and the bytes.
- B2. `NSData` to `Data` with `as`, for objects of 0, 5 and 100 bytes: `count` and the bytes.
  `NSMutableData` to `Data` the same.
- B3. A change after bridging does not cross. An `NSMutableData` bridged to a `Data`, then a
  byte appended and a byte overwritten through `mutableBytes`: the value's bytes are the old
  ones (D48), or not. A `var` `Data` of 100 bytes bridged to an `NSData`, then the value
  changed: the object's bytes are the old ones, or not; the same for 5 bytes.
- B4. Identity across the bridge, for a `Data` of 100 bytes and one of 5: bridging the same
  value twice gives the same object, or two; `(ns as Data) as NSData === ns` for an `NSData`
  made from bytes, or not. Two empty values bridged: the same object, or not.
- B5. Dynamic casts: `(d as AnyObject) is NSData`; `is NSMutableData` (open); an `NSData`
  held as `Any` cast with `as? Data` (succeeds, D48); an `NSMutableData` held as `Any` cast
  with `as? Data`; an immutable `NSData` cast with `as? NSMutableData` (`nil`, or not); a
  `Data` held as `Any` cast with `as? NSData`; a `Date` held as `Any` cast with `as? NSDate`
  and an `NSDate` held as `Any` cast with `as? Date`; an `NSData` cast with `as? Date` and an
  `NSDate` with `as? Data` (`nil`).
- B6. `Date` to `NSDate` and back, for 0, -1.5, 0.1, 700000000.123456, 1e15,
  `Date.distantPast` and `Date.distantFuture`: the interval on the other side equals the
  source exactly (`Bool`) and its value. NaN and +infinity: `isNaN`, `isInfinite` on the other
  side. May end the process.
- B7. `AnyHashable`: `AnyHashable(ns) == AnyHashable(d)` for equal bytes and
  `AnyHashable(nsdate) == AnyHashable(date)` for the same interval (true by D50, or not);
  `AnyHashable(ns).base is Data`, `is NSData`; a `Set<AnyHashable>` of both forms: count 1.
  Answer for an `NSMutableData`: `AnyHashable(m) == AnyHashable(d)` for equal bytes, its
  `base` is `Data` and `NSData` but not `NSMutableData`, and the set of both forms has count
  1 (golden `b7_anyhashable_mutable_data`).
- B8. Inside collections: `[d] as NSArray` holds an element that `is NSData`;
  `NSArray(object: ns) as? [Data]` is non-`nil` with the bytes; `[date] as NSArray` and
  `NSArray(object: nsdate) as? [Date]` the same; a `[String: Any]` holding a `Data` and a
  `Date` cast to `NSDictionary` and read back with `as? NSData` and `as? NSDate`.
- B9. The members that take the value type receive a bridged reference: `isEqual(to:)` with
  `ns2 as Data`; `compare(_:)` with `nsdate2 as Date`; `append(_:)` with `ns as Data`.
- B10. `Equatable` across: `(d as NSData) == ns` for equal bytes; `(ns as Data) == d`.

### R: archiving

- R1. `NSData.supportsSecureCoding`, `NSMutableData.supportsSecureCoding` and
  `NSDate.supportsSecureCoding`: the `Bool`.
- R2. A round trip through `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding:)`
  with `true` and `NSKeyedUnarchiver.unarchivedObject(ofClass:from:)`: an `NSData` of 5
  bytes and of 0 bytes (the bytes), an `NSMutableData` (the bytes; whether what comes back
  `is NSMutableData` and can be appended to), an `NSDate` of 0.5 (the interval, exactly).
  The archive's bytes are not recorded here.
  [NSIndexSet R6](NSIndexSet.md#archive-fields-and-malformed-records-observed)
  records an `NSMutableData` dictionary with the bytes at `NS.data` in
  both two-range archives.
- R2. The recording coder sees a different key from the one in the R6
  archive. In `r2_coder_encode_keyed_bytes` and `r2_coder_encode_keyed_mutable`
  it receives one `encodeBytes(_:length:forKey:)` with `NS.bytes`, length 3
  and bytes [7, 0, 255]. In `r2_coder_encode_keyed_empty` it receives the
  same call with length 0. The corresponding `r2_coder_encode_unkeyed_bytes`,
  `r2_coder_encode_unkeyed_mutable` and `r2_coder_encode_unkeyed_empty` each
  record one `encode(_: Data)` with the original bytes.
- R2. The unkeyed initializer requests `decodeData()` once. In
  `r2_coder_decode_unkeyed_bytes` and `r2_coder_decode_unkeyed_empty`,
  `NSData(coder:)` returns a nonmutable object holding [7, 0, 255] and []
  respectively. In `r2_coder_decode_unkeyed_mutable`, `NSMutableData(coder:)`
  returns mutable data holding [7, 0, 255]. In `r2_coder_decode_unkeyed_nil`,
  a nil response gives a nil result. All four logs show no failure call
  and no coder error. The keyed decoder trials [ended the process](#ended-the-process).

All three report true in `r1_supports_secure_coding`. Both `r2_nsdata_5` and
`r2_nsdata_0` return nonnil objects with the original bytes. In `r2_nsmutabledata`
the mutable result holds 1, 2, 3 and appending 4 gives 1, 2, 3, 4. The result in
`r2_nsdate_0_5` is exactly 0.5. See [NSCoding](NSCoding.md) Y14 for date and
immutable data representations.

### X: together

- X1. An `NSData` as a dictionary key: two distinct objects of equal bytes set in an
  `NSMutableDictionary` leave count 1; an `NSMutableData` used as a key and changed
  afterwards: the entry is still found by an `NSData` of the old bytes (the key was copied),
  or not.
- X2. An `NSArray` of five `NSDate` objects sorted with `sortedArray(comparator:)` calling
  `compare(_:)`: the intervals ascending; `index(of:)` of a distinct date of an equal
  interval: found.
- X3. A chain: bytes to `NSMutableData`, append, `subdata`, Base64 text, decode, write, read,
  `isEqual(to:)` with the `subdata`: true.
  The golden `x3_chain` records `AgMEBQ==`, a successful write and equal data after the read.
- X4. Two dates made through the 1970 initializer and the reference initializer for the same
  moment (978307200 and 0): `isEqual(to:)`, `compare(_:)`, equal hashes.

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those
above. Conformances are with the member that shows them.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `NSTemporaryDirectory()` | K12 | K12 (nonempty path, trailing slash) | K12 (FileManager), F1, F2, C10, X3 |
| `NSData.init(bytes:length:)` | C1 | C2, C3 | Q1, B4 |
| `init(bytesNoCopy:length:)`, `init(bytesNoCopy:length:freeWhenDone:)`, `init(bytesNoCopy:length:deallocator:)` | C4 (`c4_bytes_no_copy_length_4`, `c4_free_when_done_true_4`, `c4_no_copy_sees_change`), C5 | C4 (`c4_bytes_no_copy_length_0`, `c4_free_when_done_true_0`), C5 (0 bytes), K7 | C4 on `NSMutableData` (`c4_bytes_no_copy_length_mutable_append`, `c4_free_when_done_true_mutable_append`, D5), C6, C10 |
| `NSData.init(data:)` | C7 | C7 (empty) | C7 (bridged source), C10 |
| `init(contentsOfFile:)`, `init(contentsOf:)` and the forms with `options`; `init(contentsOfURL:)` forms | F1, F7 (path and URL forms: `f7_url_read_*_5`) | F2, F6, `f7_url_read_empty_file` | F8, F10, K1, `f7_url_write_then_read` |
| `init(contentsOfMappedFile:)`, `dataWithContentsOfMappedFile(_:)` | F11 | F11 (missing) | K5 |
| the four Base64 initializers, `init(base64Encoding:)` | E5 | E5 (`""`, padding), E7 | E6, E8, K2 |
| `NSData.init(coder:)`, `NSData:NSCoding`, `NSData:NSSecureCoding` | R2 | R2 (0 bytes) | R1, R2 (mutable) |
| `NSData.length` | G1 | G1 (0), C3 | M2 |
| `NSData.bytes` | C4 | K10 | M8 |
| `getBytes(_:)`, `getBytes(_:length:)`, `getBytes(_:range:)` | G2, G3, G4 | G2 (0, 8), G3 (empty ranges) | M8, M9 |
| `enumerateBytes(_:)` | G5 | G5 (empty) | G5 (bridged), G13 |
| `subdata(with:)` | G6 | G6 (empty ranges) | G7, X3 |
| `range(of:options:in:)`, `NSData.SearchOptions` and its members | G8 | G9, G10, G11 | M9, O1, O4 |
| `NSData.isEqual(to:)`, `NSData:Equatable`, `NSData:NSObjectProtocol` | Q1 | Q1 (empty) | Q2, Q3, B9, B10 |
| `NSData.description`, `NSData:CustomStringConvertible`, `NSData:CustomDebugStringConvertible`, `NSData:CVarArg` | G12 | G12 (0 and 1024 bytes) | G12 (bridged), S8 |
| the four `write` methods, `NSData.WritingOptions` and its members | F1, `f4_url_write_roundtrip`, `f4_url_write_atomic` | F2, F4, F5, `f4_url_write_empty`, `f5_url_missing_directory`, `f5_url_without_overwriting_missing` | F3, F9, F10, O1 to O3, `f4_url_write_overwrites`, `f5_url_without_overwriting_existing` |
| `NSData.ReadingOptions` and its members | F7 | O1, O2 | F7 (two options) |
| `base64EncodedString(options:)`, `base64EncodedData(options:)`, `base64Encoding()`, `NSData.Base64EncodingOptions` and its members | E1, E2 | E1 (empty), E3 | E4, E8, X3 |
| `NSData.Base64DecodingOptions` and its members | E6 | E6 (unknown only) | O1, O4 |
| `NSData.startIndex`, `endIndex`, `subscript(_:)`, `regions`, and `NSData` as `Sequence`, `Collection`, `BidirectionalCollection`, `RandomAccessCollection`, `DataProtocol` | G13 | G13 (empty) | G5, K6 |
| `NSData:Hashable` | H1 | H2 | H3, H4, X1 |
| `NSData:NSCopying`, `NSData:NSMutableCopying` | Q4, Q5 | Q6 | X1 |
| `NSMutableData.init(capacity:)`, `init(length:)` | C8, C9 | C8 (0, -1), C9 (0) | M10 |
| `NSMutableData.length` | M2 | M2 (0, same) | M2 (shrink and grow) |
| `NSMutableData.mutableBytes` | M8 | D20 (N4) | M8 (copy) |
| `append(_:length:)`, `append(_:)` | M1 | M1 (0, empty) | M1 (itself), M10, B9 |
| `increaseLength(by:)` | M3 | M3 (0, -1) | M2 |
| `replaceBytes(in:withBytes:)`, `replaceBytes(in:withBytes:length:)` | M4, M5 | M4 and M5 (empty ranges, the end) | M9 |
| `resetBytes(in:)` | M6 | M6 (empty, the end) | M9 |
| `setData(_:)` | M7 | M7 (empty) | M7 (itself) |
| the conformances of `NSMutableData` | as the rows of `NSData`, on a mutable receiver: G12, G13, Q2, Q5, H1, R2 | H3 | K4, M9 |
| `NSDate.init()`, `now`, `timeIntervalSinceNow`, `init(timeIntervalSinceNow:)`, the class property `timeIntervalSinceReferenceDate` | T11 | T11 (negative offset) | T11 (against `Date()`) |
| `init(timeIntervalSinceReferenceDate:)`, the instance property | T1 | T1 (0, 1e-9, 1e15), T2 | T13, B6 |
| `init(timeIntervalSince1970:)`, `timeIntervalSince1970`, `NSTimeIntervalSince1970` | T3 | T3 (0, -0.1) | X4 |
| `init(timeInterval:since:)`, `init(timeInterval:sinceDate:)`, `addingTimeInterval(_:)`, `addTimeInterval(_:)` | T4 | T4 (0) | T13, K3, K5, K8 |
| `timeIntervalSince(_:)` | T5 | T5 (itself, 1e-7) | T13 |
| `compare(_:)` | T6 | T6 (1e-9, NaN) | X2, B9, T13 |
| `NSDate.isEqual(to:)`, `NSDate:Equatable`, `NSDate:NSObjectProtocol` | T7 | T7 (NaN) | T8, B10, X4 |
| `earlierDate(_:)`, `laterDate(_:)` | T9 | T9 (equal, NaN) | T13 |
| `distantFuture`, `distantPast` | T10 | S4 | B6 |
| `NSDate.description`, `description(with:)`, `NSDate:CustomStringConvertible`, `NSDate:CustomDebugStringConvertible`, `NSDate:CVarArg` | S1, S2, S7 | S3, S4, S5 | S6, S8, T13 |
| `NSDate:Hashable` | H5 | H5 (negative, fraction) | H4, X4 |
| `NSDate:NSCopying`, `NSDate.init(coder:)`, `NSDate:NSCoding`, `NSDate:NSSecureCoding` | T12, R2 | R1 | T13 |
| `NSDate:Sendable`, `NSDate:SendableMetatype`, `NSMutableData:Sendable`, `NSMutableData:SendableMetatype` | K4 | K4 | K4 |
| the legacy members of `NSDate`, `customPlaygroundQuickLook` | S9, S10 | S9 (`""`) | K5 |
| the eight conformances of each option set | O4 | O4 (0, unknown bit) | O2, O3 |
| the bridges (`as`, the 16 entries without a compile probe) | B1, B2, B6 | B1 (0, 14, 15), B6 (extremes) | B3, B4, B5, B7, B8 |

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named.

- R2. The keyed recording decoder trials yielded no request logs. To distinguish
  the `NS.bytes` call from the `NS.data` archive field, observe a successful
  `NSKeyedUnarchiver` decode of [7, 0, 255] with the byte requests logged.
  [NSCoding Y18](NSCoding.md) records a successful custom reader with
  `NS.data` absent. Nashi checks for `NS.data`, reads that field when
  present and otherwise reads `NS.bytes` followed by `NS.zeroing`.
  Try a missing payload, valid bytes with a preexisting error, and a true
  zeroing flag. Nashi returns nil for a missing payload or coder error
  and copies the bytes regardless of the flag.
- N1. The exceptions the pages document: a range not inside the bytes in `getBytes(_:range:)`,
  `subdata(with:)` and the search range of `range(of:options:in:)` (D10, D12, D13); a range
  whose location lies beyond the length in `replaceBytes(in:withBytes:)` and
  `resetBytes(in:)` (D22, D24); the subscript of G13 at or beyond `endIndex`. Swift cannot
  catch them. Inputs: the bytes 1 to 5 with the range (4, 2), and with the location 6.
- N2. Buffers shorter than the stated length (`init(bytes:length:)` with a length above the
  buffer, `getBytes` into a buffer too small, `append(_:length:)` beyond the buffer): the
  pages make them the caller's error, and the result is memory outside the probe.
- N3. Negative lengths other than C8 and M3: `init(bytes:length:)`, the setter of `length`,
  `init(length:)`, `append(_:length:)`. Inputs: -1 in each.
- N4. The value of `bytes` and of `mutableBytes` for an empty object (D9, D20), and any
  address: host state (R67). Inputs: whether the pointer of `NSData()` equals that of
  another empty object.
- N5. Sizes that cost memory or time: the 8-exabyte limit (D1), a capacity near `Int.max`,
  page rounding above four pages (D7), whether a large read is mapped (D32) and what happens
  to mapped data when its file is changed or removed. Inputs: `NSMutableData(length:)` with
  `Int.max`; a mapped read followed by a truncation of the file.
- N6. What depends on the user's settings or the host's locale: the two natural-language
  members, `description(with:)` given a dictionary, the text of `customPlaygroundQuickLook`,
  `description(withCalendarFormat:timeZone:locale:)` with a `nil` zone, and any
  `localizedDescription` of an error. Inputs: each under a fixed set of defaults, which a
  probe cannot set.
- N7. Identity of `NSDate` objects (`NSDate(timeIntervalSinceReferenceDate: 0) === ` another
  of the same interval, `copy() === ` the receiver, `addingTimeInterval(0) === ` the
  receiver, which object `earlierDate(_:)` answers on a tie): it may follow how the host's
  architecture represents small objects, and D40's "the receiver" is not visible through the
  `Date` the member returns.
- N8. File cases outside group F: a URL that is not a file URL in the reading and writing
  members (it could reach the network, R20); relative paths and a tilde (they depend on the
  working directory and the home directory); permissions, a full disk, a symbolic link as the
  destination, a write interrupted in the middle (D29's guarantee), what the protection
  options do on a locked device, and every error they would produce.
- N9. Concurrency: reading one `NSData` or `NSDate` from several threads, and changing an
  `NSMutableData` while another thread reads it.
- N10. `mutableCopy()` sent to an `NSDate` (the class does not adopt `NSMutableCopying`), and
  a `nil` passed through Objective-C where a `Date` or `Data` parameter is not optional
  (D39's undefined case): neither can be written in a Swift probe without ending the process
  or leaving the public API.
- N11. The compression members and SensorKit members ("Not in this area").
- N12. The unit to which `NSDate.description` rounds before it cuts to the second (S3) within
  the bracket the goldens leave, at least 0.8 and below 1.2 milliseconds: a unit of exactly
  one millisecond against another in that bracket (for example 1.024 milliseconds). Inputs
  that would settle it: the intervals 0.99955 and 0.99945, each alone; 0.99955 prints the
  second 1 when the unit is at least 0.9 milliseconds, 0.99945 prints the second 0 when it is
  below 1.1 milliseconds.

- N13. The exact interval at which `NSDate.description` turns from text to the empty string
  (S5), within the brackets the `s5_bound_` goldens leave, (1e14, 1e15) and (-1e15, -1e14):
  inputs halving each bracket, each alone, settle it (2e14, 5e14 and -2e14, -5e14 first).
- N14. What zero bytes do to `NSData.hash` beyond the H3 goldens (empty, one 0 and two 0s hash
  alike; 7, 8 and 7, 8, 0 differ): the hashes of 0, 0, 0 against empty, of 1 against 1, 0 and
  of 0, 1 against 1 settle whether zeros are skipped only when every byte is 0.
- N15. Equality of a date that is not a number with one that is: T6 and T7 record only that two
  NaN dates are equal and that `compare(_:)` gives `.orderedSame` with NaN on either side. Nashi
  answers not equal, as D39 asks for exactly equal dates and D17 for equal hashes. Input: the
  NaN date and the date 1.0, `isEqual(to:)` both ways.
- N16. `ignoreUnknownCharacters` beyond the texts of E6, whose goldens fit this rule: the
  characters of the alphabet and `=` must make whole groups of four, `=` stands for six zero bits,
  and one or two `=` at the very end take away the bytes they pad. Open: `====`, `Q===` (Nashi:
  `nil`, more padding than a group can have), `QQ=Q` (Nashi: the bytes 65, 0, 16).
- N17. `replaceBytes(in:withBytes:length:)` with a range that begins inside the bytes and ends
  past them, or begins past them; D23 names neither. Nashi replaces what is there of the first and
  ends the process for the second, as D22 has it for `replaceBytes(in:withBytes:)`. Inputs: the
  bytes 1 to 5, the ranges (3, 4) and (6, 0) with 2 bytes.
- N18. `init(bytesNoCopy:length:deallocator:)` with the deallocator `nil` on a buffer from
  `malloc`: whether the object frees it. Nashi leaves it to the caller, since D4 names freeing only
  for the two other forms. Input: whether the buffer is still allocated after the object is gone,
  which a probe cannot read; a memory tool of the simulator would show it.
- N19. `NSDate.description(with:)` with an object that is neither a `Locale` nor an `NSLocale`
  (N6 has the dictionary): Nashi does not implement it.
- N20. A subclass of `NSDate` that overrides `init(timeIntervalSinceReferenceDate:)` and not the
  property: Nashi's base property answers the time at which `init()` ran. Input: the subclass of
  T13 without its second override, the property of one made with 10, compared with 10.
- N21. Which function of the interval `NSDate.hash` is. The H5 goldens rule out the truncation,
  the floor and the bit pattern, and leave many others; no source cited here names one. Nashi
  answers the hash of the `NSNumber` of the interval, a choice that fits them. Input: for each of
  the intervals 1, 1.25, 1.75, -1.25, 86400 and 700000000.5, whether the hash of the date equals
  that of `NSNumber(value:)` of the same `Double`; where it does not, the hash itself.

## Ended the process

The original C8, M3 and F5 cases ended the oracle host's process on the area's first run (`nashi-probe-author.md`
R64, `nashi-spec-author.md` R66). The precondition is stated as a property of the receiver and the
inputs, and the probes named bound the case. The other calls marked "May end the process" (C2, G3,
G6, G11, M4, M5, M6, T2, T6, T9, S5, B6) did not end it and have goldens.

- R2. In the later recording coder run, `r2_coder_decode_keyed_bytes`,
  `r2_coder_decode_keyed_empty`, `r2_coder_decode_keyed_missing` and
  `r2_coder_decode_keyed_mutable` ended the process and were discarded
  without goldens. The custom coder offered [7, 0, 255],
  empty data or no value to `NSData(coder:)`, and [7, 0, 255] to
  `NSMutableData(coder:)`. No request or failing precondition is isolated.
  The secure round trip in `r2_nsmutabledata` succeeds.
- C8. `NSMutableData(capacity: -1)`, the class itself (probe `c8_capacity_negative`, removed).
  Precondition: the capacity is not negative; the parameter is an `Int`, no page gives a
  meaning to a negative one, and the class takes it as an unsigned count far above the size
  limit of D1. Bounded by `c8_capacity_0` (the nearest input, 0), `c8_capacity_16` and
  `c8_capacity_100000`.
- M3. `increaseLength(by: -1)` on an `NSMutableData` of the five bytes 1 to 5 made with
  `init(bytes:length:)` (probe `m3_increase_negative`, removed). Precondition: the extra length
  is not negative; it is taken as an unsigned count far above the size limit of D1. Bounded by
  `m3_increase_0` (the nearest input, 0), `m3_increase_3` and `m3_increase_on_empty`; the
  setter of `length` (M2) is the way to shrink.
- F5. `write(toFile:options: [.atomic, .withoutOverwriting])` of an `NSData` of three bytes onto
  a missing file in an empty directory (probe `f5_atomic_without_overwriting_missing`,
  removed). Precondition: the options do not hold `.atomic` and `.withoutOverwriting`
  together, whatever the destination. Bounded by `f5_atomic_missing` (`.atomic` alone, the same
  receiver and destination, one step short) and `f5_without_overwriting_missing`
  (`.withoutOverwriting` alone).
- T13. A subclass of `NSDate` of the probe whose override of `init(timeIntervalSinceReferenceDate:)`
  forwards to `super.init(timeIntervalSinceReferenceDate:)`, constructed with the interval 10
  (all nine public `t13_subclass_` probes in their first form). Precondition: a subclass's
  initializer does not forward to NSDate's own `init(timeIntervalSinceReferenceDate:)`, which
  is abstract; D45 asks the subclass to override it. The probes were repaired, not removed: the
  initializers now end in `super.init()`, the nearest form, and `t13_subclass_declared` stands
  one step short of the construction. The oracle's second run made the subclass of that form
  and answered every T13 probe (T13).

## Probes

What the probe files of the area hold; nothing here is a statement about Apple's behavior.

- Public probes are in `conformance/probes/Foundation/ValueClasses/`: 183 compile probes
  (170 named by this area's entries and 13 for shared declarations) and 606 other probes
  (789 in all). The oracle's first
  run refused 17 compile probes and 11 probes that called the refused spellings, and ended its
  process on three calls; those 31 probes were removed ("What the oracle's build refused",
  "Ended the process"). After that run the area gained the lengths 25 to 31 of G12, thirteen
  fractions of S3, `f5_atomic_missing` and `t13_subclass_declared`, and the nine T13 probes
  took the form of "Ended the process"; the oracle's second run answered all of them. After the
  second run the area gained the fractions 0.9996, 0.99996 and 0.999996 of S3, ten times and
  locales of S7, `.withoutOverwriting` into a missing directory (F4), four throwing reads of a
  missing file (F6), `completeFileProtection` with `.atomic` and into a missing directory (F9),
  and the `NSMutableData` receivers of G5, G13 (two), B7 and S8; the oracle's third run
  answered all 25. After the third run the area gained ten probes of G12
  (`debugDescription` over the lengths 0, 4, 5, 8, 9, 24, 25, 100 and 1024, with a mutable and two
  bridged receivers); the oracle's fourth run answered all ten. After that run the area gained the fifteen `s5_bound_`
  probes and four H3 probes (`h3_empty_vs_one_zero`, `h3_empty_vs_two_zeros`,
  `h3_one_zero_vs_two_zeros`, `h3_mutable_zero_append_nonempty`); the oracle's fifth run
  answered the fifteen `s5_bound_` probes and its sixth run the four H3 probes. After the sixth run the area gained six probes of C4 and thirteen
  of F4, F5 and F7 with a file URL; the oracle's seventh run answered all of them but
  `f7_url_write_then_read`, whose source did not build: it passed an `NSData` where
  `isEqual(to:)` takes `Data`. With the cast `as Data` written, the oracle's eighth run answered
  it, and it passes on Linux against the toolchain's Foundation. The subsequent oracle run
  answered `compile_func_NSTemporaryDirectory`, and a later run answered both K12 probes
  of the path and directory URL (formerly N22). The later R2 run added six recording
  encoder and four unkeyed decoder goldens. Each non-compile probe's name begins with the
  item it observes in lower case (`g8_`, `s3_`), and each case an item lists has its own probe;
  every item of "Unspecified" has at least one public probe whose inputs make the answers it
  leaves open differ (`nashi-probe-author.md` R59), except E8 and S9, whose members do not
  build, and the inputs that ended the process (C8 with -1, M3 with -1, F5 with both options, and R2), which that
  section answers: K (20, beside the compile probes, which hold K1 to K6, K12 and the
  declarations of K8), C (31), G (85), Q (21), H (25), M (43), E (53), F (69), O (32), T (84), S (72),
  B (51), R (15) and X (5). The 22 raw values of O1 are each in a public probe of their
  own (R68), as are the four old option names of O2, so that a name that does not build fails
  nothing else; `completeFileProtectionWhenUserInactive` is kept apart from the other four
  constants of O3 for the same reason. Every call marked "May end the process" is alone in a
  public probe, after nothing else of its case.
- Two readings differ from the wording of their items. G2 with the length 8: the bytes past the
  object's length are not recorded, since they could be memory outside the object; the probe
  records the bytes copied and whether the rest of the buffer still holds 0xAA, which tells the
  two open answers apart. G5's stop flag is set on an `NSMutableData` built by three appends,
  the receiver most likely to be held in more than one region; the number of calls is recorded
  whatever the layout.
- The holdout, in `conformance/holdout/Foundation/ValueClasses/`, holds 184 probes (19.11% of
  the 963 probe files of both sets): 54 compile probes that reach a declaration in another form than its public compile probe
  (an unapplied reference, a key path, an option-set literal, an existential metatype), and 130
  probes of the groups K (1), C (8), G (18), Q (8), H (7), M (14), E (13), F (13), O (3),
  T (18), S (9), B (13), R (2) and X (3). Each holdout probe has a public probe that observes the
  same case of the same item with other inputs (`nashi-probe-author.md` R60), as the files show: S7
  has public probes for en_US, fr_FR and ja_JP at morning, afternoon, noon and midnight times and
  in other months and weekdays; F has public probes for `.withoutOverwriting` into a missing
  directory, mapped reads of a missing file, a missing file in a missing directory, and a
  protection option alone, combined with `.atomic` and into a missing directory; the mutable
  receiver has public probes of G5 and G13 without stop, of B7 and of S8. No item and no case
  is observed by the holdout alone, and no call marked "May end the process" is in the holdout. The holdout has
  a probe in every group but not of every item: C2, C6, E8, F2, F11, G11, K7, K8, K9, K10, O1,
  O2, R1, S5, S9, S10, T2 and X3 have public probes only.
- Built on Linux with the official toolchain's Foundation before the oracle ran (a type check
  of each file alone, not a judge): the compile probes of the members that module lacks or
  spells differently, and the probes that call them, do not build there; the probes that drain
  an `autoreleasepool` (C4, C5, C6) do not build there either. Which of them fail is for the
  Linux results of the run to state, not this memo.

## For the implementer

Not a statement about Apple's behavior.

- `Foundation/ValueClassesSources` supplies the classes in `Sources/Foundation/Data/` and
  `Sources/Foundation/Date/`. `Foundation/CodingMembers` implements the coding methods (ADR-0055).
- `Sources/Foundation/ValueTypes/Essentials/TemporaryDirectory.swift` returns swift-foundation's
  [String.temporaryDirectoryPath](https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/String/String+Path.swift),
  the same path [FileManager](https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/FileManager/FileManager+Directories.swift)
  uses to construct its temporary directory URL. That implementation supplies the trailing
  slash on Linux (K12).
- `NSMutableData.init(capacity:)` and `init(length:)` are designated initializers, as their
  pages show them (without `convenience`), so a subclass can chain to them; the class therefore
  overrides every initializer of `NSData`, which a subclass of it inherits in turn.
- The members that take a URL have no selector on the target until `URL` has its class there
  (`NSURL`), nor have `compare(_:)` and the members that take a block.
- The documented exceptions of N1 are preconditions the pages state; an implementation traps
  on them as the pages word them (a range not inside the bytes, a location beyond the
  length), never on the inputs of a probe (PROMPT.md §2.3 item 1).
- The goldens of the area answer the items of "Unspecified" their probes observe; the items
  above that say "Answer" restate the ones this memo needed to settle, T13, the cut of G12 at
  25 bytes and the rule of S3 among them; the unit of S3's rounding is at least 0.8 and below
  1.2 milliseconds, and which unit in that bracket is open (N12). The statements that rest on the open source alone (D15, D44, D47 to
  D50) are checked by the goldens of B, G12 and S10; where a source and a golden disagree the
  golden decides.
- The bridge entries (`_ObjectiveCBridgeable` on `Data` and `Date`, the custom `AnyHashable`
  form on the classes) are in `api-docs` so that the unit that declares them finds them
  there; the file that implements them names [OSS-D] and [OSS-T] (PROMPT.md §2.3a).
