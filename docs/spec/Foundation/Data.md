<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Data

Spec memo for the value type `Data` with its nested types `Data.Deallocator` and `Data.Iterator`
(PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page; nothing is
quoted. "Unspecified" marks what the pages do not say; each such item names the public probe
that asks the oracle. Probe names are relative to `conformance/probes/Foundation/Data/`; holdout
probes are counted but never named here (PROMPT.md §7.4), so an item may have more probes than it
lists. The pinned oracle is iOS 26.2 (`oracle/ORACLE_ENV.json`).

`Foundation/Data` was written as a baseline area (PROMPT.md §7.6): a memo, `api-docs`
entries, probes and goldens, judged against the toolchain's Foundation on Linux. Since 2026-12-07
it is an area of the Nashi target. There the value type is the `Data` of Apple's swift-foundation,
vendored under `ThirdParty/swift-foundation` (ADR-0041), built without the Objective-C layer, and
what the area needs beyond it is under `Sources/Foundation/Data/`. "What Nashi declares" lists
the declarations and "How Nashi implements it" what they do, "Observed" states what the public
goldens answered where the vendored sources answer otherwise or not at all, "N: asked with the
declarations" lists the points the declarations raised, and "Answered by the oracle run" gives
the answers the public goldens recorded for them (2026-12-08). The sections written for the baseline
("Linux, before the oracle" among them) are kept as the record of that run.

## Sources

Fetched 2026-11-24 from developer.apple.com, one page at a time, 1.5 seconds apart. Every member
page is `https://developer.apple.com/documentation/foundation/data/<suffix>`; the exact URL of
each symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Page |
|---|---|
| [D] | https://developer.apple.com/documentation/foundation/data |
| [init] | `init()`, `init(capacity:)`, `init(count:)`, `init(repeating:count:)`, `init(bytes:count:)`, `init(buffer:)-75sng` (immutable buffer), `init(buffer:)-6xgv4` (mutable buffer), `init(bytesnocopy:count:deallocator:)`, `init(_:)-2r3sw` (contiguous bytes), `init(_:)-53ewf` (Data), `init(bytes:)-5krj4` (Array), `init(bytes:)-9othw` (ArraySlice), `init(bytes:)-5s0rs` (any sequence, deprecated), `init(referencing:)` |
| [dealloc] | `deallocator` and its case pages `deallocator/custom(_:)`, `deallocator/free`, `deallocator/none`, `deallocator/unmap`, `deallocator/virtualmemory` |
| [b64] | `init(base64encoded:options:)-654f` (String), `init(base64encoded:options:)-1g88z` (Data), `base64encodedstring(options:)`, `base64encodeddata(options:)`, `base64encodingoptions`, `base64decodingoptions` |
| [file] | `init(contentsof:options:)`, `write(to:options:)`, `readingoptions`, `writingoptions` |
| [props] | `count`, `startindex`, `endindex`, `index`, `indices`, `index(after:)`, `index(before:)`, `description`, `debugdescription` |
| [span] | `span`, `bytes`, `mutablespan`, `mutablebytes` |
| [sub] | `subscript(_:)-8kg64` (index), `subscript(_:)-6lc96` (Range), `subscript(_:)-59z5z` (generic) |
| [mem] | `withunsafebytes(_:)` (typed, deprecated), `withunsafemutablebytes(_:)-7ac1g` (typed, deprecated), `withunsafemutablebytes(_:)-79c12` (raw), `copybytes(to:count:)`, `copybytes(to:from:)-8qk4r` (pointer), `copybytes(to:from:)-4o6zj` (buffer) |
| [append] | `append(_:)-vjwy` (Data), `append(_:)-xtlw` (buffer), `append(_:count:)`, `append(contentsof:)-2ebzw` (sequence), `append(contentsof:)-xeqk` (contiguous bytes), `reservecapacity(_:)` |
| [replace] | `resetbytes(in:)`, `replacesubrange(_:with:)-9u7ry` (collection), `replacesubrange(_:with:)-21ouz` (contiguous bytes), `replacesubrange(_:with:)-9nzh` (buffer), `replacesubrange(_:with:count:)` |
| [find] | `range(of:options:in:)`, `searchoptions` |
| [cut] | `advanced(by:)`, `subdata(in:)` |
| [iter] | `makeiterator()`, `iterator`, `enumeratebytes(_:)` (deprecated) |
| [eq] | `==(_:_:)`, `hash(into:)` |
| [groups] | the six pages `<protocol>-implementations` that [D] lists under "Default Implementations", and `withunsafebytes(for:_:)` |
| [CB] | https://developer.apple.com/documentation/foundation/contiguousbytes and `contiguousbytes/withunsafebytes(_:)` |
| [DP] | https://developer.apple.com/documentation/foundation/dataprotocol with `regions-swift.property`, `regions-swift.associatedtype`, `firstrange(of:)`, `firstrange(of:in:)`, `lastrange(of:)`, `copybytes(to:)-3mk27`; https://developer.apple.com/documentation/foundation/mutabledataprotocol with `resetbytes(in:)` |
| [NS] | https://developer.apple.com/documentation/foundation/nsdata , https://developer.apple.com/documentation/foundation/nsmutabledata , and below `nsdata/`: `readingoptions`, `writingoptions` with `atomic` and `withoutoverwriting`, `base64encodingoptions` with its six constants, `base64decodingoptions` with `ignoreunknowncharacters`, `searchoptions` with `backwards` and `anchored` |
| [NSm] | fetched 2026-12-07, one page at a time, 1.5 seconds apart, as the page data the site renders (`https://developer.apple.com/tutorials/data/documentation/foundation/<path>.json` for the page `https://developer.apple.com/documentation/foundation/<path>`): `nsdata`, `nsmutabledata`, `nsdata/init(bytes:length:)`, `nsdata/length`, `nsdata/bytes`, `nsmutabledata/replacebytes(in:withbytes:)`, `nsmutabledata/append(_:length:)`, `nsdata/readingoptions`, `nsdata/writingoptions`, `nsdata/base64encodingoptions`, `nsdata/base64decodingoptions`, `nsdata/searchoptions` |
| [SF] | Apple's swift-foundation at the release `ThirdParty/swift-foundation/VERSION` names (https://github.com/swiftlang/swift-foundation, commit 5fa10afe2b806f979c8a888e8bdeef0b321bf33c), the files of `Sources/FoundationEssentials/Data/`: `Data.swift`, `Data+Bridging.swift`, `Data+Deprecated.swift`, `Data+Reading.swift`, `Data+Base64.swift`, `Data+Searching.swift`, `Data+WritingOptions.swift`, and `Representations/DataStorage.swift`, `Data+Inline.swift`, `Data+LargeSlice.swift`, `Data+Representation.swift`; read in the vendored copy |
| [OV] | the Foundation overlay as Apple published it, https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/Data.swift , fetched 2026-12-07 |
| [req] | https://developer.apple.com/documentation/foundation/referenceconvertible/referencetype (fetched), and the requirement pages under https://developer.apple.com/documentation/swift/ that the earlier Foundation memos cite and whose declarations are the same for every type: `customreflectable/custommirror`, `encodable/encode(to:)`, `decodable/init(from:)`, `iteratorprotocol/next()` |

Facts that come from the oracle and not from a page are marked "Oracle observation" where they
stand. Where a golden and a page disagree, the golden decides (PROMPT.md §3).

## Scope

- In: the struct `Data`; its aliases `Index`, `Indices`, `ReadingOptions`, `WritingOptions`,
  `Base64EncodingOptions`, `Base64DecodingOptions`, `SearchOptions`; the enum `Data.Deallocator`
  with five cases; the struct `Data.Iterator`; 17 initializers, 9 properties, 3 subscripts,
  28 methods, and `==`, which are the symbols [D] lists; the documented conformances; and the
  requirement members named below. `api-docs/Foundation.json` lists them under the area
  `Foundation/Data`: 102 entries from the baseline (73 symbols with a page under [D],
  20 conformances, 7 requirement members without one, and the two reference classes) and
  17 added on 2026-12-07 and 2 on 2026-12-08 at the end of the file, which "What Nashi declares"
  names.
- Requirement members, recorded with `requirementOf`: `withUnsafeBytes(_:)` with a raw buffer
  pointer (`ContiguousBytes`, [CB]; [D] lists only the deprecated typed form under that name),
  `regions` (`DataProtocol`, [DP]), `customMirror`, `encode(to:)`, `init(from:)`,
  `ReferenceType` (`NSData`), and `Iterator.next()`. `hash(into:)`, `==`, `description`,
  `debugDescription`, and `makeIterator()` have pages under [D] and are ordinary entries.
- Overloads share a `name` in `api-docs` (`init(_:)`, `init(bytes:)`, `init(buffer:)`,
  `init(base64Encoded:options:)`, `append(_:)`, `append(contentsOf:)`,
  `replaceSubrange(_:with:)`, `copyBytes(to:from:)`, `withUnsafeBytes(_:)`,
  `withUnsafeMutableBytes(_:)`, `subscript(_:)`); an entry is identified by `name` together with
  `declaration` and `url`.
- Deprecated, per their pages from Swift 5.0 on (recorded with `deprecatedAt` `Swift`): the typed
  `withUnsafeBytes(_:)`, the typed `withUnsafeMutableBytes(_:)`, `enumerateBytes(_:)`, and the
  generic `init(bytes:)`. They are still declared, so they have compile and behavior probes.
- The declarations of `replaceSubrange(_:with:)` (collection) and `append(contentsOf:)`
  (sequence) carry an `@abi` attribute on their pages; `api-docs` keeps the declaration as the
  page shows it.
- `NSData` and `NSMutableData` are in `api-docs` as types whose members are not all transcribed
  (`membersTranscribed: false`), because `ReferenceType` and `init(referencing:)` name them.
  Since 2026-12-07 the five members the probes of this area call to observe what `Data` did are
  entries of this area ([NSm]): `NSData.init(bytes:length:)`, `length`, `bytes`, and of
  `NSMutableData` `replaceBytes(in:withBytes:)` and `append(_:length:)`; so are the conformances
  of `NSData` to `NSCopying` and `NSMutableCopying`, which `ReferenceType` and the page of
  `init(referencing:)` rest on, and the five option sets as names below `NSData` (type level
  only). Every other member of the two classes, the conformances of `NSData` to `NSCoding`,
  `NSSecureCoding`, `DataProtocol` and the collection protocols ([NSm]), and the constants of
  the option sets as members of the `NSData` types belong to an area of their own.
- Out: the members `Data` gets from default implementations of the protocols it conforms to and
  that [D] does not list (`first`, `filter`, `sort`, `removeFirst`, `firstRange(of:)`, the generic
  `resetBytes(in:)`, the other `copyBytes` forms of [DP], ...). Probes named `collection_*`,
  `first_range_*`, `last_range_*`, and `reset_bytes_generic_closed_range` use them as the
  interaction case, because [D] says the content can be filtered, sorted, and iterated.
- Out: `withUnsafeBytes(for:_:)` and the conformance to `Attachable` ([groups]); they need the
  `Testing` module. Out: the conformances to `CKRecordValueProtocol`,
  `CVAttachmentValueRepresentable`, and `Transferable`, which belong to CloudKit, Core Video, and
  Core Transferable.
- Not in `api-docs`: `Copyable`, `Escapable`, and `SendableMetatype`, which [D] lists under
  "Conforms To"; the compiler derives them and there is nothing to declare.
- Not used: the constants `base64URLAlphabet` and `omitPaddingCharacter` of
  `NSData.Base64EncodingOptions`, which their pages give as iOS 26.4, later than the oracle.

## Documented behavior

The type [D]
- A buffer of bytes in memory with value semantics, bridged to `NSData` and its mutable subclass
  `NSMutableData`, with which it is interchangeable toward Objective-C APIs.
- It can be made empty or with content, bytes can be added and removed, the content can be
  filtered, sorted, compared, cut into subranges, and iterated.
- Declared `@frozen struct Data`, iOS 8.0. Conforms to `RandomAccessCollection` (so
  `BidirectionalCollection`, `Collection`, `Sequence`), `MutableCollection`,
  `RangeReplaceableCollection`, `DataProtocol`, `MutableDataProtocol`, `ContiguousBytes`,
  `Equatable`, `Hashable`, `Encodable`, `Decodable`, `CustomStringConvertible`,
  `CustomDebugStringConvertible`, `CustomReflectable`, `ReferenceConvertible`, `Sendable`.

Creating [init]
- `init()` gives an empty buffer.
- `init(capacity:)` gives an empty buffer too: the count is 0, the capacity is only the size of
  the first allocation, which may happen later, and above four memory pages the amount may be
  rounded up to whole pages.
- `init(count:)` gives that many bytes, all zero. `init(repeating:count:)` gives that many copies
  of one byte.
- `init(bytes:count:)` copies that many bytes from the pointer.
- `init(buffer:)` copies the memory of a buffer pointer, immutable or mutable, of any element
  type; the size comes from the element type and the buffer's count.
- `init(bytesNoCopy:count:deallocator:)` uses the given memory without copying it and frees it by
  the given deallocator. A value that is written while it is not the only reference still copies
  first, and the copy has a deallocator of its own; the page therefore advises to keep such a
  value constant or unshared.
  Oracle observation, against the page: for the small counts first probed (0, 2, 3, 4, and 8
  bytes) iOS 26.2 does copy. The custom deallocator has already run once while the value is
  still in scope (`init_bytes_no_copy_custom_called`, `init_bytes_no_copy_zero_count`), a copy
  that outlives the first value does not delay it (`init_bytes_no_copy_custom_copy_keeps_alive`),
  and a write to the only value does not reach the given memory
  (`init_bytes_no_copy_mutation_unique`). By PROMPT.md §3 that is the behavior for those counts.
  Whether a larger count is kept as the page says, and from which count on, is under "Unspecified".
- `init(_:)` with contiguous bytes that are a sequence of bytes, `init(_:)` with a `Data`,
  `init(bytes:)` with an `Array` or an `ArraySlice`, and the deprecated generic `init(bytes:)`:
  the pages give the declarations and no description.
- `init(referencing:)` wraps an `NSData`: the reference is copied (in the sense of `copy()`), the
  value uses it for all operations, and a later write to the value first takes a mutable copy of
  the reference.

Deallocators [dealloc]
- `.free` frees with `free`, `.unmap` with `munmap`, `.none` does nothing, `.custom` calls the
  given function with a pointer and a size. The page of `.virtualMemory` has no description.

Base-64 [b64] [NS]
- `init?(base64Encoded:options:)` takes the text as a `String` or as UTF-8 bytes in a `Data` and
  returns `nil` when the input is not recognized as valid Base-64. The options default to none.
  `.ignoreUnknownCharacters` makes the decoder skip bytes outside the alphabet, line endings
  included.
- `base64EncodedString(options:)` and `base64EncodedData(options:)` return the encoded text as a
  string and as bytes. The options default to none. `.lineLength64Characters` and
  `.lineLength76Characters` set the longest line, after which a line ending is inserted;
  `.endLineWithCarriageReturn` and `.endLineWithLineFeed` say that this ending includes a
  carriage return or a line feed, and apply when a line length is set.

Files [file] [NS]
- `init(contentsOf:options:)` reads the URL and throws an error of the Cocoa domain when it
  cannot be read. `.mappedIfSafe` and `.alwaysMapped` ask for the file to be mapped into memory,
  `.uncached` asks that it not be kept in the file-system caches; all three are hints.
- `write(to:options:)` writes the bytes to the URL and throws on failure. `.atomic` writes an
  auxiliary file first and then puts it in place of the original; `.withoutOverwriting` fails
  with an error when the file already exists and cannot be combined with `.atomic`.

Size and indexes [props]
- `count` is the number of bytes and can be set.
- `Index` is `Int` and `Indices` is `Range<Int>`. `startIndex` is the first position; `endIndex`
  is the position one past the last byte, which its page says always equals `count`.
- `index(after:)` and `index(before:)` return the following and the preceding index.
- `description` and `debugDescription` are texts for people; the pages do not give them.

Spans [span]
- `span` is a `Span<UInt8>`, `bytes` a `RawSpan`, `mutableSpan` a `MutableSpan<UInt8>`, and
  `mutableBytes` a `MutableRawSpan`; the two mutable ones have a mutating getter. The pages give
  the declarations, an availability from iOS 12.2, and no description.

Subscripts [sub]
- By an index: one byte, readable and writable. By a `Range` of indexes, or by any range
  expression over a fixed-width integer: the bytes of that range as a `Data`, readable and
  writable.

Underlying memory [mem] [CB]
- `withUnsafeBytes(_:)` calls the closure with a raw buffer pointer to the contiguous bytes and
  returns the closure's result; the pointer is valid only during the call, and what the closure
  throws is rethrown.
- The typed forms, which pass an `UnsafePointer` or `UnsafeMutablePointer` to a content type of
  the caller's choice, are deprecated in favor of the raw forms. The mutable form assumes that
  the closure writes.
- `withUnsafeMutableBytes(_:)` with a raw mutable buffer pointer: its page declares typed throws
  (the method throws exactly the error type of its closure). Oracle observation disagrees: the
  compiler of the pinned Xcode rejected a call from a function with a typed `throws`, because the
  call throws `any Error`. By PROMPT.md §7.5 the method is recorded in `api-docs` as rethrowing,
  like the other forms; the clause of the page that lets the result be noncopyable is kept as
  documented and is not confirmed by a probe.
- `copyBytes(to:count:)` copies that many bytes to a pointer, and `copyBytes(to:from:)` with a
  pointer the bytes of a range; neither checks the room at the destination.
- `copyBytes(to:from:)` with a buffer of any element type returns the number of bytes copied.
  Without a range it copies as much as fits; with an empty range it copies nothing and returns
  0; when the range is longer than the buffer's room (its count times the element's stride) only
  the first bytes that fit are copied. A range outside the data is a fatal error.

Adding [append]
- `append(_:)` adds another `Data` at the end, or the bytes of a buffer pointer of any element
  type (size from the element type and the count); `append(_:count:)` adds that many bytes from
  a pointer; `append(contentsOf:)` adds the bytes of a sequence, with one overload for
  contiguous bytes.
- `reserveCapacity(_:)` is the `RangeReplaceableCollection` request to prepare room for that many
  elements; a type may reserve more, less, or nothing.

Replacing [replace]
- `resetBytes(in:)` sets the bytes of the range to 0, and a range that exceeds the data resizes
  it to fit.
- `replaceSubrange(_:with:)` replaces the bytes of the range by those of a collection, of
  contiguous bytes, or of a buffer pointer, and `replaceSubrange(_:with:count:)` by bytes from a
  pointer. The data is resized to hold the whole replacement. The bounds of the range must be
  valid indexes.

Finding [find] [NS]
- `range(of:options:in:)` returns the range where the other data occurs as a run of bytes, or
  `nil`. The search covers the given range, or everything when the range is `nil`; the range must
  lie inside the data. `.backwards` searches from the end; `.anchored` matches only at the start
  of the searched range, or at its end together with `.backwards`.

Cutting [cut]
- `advanced(by:)` returns a new buffer without the first bytes; the amount must be less than the
  count.
- `subdata(in:)` returns a new copy of the bytes of the range.

Iterating [iter] [DP]
- `makeIterator()` returns a `Data.Iterator`, an `IteratorProtocol` and `Sendable` struct that
  advances byte by byte.
- `enumerateBytes(_:)` (deprecated in favor of `regions` and `for`-`in`) calls the closure for
  each contiguous region of bytes with the region, an index, and a flag that stops the
  enumeration when set. Data may be stored in several regions, for instance when it is backed by
  dispatch data.
- `regions` is the collection of contiguous buffers that together make up the whole.

Comparing [eq]
- `==` is true when the two buffers are equal. `hash(into:)` feeds the hasher.

## What the pages say of the reference members [NSm]

- `NSData` is a fixed buffer of bytes as an object and `NSMutableData` its subclass that can
  change; the class inherits from `NSObject` and conforms among others to `NSCopying`,
  `NSMutableCopying`, `NSCoding` and `NSSecureCoding`. In Swift the buffer converts to `Data`.
- `init(bytes:length:)` takes an optional raw pointer and a count and gives an object holding a
  copy of that many bytes; the object returned need not be the receiver.
- `length` is the number of bytes, read-only on `NSData`.
- `bytes` is a pointer to the content, declared as a non-optional `UnsafeRawPointer`. The page
  says it is nil when the length is 0, and that the pointer holds until the object goes away
  or, for a mutable object, until its content changes. The declaration and the sentence about
  nil do not fit together in Swift; see N1.
- `replaceBytes(in:withBytes:)` replaces the bytes of an `NSRange` by bytes from a pointer. The
  range must not go beyond the content; a location outside it raises an exception the page
  names `NSRangeException`; the object is resized when needed. The page does not say how many
  bytes are read from the pointer (N3).
- `append(_:length:)` adds that many bytes from a pointer at the end.
- The five option sets are structs nested in `NSData` with `init(rawValue:)` over `UInt`, and
  conform to `OptionSet`, `Sendable` and `BitwiseCopyable`. The pages give no raw value (N9).
  `NSData.WritingOptions` lists, beside `atomic` and `withoutOverwriting`, the file-protection
  constants and `fileProtectionMask`, whose raw values N9 records; `NSData.ReadingOptions` lists
  three legacy names, not used by this area.

## What Nashi declares

`Sources/Foundation/Data/NSData.swift` and, for `Data.init(referencing:)`, the bridge and
`_toCustomAnyHashable()`, which are adapted from [OV],
`ThirdParty/swift-overlay/Sources/Foundation/DataBridging.swift`; the object a `Data` converts to,
adapted from [SF], is in `ThirdParty/swift-foundation/Sources/Foundation/DataReference.swift`. The 19 entries added to
`api-docs` are these declarations; until 2026-12-08 every body was an unimplemented trap, and "How Nashi implements
it" says what each does since.

- The class `NSData` (`@objc(NSData)`, a subclass of `NSObject`) with `init(bytes:length:)`
  (selector `initWithBytes:length:`), `length`, `bytes`, and the two requirements
  `copy(with:)` and `mutableCopy(with:)` of its conformances to `NSCopying` and
  `NSMutableCopying`, whose traps carry the names `api-docs` already has for the requirements
  (`NSCopying.copy(with:)`, `NSMutableCopying.mutableCopy(with:)`). `init(bytes:length:)` is
  a designated initializer, as [NSm] shows it (without `convenience`), beside the `init()`
  `NSData` overrides from `NSObject`; `NSMutableData` overrides both, so a subclass can chain
  to `super.init(bytes:length:)`. `compile_NSData_init_bytes_length_designated` pins the
  initializer kind: a final subclass of `NSData` whose designated initializer sets a stored
  property and then calls `super.init(bytes:length:)`, with the `required init?(coder:)` that
  Swift asks of such a subclass because `NSData` conforms to `NSCoding` ([NSm]). Its golden
  records that it compiles. The subclass names the class `NSCoder`, which
  `Sources/Foundation/ValueTypes/Essentials/NSCoding.swift` declares as a name only
  (`@objc(NSCoder)`, a subclass of `NSObject`, no member; the members are Foundation/NSCoding's).
- The class `NSMutableData`, a subclass of `NSData`, with `replaceBytes(in:withBytes:)`
  (`replaceBytesInRange:withBytes:`) and `append(_:length:)` (`appendBytes:length:`).
- `NSData.ReadingOptions`, `WritingOptions`, `Base64EncodingOptions`, `Base64DecodingOptions`
  and `SearchOptions` as aliases of the structs of the same names that [SF] nests in `Data`
  where the Objective-C layer is not built. On iOS the direction is the other one: the structs
  belong to `NSData` and `Data` has the aliases ([D], [NSm]). A program cannot tell the
  direction by using the types; what could show it is under N10.
- `Data.Deallocator.virtualMemory` as a static member of the enum. [SF] declares the case only
  where the Darwin C library can be imported, which is not the target, and an extension cannot
  add a case. A `switch` over the deallocator that names every case is therefore not exhaustive
  on iOS without `.virtualMemory` and is exhaustive on the target without it; no probe has such
  a `switch`.
- `Data: ReferenceConvertible` with `ReferenceType = NSData`, `Data.init(referencing:)`, and
  `Data: _ObjectiveCBridgeable` with its four members, which make `as NSData`, `as Data`,
  `as?` and `is` work. The bridging members have no page; their names and types are those of
  [OV] (PROMPT.md §2.3a), recorded in `api-docs` with the URL of that file and an empty
  availability.
- `NSData: _HasCustomAnyHashableRepresentation` with `_toCustomAnyHashable()` (`@nonobjc`),
  which makes an `NSData` in an `AnyHashable` stand for the `Data` it converts to; it has no
  page, and its name and type are those of [OV] (the extension of `NSData` near the end of that
  file), recorded in `api-docs` with that URL and an empty availability (added 2026-12-08).
  `anyhashable_nsdata_equals_data` (N14) observes it.

Not declared, because [SF] already gives it to the target: every other symbol of the area.

## How Nashi implements it

Since 2026-12-08 the area is listed in `conformance/TARGET_AREAS.txt`. What changed in the
vendored sources is listed in `ThirdParty/swift-foundation/README.md` (`data-legacy-abi`,
`data-option-aliases`, `cocoa-error-domain`, `data-nashi-bridging`, `foundation-abi-name`).

- The representation. `Sources/ObjCRuntime/build-frameworks` compiles FoundationEssentials with
  `DATA_LEGACY_ABI`, which upstream's `Package.swift` defines for iOS, and the file of that
  representation is taken from the pinned commit; this gives O1 (inline up to 14 bytes) and O5
  for three bytes. The hash takes at most 80 bytes from the start index of a value that is not
  inline (O2, [OV]), the mirror has `bytes` below 64 bytes (O3, [OV]), and `enumerateBytes(_:)`
  calls the representation's routine (O4, [OV]).
- The option sets are the C types `NSDataReadingOptions`, `NSDataWritingOptions`,
  `NSDataBase64EncodingOptions`, `NSDataBase64DecodingOptions` and `NSDataSearchOptions` of
  Nashi's header `NashiDataOptions.h`, imported as option sets with the Swift names of [NS] and
  the raw values of [SF]; `Data.<Options>` and `NSData.<Options>` are aliases of them (N10).
- `NSData(bytes:length:)` holds its bytes in memory of its own allocated with `malloc`, none for
  an empty object (the other initializers are of `docs/spec/Foundation/ValueClasses.md`), so `bytes` is the null address there (N1); `copy()` is the object itself and
  `mutableCopy()` a new `NSMutableData` with a copy. `NSMutableData` always answers an allocation,
  its `copy()` is a new `NSData` with a copy (N5), `append(_:length:)` adds at the end, and
  `replaceBytes(in:withBytes:)` puts `range.length` bytes from the pointer over the range,
  lengthening the object when the range ends past it (N3); a range whose location is past the
  end, or a negative location or length, ends the process with a message naming
  `NSRangeException`, the exception the page names.
- The conversion to the class follows [SF]'s `Data+Bridging.swift`: an empty value gives one
  shared empty `NSData`, an inline value an `NSData` with a copy of its bytes, any other value a
  new object of the private subclass `__NSSwiftData` that holds the value and answers with the
  bytes of its range in the value's storage; its `copy()` is itself unless the storage was made
  with `.none`. Nashi's module reads the storage through the `package` members of the vendored
  `Data+NashiBridging.swift`.
- The conversions from the class: an `__NSSwiftData` gives back its value when its range starts
  at 0 and a copy of the bytes otherwise; any other object is `init(referencing:)`, which holds
  the reference's `copy()` and reads its bytes as the overlay's
  `__DataStorage(immutableReference:offset:)` does: with no capacity, so that a change that sets
  a byte or resizes copies first (the overlay's rule, [OV]; the simulator does the same for 1000
  bytes, N15 in "Answered by the oracle run"). `NSData` as a key of `AnyHashable` is the `Data` it converts to.
- `Data.Deallocator.virtualMemory` is a `.custom` deallocator whose call is the unimplemented
  trap `Data.Deallocator.virtualMemory`: the value exists, and the target has no Mach
  virtual-memory calls whose memory it would give back.
- `CocoaError` states `_domain` and `_code`, so that `error as NSError` has the domain
  `NSCocoaErrorDomain` and the code of the value, which the `file_*` goldens record (for example
  `file_read_missing`: 260).
- `isEqual(_:)` of `NSData` takes any `NSData`, of either class, and any `Data` (which casts to
  `NSData`), and compares length and bytes (N16); `hash` is the ELF hash (each step shifts the
  sum four bits left, adds the byte, and folds the top nibble back in) of at most the first 80
  bytes, without the length, which gives every value N17's goldens record.

## Observed

What the public goldens (iOS 26.2, `conformance/goldens/Foundation/Data/`) record on the points
where the sources the target builds answer otherwise, or where only a declaration of this unit
can answer. Each line names its golden. These are the 14 probes of the area that
`conformance/PASSING.txt` does not list, and the bridge probes that pass on Linux only because
the toolchain's Foundation has the classes.

O1. Memory given without copying, by count.
- `init_bytes_no_copy_kept_counts`: of the counts 1 to 32, the custom deallocator has not run
  while the value is alive for exactly 15 to 32; for 1 to 14 it has.
- 8 bytes, `init_bytes_no_copy_custom_called`: one call while the value is alive, and the sizes
  passed are `[8]` after the scope. 4 bytes: `init_bytes_no_copy_custom_copy_keeps_alive` one
  call while a copy is alive, the copy still reads `[3, 3, 3, 3]`, one call in all;
  `init_bytes_no_copy_mutation_deallocator_timing` one call after a write and one after the
  scope; `init_bytes_no_copy_mutation_unique` the value reads `[9, 1, 1, 1]` and the given
  memory still starts with 1; `init_bytes_no_copy_small_same_address` the value's bytes are not
  at the given address.
- 1000 bytes: `init_bytes_no_copy_large_same_address` the bytes are at the given address;
  `init_bytes_no_copy_large_custom_called` no call while alive, then one with size 1000;
  `init_bytes_no_copy_large_custom_copy_keeps_alive` no call while a copy lives, one after;
  `init_bytes_no_copy_large_mutation_unique` a write to the only value writes the given memory;
  `init_bytes_no_copy_large_mutation_deallocator_timing` no call after that write, one after
  the scope; `init_bytes_no_copy_large_mutation_shared` a write to a copy leaves the given
  memory and the first value alone and calls nothing while the first value lives.
- A count of 0, `init_bytes_no_copy_zero_count`: the value is empty and the deallocator has run
  once, with size 0.
- Official OSS [SF] gives the rule these fit. The initializer calls the deallocator at once for
  a count of 0; otherwise it makes a storage object around the given memory and hands it to the
  representation. The sources hold two representations, chosen by the compilation condition
  `DATA_LEGACY_ABI`. The one under that condition keeps a value of at most 14 bytes on a 64-bit
  machine (6 on a 32-bit one) inside the value itself, so the storage object is released as
  soon as the bytes are copied out of it and the deallocator runs then, with the given count;
  above that the value holds the storage, the storage runs the deallocator when the last value
  that holds it goes, and a write to a value that holds it alone writes in place. The other
  representation has no such inline form. The goldens put the boundary between 14 and 15,
  which is the first one's.

O2. Hash of a long buffer. `hash_large_differ_in_tail`: two buffers of 200 bytes that differ in
the last byte are unequal and have the same hash value. [OV] states a rule that gives this: a
buffer that is not held inline feeds the hasher its count and at most the first 80 bytes from
its start index, and an inline one its count and all its bytes. [SF] at the pinned commit
feeds the count and every byte, which would make the two hash values differ. Only the one pair
is on record; the number 80 rests on [OV] (N11).

O3. Mirror. `mirror_children_labels_64`: 63 bytes give the children `count`, `pointer`,
`bytes`; 64 bytes give `count`, `pointer`. `mirror_children_labels_large`: 200 bytes give
`count`, `pointer`. `mirror_empty_labels`: an empty value has all three.
`mirror_slice_labels`: for the slice `[2...]` of four bytes, `count` describes itself as `2`
and `bytes` as `[9, 10]`. `mirror_display_style`: `struct`. [OV] gives the `bytes` child below
64 bytes, which is what the goldens show; [SF] at the pinned commit gives it below 256.

O4. `enumerateBytes(_:)` on a slice. `enumerate_bytes_slice_index`: for the slice `2..<5` of the
six bytes 1 to 6 the closure is called once with the index 0 and the bytes `[1, 2, 3]`, the
first three bytes of the buffer the slice was cut from and not the slice's own. The public
method of [SF] passes the slice's own bytes; the storage-level routine of the same sources
(`DataStorage.swift`) builds its buffer from the start of the storage with the smaller of the
range's length and the storage's length, which is what the golden shows. One input is on
record (N12). For values that are not slices: `enumerate_bytes_basic` one call, index 0, all
bytes; `enumerate_bytes_large` one call with 5000 bytes; `enumerate_bytes_empty` one call with
an empty buffer.

O5. A mapped file that is written. `file_read_mapped_then_mutate`: three bytes read with
`.alwaysMapped`, the first then set to 9: the value reads `[9, 2, 3]` and the file, read again,
`[1, 2, 3]`. [SF] maps the file read-only and private for that option where it maps at all, so
the value must have its own copy of the bytes before the write lands; with three bytes the
inline form of O1 already is one. A file of 100 bytes ended the process ("Ended the
process"); the probes that bound it are N13.

O6. Declarations Xcode accepted (each golden records `compiles: true`):
`compile_conformances_Data` (the conformance to `ReferenceConvertible` among twelve),
`compile_ReferenceType` (`Data.ReferenceType.self` is an `NSData.Type`),
`compile_Deallocator_virtualMemory`, `compile_reference_classes` (`NSData` is a class and
`NSMutableData` converts up to it), `compile_init_referencing`, and the five
`compile_typealias_*` probes (a value of `Data.<Options>` is one of `NSData.<Options>` and
back, without a conversion).

O7. The bridge and `init(referencing:)`.
- `bridge_as_nsdata_length`: four bytes `as NSData` have `length` 4 and the last byte reads 4
  through `bytes`. `bridge_slice_as_nsdata`: the slice `1..<4` of 1 to 5 has `length` 3 and its
  `bytes` start at the slice's first byte, 2. `bridge_from_nsdata`: `NSData(bytes:length:)` of
  7, 8 `as Data` reads `[7, 8]`.
- `init_referencing_basic`: the bytes of the reference, `startIndex` 0.
  `init_referencing_empty`: `Data(referencing: NSData())` has a count of 0.
  `init_referencing_mutation_leaves_reference`: after a write and an append to the value it
  reads `[9, 2, 3, 4]` and the reference still has `length` 3 and first byte 1.
  `init_referencing_mutable_source_later_change`: a value made from an `NSMutableData` still
  reads `[1, 2, 3]` after `replaceBytes(in:withBytes:)` put 9 over the reference's first byte,
  and the reference reads 9. That golden is also the one record of `replaceBytes`: a range of
  length 1 at 0 with a pointer to one byte.
- [OV] and [SF] (`Data+Bridging.swift`, the part built only with the Objective-C layer) say
  how: `init(referencing:)` gives the empty value for a length of 0 and otherwise holds a
  `copy()` of the reference; the three conversions from the class are `init(referencing:)`,
  the unconditional one giving the empty value for `nil`; the conversion to the class gives
  for an empty value a plain `NSData()`, and otherwise an object of a private subclass of
  `NSData` over the value's storage and range whose `length` is the range's length, whose
  `bytes` start at the range's lower bound, whose `copy()` is itself unless the storage was
  made with the deallocator `.none`, in which case it is a new `NSData` with a copy of the
  bytes, and whose `mutableCopy()` is an `NSMutableData` with a copy. Under the representation
  of O1 an inline value converts to an `NSData` holding a copy of its bytes. Converting such an
  object back takes its storage when its range starts at 0 and copies the bytes otherwise, so
  that a converted value always starts at index 0. [OV] also makes an `NSData` inside
  `AnyHashable` stand for the `Data` it converts to.

## N: asked with the declarations

Unspecified: confirm with a probe. No golden decides these yet; each names inputs that tell
the open answers apart, and the public probes written for it on 2026-12-07 follow the item. An address is never recorded, only a comparison of two addresses or with
zero as a Bool. Until a golden exists, [SF] and [OV] are the only statement of the behavior and
an implementation follows them (PROMPT.md §3).

- N1. `bytes` of an object of length 0, for `NSData()`, `NSData(bytes: nil, length: 0)`,
  `NSMutableData()` and `Data() as NSData`: record whether `UInt(bitPattern: n.bytes)` is 0.
  [NSm] says nil and declares a non-optional pointer; [SF] returns a fixed non-null placeholder
  from the bridged subclass when the storage has no bytes.
  Also `NSMutableData(bytes:length:)` with a non-nil pointer and length 0, and with a nil pointer
  and length 0 (length and an append of two bytes).
  Probes: `nsdata_bytes_zero_length`, `nsmutabledata_bytes_zero_length`, `bridge_empty_bytes`,
  `nsmutabledata_bytes_length_zero_nonnil_pointer`, `nsmutabledata_init_nil_zero_length_append`.
- N2. `init(bytes:length:)`: that it copies (overwrite the source after the call and read the
  object: old or new bytes); a `nil` pointer with length 0 (`length` 0, or the process ends);
  whether `NSData(bytes: p, length: 3) is NSMutableData`, and the same for
  `NSMutableData(bytes: p, length: 3)`.
  Probes: `nsdata_init_bytes_length_copies`, `nsdata_init_nil_zero_length`, `nsdata_init_class`.
- N3. `replaceBytes(in:withBytes:)`: a range inside the content (3 bytes, range `(1, 2)`, two
  new bytes: the result and `length`); a range that starts inside and ends past the end
  (3 bytes, `(2, 3)`: `length` 5 with the three new bytes, or 3); an empty range at the end
  (`(3, 0)`: unchanged or not); a range whose location is past the end is the exception the
  page names, which ends a process that does not catch it, so only its bounding inputs
  (`(3, 0)`, `(2, 1)`) can be recorded.
  Probes: `nsmutabledata_replace_inside`, `nsmutabledata_replace_past_end`,
  `nsmutabledata_replace_empty_at_end`, `nsmutabledata_replace_last_byte`.
- N4. `append(_:length:)`: three bytes to an empty object and to one with content (`length`
  and the bytes); a length of 0; whether `bytes` of the object compares equal before and after
  an append of 4096 bytes is not asked, since both answers are permitted.
  Probes: `nsmutabledata_append_to_empty`, `nsmutabledata_append_to_content`,
  `nsmutabledata_append_zero_length`.
- N5. Copies of the classes: whether `n.copy()` of an `NSData` made by `init(bytes:length:)` is
  the same object (`===`); whether `copy()` of an `NSMutableData` answers `is NSMutableData`
  with false and keeps its bytes when the original is changed afterwards; whether
  `mutableCopy()` of an `NSData` is an `NSMutableData` whose change leaves the original alone.
  Also `mutableCopy()` of the object a 30-byte slice starting at 10 converts to.
  Probes: `nsdata_copy_identity`, `nsmutabledata_copy_immutable`, `nsdata_mutable_copy`,
  `nsdata_mutable_copy_of_bridged_slice`.
- N6. The object a value converts to: whether `(Data([1, 2, 3]) as NSData) is NSMutableData`,
  for 3 bytes and for 100; whether two conversions of the same empty value give the same
  object (`===`), and the same question for 100 bytes; whether `(d as NSData).copy()` is the
  same object as `d as NSData`, for a 100-byte value made by `Data(repeating:count:)` and for
  one made by `init(bytesNoCopy:count:deallocator:)` with `.none`, where [SF] says the two
  differ.
  Probes: `bridge_result_is_mutable`, `bridge_empty_same_object`, `bridge_large_same_object`,
  `bridge_copy_identity_repeating`, `bridge_copy_identity_no_copy_none`.
- N7. A round trip: `startIndex` and the bytes of `(d[10..<20] as NSData) as Data` for a
  100-byte `d` ([SF]: 0 and the slice's bytes); whether the bytes of `(d as NSData) as Data`
  are at the same address as those of `d` for 100 bytes (taken over or copied).
  Probes: `bridge_round_trip_slice_start_index`, `bridge_round_trip_same_address`.
- N8. What `init(referencing:)` holds: for a 1000-byte `NSData`, whether the value's bytes are
  at the address of the reference's `bytes` (held or copied), and the same for `as Data`; for
  an `NSMutableData` of 1000 bytes, the value's bytes after the reference is changed (the
  3-byte case is on record in O7, where the inline form of O1 would copy in any case).
  Probes: `init_referencing_large_same_address`, `bridge_from_nsdata_large_same_address`,
  `init_referencing_large_mutable_later_change`.
- N9. The raw values of the constants this area uses. They are one number per constant and no
  rule gives them, so the domain is recorded whole (`nashi-probe-author.md` R68): `mappedIfSafe`,
  `uncached`, `alwaysMapped`; `atomic`, `withoutOverwriting`; `lineLength64Characters`,
  `lineLength76Characters`, `endLineWithCarriageReturn`, `endLineWithLineFeed`;
  `ignoreUnknownCharacters`; `backwards`, `anchored`. [SF] states them for its own structs as
  1, 2, 8; 1, 2; 1, 2, 16, 32; 1; 1, 2.
  Probes: `option_raw_values_reading`, `option_raw_values_writing`,
  `option_raw_values_base64_encoding`, `option_raw_values_base64_decoding`,
  `option_raw_values_search`, all public. The file-protection constants of
  `NSData.WritingOptions` (`noFileProtection`, `completeFileProtection`,
  `completeFileProtectionUnlessOpen`, `completeFileProtectionUntilFirstUserAuthentication`,
  `fileProtectionMask`) are declared by Nashi too, so their raw values are recorded whole in
  `option_raw_values_writing_file_protection`, public; no golden of it is on the branch yet.
- N10. Names of types as text: `String(reflecting: Data.self)`,
  `String(reflecting: Data.ReadingOptions.self)` and the same for the other four option sets,
  `String(reflecting: Data.Deallocator.self)`. On the target the value type and the structs
  come from the module `FoundationEssentials`, which described them with its own name until it
  was compiled with the ABI name `Foundation` (2026-12-08); what iOS prints is recorded under
  "Answered by the oracle run".
  Probes: `type_name_data`, `type_name_option_sets`, `type_name_deallocator`.
- N11. The limit of O2: two buffers of 100 bytes that differ only at index 79, and two that
  differ only at index 80 (same hash or not, each); two buffers of 14 bytes that differ in the
  last byte; a slice `10..<110` of a 200-byte buffer against the same slice with the byte at
  index 89 changed and with the byte at index 90 changed (whether the 80 count from the
  slice's start). A "same hash: true" is an answer; "false" for one pair is one too, since two
  different inputs of the hasher collide with negligible chance.
  Probes: `hash_100_differ_at_79`, `hash_100_differ_at_80`, `hash_14_differ_last`,
  `hash_slice_differ_at_89`, `hash_slice_differ_at_90`.
- N12. The buffer `enumerateBytes(_:)` passes for a slice that does not start at 0, beyond the
  one input of O4: the slice `10..<20` of the 40 bytes 0 to 39 (the bytes 0 to 9, or 10 to 19);
  the slice `0..<3` of six bytes; the slice `4..<6` of the slice `2..<6` of the bytes 1 to 6;
  the slice `30..<40` of 40 bytes, where the buffer [SF] describes would end before the
  slice's own bytes begin.
  Probes: `enumerate_bytes_slice_10_20_of_40`, `enumerate_bytes_slice_0_3_of_6`,
  `enumerate_bytes_slice_of_slice`, `enumerate_bytes_slice_30_40_of_40`.
- N13. O5 near the write that ended the process ("Ended the process"): a file of 100 bytes read
  with `.alwaysMapped` or `.mappedIfSafe` and only read (one step short of the write); the same
  file written through a second value while the first still holds the bytes, so that the write
  has to copy; a file of 14 bytes, the inline limit of O1, written in place.
  Probes: `file_read_mapped_100_read_only`, `file_read_mapped_if_safe_100_read_only`,
  `file_read_mapped_100_shared_then_mutate`, `file_read_mapped_if_safe_100_shared_then_mutate`,
  `file_read_mapped_14_then_mutate`.
- N14. `AnyHashable(n) == AnyHashable(d)` and `(n as AnyObject) as? Data` for an `NSData` `n`
  and a `Data` `d` with the same three bytes ([OV]: equal; the bytes).
  Probes: `anyhashable_nsdata_equals_data`, `nsdata_cast_to_data_from_anyobject`.
- N15. `withUnsafeMutableBytes(_:)` on the only value made by `init(referencing:)` or `as Data`
  of an `NSData` of 1000 bytes, which N8 shows reads the reference's bytes in place: whether the
  write through the closure reaches the reference's `bytes` ([OV]'s storage writes in place
  there); and whether `subscript(_:)` set and `append(_:)` on the same values reach the
  reference. `init_referencing_mutation_leaves_reference` has 3 bytes, which O1 holds inline and
  which copy in any case, so it settles nothing for 1000; the probes below do (answered in
  "Answered by the oracle run"). The same with 3 bytes for the closure.
  Probes: `init_referencing_large_subscript_set`, `bridge_from_nsdata_large_subscript_set`,
  `init_referencing_large_append`, `bridge_from_nsdata_large_append`,
  `init_referencing_large_with_unsafe_mutable_bytes`,
  `bridge_from_nsdata_large_with_unsafe_mutable_bytes`,
  `init_referencing_small_with_unsafe_mutable_bytes`.
- N16. `isEqual(_:)` and `hash` (of `NSObjectProtocol`) on two `NSData` objects made apart with
  the same bytes: by the bytes, or by identity as `NSObject` compares. Also with a differing last
  byte, a differing length and two empty objects; between an `NSMutableData` and an `NSData`;
  and an `NSData` with a `Data` of the same bytes.
  Probes: `nsdata_is_equal_same_bytes`, `nsdata_hash_same_bytes`,
  `nsdata_is_equal_different_bytes`, `nsmutabledata_is_equal_nsdata`.
- N17. The value of `hash` (of `NSObjectProtocol`) on an `NSData`: the number for fixed bytes
  (empty, `[1, 2, 3]`, the bytes 1 to 14, the bytes 0 to 99, and an `NSMutableData` of the
  same 100 bytes), and how many bytes it reads: two objects of 100 bytes that differ only at
  index 79, and at index 80; of 14 bytes and of 1000 bytes that differ in the last byte; of 100
  and 101 bytes of the value 1. The pages give no algorithm. A hash of every byte makes all four
  differing pairs differ; one of the first k bytes makes alike the pairs that differ at an index
  of k or more, so the 79, 80 and 1000 pairs tell 80 (as [OV] states for `Data`) from fewer and
  from all; a hash that ignores the length and reads only a prefix makes the 100/101 pair alike.
  Probes: `nsdata_hash_value_small`, `nsdata_hash_value_100`, `nsdata_hash_100_differ_at_79`,
  `nsdata_hash_100_differ_at_80`, `nsdata_hash_14_differ_last`, `nsdata_hash_1000_differ_last`,
  `nsdata_hash_differ_length`.

## Answered by the oracle run

The public goldens recorded these answers to the items of "N" (iOS 26.2). Nashi does what each
records, except where noted.

- N1: `NSData()` and `NSData(bytes: nil, length: 0)` have a null `bytes`
  (`nsdata_bytes_zero_length`), `NSMutableData()` does not (`nsmutabledata_bytes_zero_length`,
  `length` 0), and `Data() as NSData` does (`bridge_empty_bytes`). The sentence of the page
  holds for the immutable class only. `NSMutableData(bytes:length:)` with a non-nil pointer and
  length 0 has a non-null `bytes` too and appends to `length` 1
  (`nsmutabledata_bytes_length_zero_nonnil_pointer`). `NSMutableData(bytes: nil, length: 0)`
  has `length` 0 and, after an append of `[7, 8]`, `length` 2 and the bytes `[7, 8]`
  (`nsmutabledata_init_nil_zero_length_append`).
- N2: the object keeps the old bytes after the source is overwritten
  (`nsdata_init_bytes_length_copies`: `[1, 1, 1]`); a nil pointer with length 0 gives `length` 0
  (`nsdata_init_nil_zero_length`); `NSData(bytes:length:)` is not an `NSMutableData` and
  `NSMutableData(bytes:length:)` is (`nsdata_init_class`).
- N3: `(1, 2)` of `[1, 2, 3]` with `[8, 9]` gives `[1, 8, 9]` (`nsmutabledata_replace_inside`);
  `(2, 3)` with `[7, 8, 9]` gives `[1, 2, 7, 8, 9]`, `length` 5
  (`nsmutabledata_replace_past_end`); `(3, 0)` leaves `[1, 2, 3]`
  (`nsmutabledata_replace_empty_at_end`); `(2, 1)` with 7 gives `[1, 2, 7]`
  (`nsmutabledata_replace_last_byte`). So the method reads `range.length` bytes.
- N4: `nsmutabledata_append_to_empty` `[1, 2, 3]`, `nsmutabledata_append_to_content`
  `[1, 2, 3, 4, 5]`, `nsmutabledata_append_zero_length` `[1, 2]` unchanged.
- N5: `copy()` of an `NSData` is the same object (`nsdata_copy_identity`); `copy()` of an
  `NSMutableData` is not mutable and keeps `[1, 2, 3]` (`nsmutabledata_copy_immutable`);
  `mutableCopy()` of an `NSData` is mutable and its change leaves the original at 3 bytes
  (`nsdata_mutable_copy`). `mutableCopy()` of the object the slice `10..<40` of the bytes 0 to 59
  converts to is mutable, 30 bytes long, first 10; set to 99 it leaves the value's first at 10
  and the object at 30 bytes (`nsdata_mutable_copy_of_bridged_slice`).
- N6: neither 3 nor 100 bytes convert to an `NSMutableData` (`bridge_result_is_mutable`); two
  conversions of the empty value give one object (`bridge_empty_same_object`), of 100 bytes two
  (`bridge_large_same_object`); `copy()` of the converted object is itself for
  `Data(repeating:count:)` (`bridge_copy_identity_repeating`) and is not for `.none`
  (`bridge_copy_identity_no_copy_none`, `copyLength` 100), as [SF] says.
- N7: the round trip of a slice starts at 0 with the slice's bytes
  (`bridge_round_trip_slice_start_index`); of 100 bytes it keeps the address
  (`bridge_round_trip_same_address`).
- N8: `init(referencing:)` and `as Data` of 1000 bytes read the reference's bytes in place
  (`init_referencing_large_same_address`, `bridge_from_nsdata_large_same_address`); a later
  change of a 1000-byte `NSMutableData` reference does not reach the value
  (`init_referencing_large_mutable_later_change`: value 1, reference 9).
- N9: the raw values are those of [SF] (`option_raw_values_*`).
- N10: `Data.self` describes itself as `Foundation.Data` (`type_name_data`), the deallocator as
  `Foundation.Data.Deallocator` (`type_name_deallocator`), and the option sets as the imported
  C types `__C.NSDataReadingOptions`, `__C.NSDataWritingOptions`,
  `__C.NSDataBase64EncodingOptions`, `__C.NSDataBase64DecodingOptions`,
  `__C.NSDataSearchOptions` (`type_name_option_sets`). Nashi gives all three: FoundationEssentials
  is compiled with the ABI name `Foundation` (2026-12-08), its `NotificationCenter` directory is
  left out and its `NSDebugDescriptionErrorKey` is the module's one public constant, so that no
  symbol is both its and Nashi's module Foundation's (`ThirdParty/swift-foundation/README.md`,
  `foundation-abi-name`).
- N11: of 100 bytes, a difference at index 79 changes the hash and one at 80 does not
  (`hash_100_differ_at_79`, `hash_100_differ_at_80`); 14 bytes hash all their bytes
  (`hash_14_differ_last`); the 80 count from a slice's start (`hash_slice_differ_at_89`: differs,
  `hash_slice_differ_at_90`: same), as [OV].
- N12: the one call passes the first bytes of the storage, as many as the slice holds: `0..<3`
  of six gives `[1, 2, 3]` (`enumerate_bytes_slice_0_3_of_6`), `10..<20` and `30..<40` of forty
  give the bytes 0 to 9 (`enumerate_bytes_slice_10_20_of_40`,
  `enumerate_bytes_slice_30_40_of_40`), `4..<6` of `2..<6` gives `[1, 2]`
  (`enumerate_bytes_slice_of_slice`), and `150..<350` of 400 gives 200 bytes starting with 0
  (`enumerate_bytes_slice_150_350_of_400`).
- N13: the first run's probes of a write to a mapped 100-byte file ended the process and were
  removed ("Ended the process"). The probes that bound it: a mapped 100-byte file only read has
  count 100, head `[0, 1, 2]`, last 99, by either option (`file_read_mapped_100_read_only`,
  `file_read_mapped_if_safe_100_read_only`); written while a second value holds the bytes, the
  written value starts `[200, 1, 2]`, the other and the file keep `[0, 1, 2]`, the file 100 bytes
  (`file_read_mapped_100_shared_then_mutate`,
  `file_read_mapped_if_safe_100_shared_then_mutate`); a 14-byte file written in place gives the
  value `[200, 2, ..., 14]` and leaves the file `[1, ..., 14]`
  (`file_read_mapped_14_then_mutate`).
- N14: `anyhashable_nsdata_equals_data` equal; `nsdata_cast_to_data_from_anyobject` the bytes
  `[1, 2, 3]`.
- N15: of 1000 bytes the write through the closure reaches the reference: value and reference
  both have first 9 and last 7, the reference 1000 bytes long
  (`init_referencing_large_with_unsafe_mutable_bytes`,
  `bridge_from_nsdata_large_with_unsafe_mutable_bytes`); of 3 bytes it does not: value
  `[9, 2, 3]`, reference `[1, 2, 3]` (`init_referencing_small_with_unsafe_mutable_bytes`).
  Setting a byte and appending copy first: after `d[0] = 9` the value's first is 9 and the
  reference's 2, both 1000 bytes (`init_referencing_large_subscript_set`,
  `bridge_from_nsdata_large_subscript_set`); after `append(9)` the value is 1001 bytes with first
  2 and the reference 1000 bytes with first 2 (`init_referencing_large_append`,
  `bridge_from_nsdata_large_append`), as [OV]'s storage does.
- N16: by the bytes. Two objects made apart are not identical and are equal both ways
  (`nsdata_is_equal_same_bytes`) with one hash (`nsdata_hash_same_bytes`); a differing last byte
  or length is unequal, two empty objects equal (`nsdata_is_equal_different_bytes`); an
  `NSMutableData` and an `NSData` are equal both ways with one hash, and an `NSData` equals a
  `Data` of the same bytes (`nsmutabledata_is_equal_nsdata`).
- N17: empty 0, `[1, 2, 3]` 291, the bytes 1 to 14 179235518 (`nsdata_hash_value_small`); the
  bytes 0 to 99 192585359 for both classes (`nsdata_hash_value_100`). Of 100 bytes a difference
  at 79 changes the hash and one at 80 does not (`nsdata_hash_100_differ_at_79`,
  `nsdata_hash_100_differ_at_80`); 14 bytes differing last differ
  (`nsdata_hash_14_differ_last`); 1000 bytes differing last share it
  (`nsdata_hash_1000_differ_last`), and so do 100 and 101 bytes of 1
  (`nsdata_hash_differ_length`). The ELF hash of the first 80 bytes, without the length, gives
  all of these, and Nashi computes it.
- The initializer kind of `NSData.init(bytes:length:)`: a designated initializer of a subclass
  chains to it (`compile_NSData_init_bytes_length_designated` records `compiles` true).
- The raw values of the file-protection options of `Data.WritingOptions`: `noFileProtection`
  268435456, `completeFileProtection` 536870912, `completeFileProtectionUnlessOpen` 805306368,
  `completeFileProtectionUntilFirstUserAuthentication` 1073741824, `fileProtectionMask`
  4026531840 (`option_raw_values_writing_file_protection`).

## Unspecified: confirm with a probe

Indexes of slices. No page says whether a `Data` taken from another keeps the other's indexes,
so every member that returns or changes a part is asked:
- A slice by the range subscript: `slice_indexes_kept`; an empty one:
  `subscript_range_empty_start_index`.
- `Data(_:)` of a slice, by the `Data` overload and by the generic one:
  `init_data_of_slice_start_index`, `init_contiguous_of_data_slice_start_index`.
- `subdata(in:)` and `advanced(by:)`: `subdata_start_index`, `advanced_by_start_index`; whether
  they take a slice's own indexes and count from its first byte: `subdata_of_slice`,
  `advanced_by_slice`.
- A slice that is changed in length: `count_set_on_slice_grow`, `count_set_on_slice_lower`,
  `append_data_to_slice`, `reset_bytes_in_slice`, `reset_bytes_in_slice_past_end`,
  `replace_subrange_collection_in_slice`, `replace_subrange_contiguous_slice_target`.
- A match found in a slice: `range_of_in_slice`; the index `enumerateBytes(_:)` passes for a
  slice: `enumerate_bytes_slice_index`.
- `removeFirst()` on a type that is its own slice type: `collection_remove_first_start_index`.
- Whether a slice equals, and hashes like, a buffer with the same bytes and other indexes:
  `equal_slice_and_rebased`, `hash_slice_matches_rebased`.

Edges of the index arithmetic
- What `index(after:)` gives for `endIndex` and `index(before:)` for `startIndex` (a value, or
  the end of the process): `index_after_end_index`, `index_before_start_index`.

Size
- What the new bytes hold when `count` is set higher: `count_set_grow_zero_fills`.
- Assigning through the range subscript a `Data` that is longer or shorter than the range:
  `subscript_range_set_longer`, `subscript_range_set_shorter`.

Memory given without copying. The first goldens settled these items only for counts of at most
8 bytes, at which iOS copies (see "Creating"), so each is asked again with 1000 bytes, where the
answers "always copies" and "keeps the memory" come out differently:
- Whether a custom deallocator runs for a count of 0: `init_bytes_no_copy_zero_count`.
- From which count on the given memory is kept and the deallocator waits for the value to go:
  `init_bytes_no_copy_kept_counts` tries every count from 1 to 32.
- Whether the deallocator of a kept buffer runs only after the value is gone, and with which
  size: `init_bytes_no_copy_large_custom_called`; whether a copy that outlives the first value
  delays it: `init_bytes_no_copy_large_custom_copy_keeps_alive`.
- Whether the value's bytes are at the given address, recorded as a Bool:
  `init_bytes_no_copy_large_same_address`, and for 4 bytes
  `init_bytes_no_copy_small_same_address`.
- Whether a write to the only value writes into the given memory, and whether it already runs
  the custom deallocator: `init_bytes_no_copy_mutation_unique`,
  `init_bytes_no_copy_mutation_deallocator_timing` (4 bytes),
  `init_bytes_no_copy_large_mutation_unique`,
  `init_bytes_no_copy_large_mutation_deallocator_timing` (1000 bytes).
- Whether a write to a copy of a kept buffer leaves the given memory alone and the deallocator
  uncalled while the first value lives: `init_bytes_no_copy_large_mutation_shared`.

Underlying memory
- Whether the raw buffer of an empty `Data`, and of an empty slice, has a base address:
  `with_unsafe_bytes_raw_empty_base_address`, `with_unsafe_bytes_raw_empty_slice`.
- Whether bytes written before the closure of `withUnsafeMutableBytes(_:)` throws stay written:
  `with_unsafe_mutable_bytes_raw_throws`.

Finding and iterating
- A search for an empty `Data`: `range_of_empty_needle`.
- Whether an iterator made before a write gives the old bytes: `iterator_snapshot_after_mutation`.
- Whether `enumerateBytes(_:)` calls its closure for an empty `Data`: `enumerate_bytes_empty`.
- The regions of an empty `Data`: `regions_empty`.

Hashing
- Whether every byte of a long buffer goes into its hash: `hash_large_differ_in_tail` records
  only whether two 200-byte buffers that differ in the last byte hash alike. Hash values
  themselves are never recorded; they differ between processes.

Text and encoded forms
- The text of `description`: `description_basic`, `description_empty`, `description_one_byte`,
  `description_large`; of `debugDescription`: `debug_description_basic`,
  `debug_description_empty`.
- The custom mirror: the labels of its children `mirror_children_labels`, whether a long buffer
  has the same ones `mirror_children_labels_large` and from which length on
  `mirror_children_labels_64`, and its display style `mirror_display_style`. A child that holds
  a pointer is never recorded as text; `mirror_count_child` and `mirror_bytes_child` record only
  the children with those labels, if there are any.
- The form `Data`'s own `encode(to:)` writes: `codable_json_deferred_to_data`,
  `codable_empty_deferred`; the kind of `DecodingError` for another shape and for a number that
  is no byte: `codable_decode_wrong_shape`, `codable_decode_number_out_of_range`.

Base-64
- What counts as valid, beyond "recognized as valid Base-64": the empty string
  `init_base64_string_empty`; missing padding `init_base64_string_missing_padding`; too much
  padding `init_base64_string_excess_padding`; padding in the middle
  `init_base64_string_padding_in_middle`; a line feed without the ignore option
  `init_base64_string_newline_without_option`; the URL alphabet `init_base64_string_url_alphabet`.
- The line ending inserted when a line length is set and no ending is chosen:
  `base64_string_line_length_64`; an ending option without a line length:
  `base64_string_line_ending_without_length`; whether an ending follows output that is exactly
  one line long: `base64_string_exact_line`; both line lengths set at once:
  `base64_string_both_line_lengths`.

Files
- Writing over a longer file without options (truncated or not):
  `file_write_overwrites_existing`.
- The codes of the Cocoa-domain errors: `file_read_missing`, `file_read_directory`,
  `file_write_missing_directory`, `file_write_without_overwriting_existing`.

## Not probed

A probe that ends the process gets no golden (PROMPT.md §7.2), so these stay open; an
implementation may do whatever the documentation permits (PROMPT.md §3):

- A subscript, `subdata(in:)`, `copyBytes`, `range(of:options:in:)`, or `replaceSubrange` with an
  index or range outside the data (the pages call the last three a precondition or a fatal
  error).
- `advanced(by:)` with the count or more, which its page excludes.
- A negative count or capacity in any initializer.
- `resetBytes(in:)` with a range that begins past the end. Oracle observation: the probe
  `reset_bytes_entirely_beyond_end` (three bytes, the range `5..<7`) ended the process in the
  simulator in oracle job `001795521513702-4ac90691`, so it got no golden and was discarded
  (PROMPT.md §7.2 item 5). A range that begins inside the data and ends past it does resize:
  `reset_bytes_beyond_end_grows`.
- `.withoutOverwriting` together with `.atomic`, which [NS] says cannot be combined.
- The deallocators `.unmap` and `.virtualMemory`, which need memory from `mmap` and from the
  Mach virtual-memory calls; they have compile probes only. The same holds for the typed
  `withUnsafeBytes(_:)` on an empty `Data`, whose pointer could only be recorded as an address.
- The names `NSDataReadingOptions` and the other four C types are visible to Swift on the
  target; on iOS the types carry the names below `NSData`. No probe uses the C names.
- Discontiguous storage: no public initializer of `Data` in this area makes a value with more
  than one region, so `enumerateBytes(_:)` and `regions` are observed for contiguous values only.

## Ended the process

Each case below ended the oracle host's process on the area's first run
(`nashi-probe-author.md` R64). The probe was removed; the precondition is stated as a property, and
the probes of N13 bound it.

- `subscript(_:)` set (`mapped[0] = 200`) on a `var` `Data` that is the only value holding the
  bytes of `Data(contentsOf:options:)` with `.alwaysMapped`, and the same with `.mappedIfSafe`,
  of a file of the 100 bytes 0 to 99 that the probe had just written to the temporary directory
  (probes `file_read_mapped_100_then_mutate`, `file_read_mapped_if_safe_100_then_mutate`,
  removed). Precondition: none can be given from the pages, which promise a mutable value for
  every reading option. [SF] maps the file read-only and private, and a value of more than 14
  bytes that is the only holder of its storage writes into it in place, which fits a fault on the
  write. Bounded by `file_read_mapped_100_read_only` and `file_read_mapped_if_safe_100_read_only`
  (one step short: the same read, no write), `file_read_mapped_100_shared_then_mutate` and
  `file_read_mapped_if_safe_100_shared_then_mutate` (the same write while a second value shares
  the bytes), and `file_read_mapped_14_then_mutate` and `file_read_mapped_then_mutate` (the
  nearest counts, held inline).

## Probes

691 probes: 561 public and 130 holdout (18.8%).

- Answering the review: the holdout probe of a 200-byte mapped file written in place was removed
  (it ended the process, "Ended the process"; the 100-byte cases are bounded as listed there);
  six public probes added for N1, N5 and N15 (the holdout probes of N1 and N5 now have public
  counterparts with other inputs).
- The probes added on 2026-12-08 for N13, N15 and N16: twelve public and three holdout. For N9
  and N17: eight public and one holdout.

- Every `api-docs` entry has a compile probe, `compile_*` (PROMPT.md §7.5 item 2), named under
  `compileProbe`; there are 88, all public since `api-docs` names them. A compile probe binds
  the member to a closure, a key path, or a local generic function of the documented type and
  records one value. The 18 conformances of `Data` and three requirement members share
  `compile_conformances_Data`; `Data.Iterator`, its two conformances, and `next()` share
  `compile_type_Iterator`; the two reference classes share `compile_reference_classes`.
- The entries added on 2026-12-07: the five option sets below `NSData` name the
  `compile_typealias_*` probes, which bind both names of each type; the five members of the
  reference classes have one compile probe each (`compile_NSData_*`, `compile_NSMutableData_*`),
  and `compile_NSData_init_bytes_length_designated` adds a second one for the initializer kind;
  the two conformances of `NSData` share `compile_conformances_NSData`. The five bridging
  entries are not public API (their names begin with an underscore), so no probe calls them by
  name (PROMPT.md §2.3a); each compile probe uses the cast the member serves:
  `compile_bridge_as_NSData` (`as NSData`, for the conformance and `_bridgeToObjectiveC()`),
  `compile_bridge_unconditional_from` (`as Data` of an `NSData`),
  `compile_bridge_conditional_from` (`as? Data`) and `compile_bridge_force_from` (`as! Data`).
  For that reason `tools/api-coverage` counts fewer than three behavior probes for them; their
  behavior is observed through the casts by the `bridge_*` probes and N6, N7, N8 and N14.
- The behavior probes of the five reference members, written on 2026-12-07, beside the items of
  "N": `nsdata_init_bytes_length_basic` and `nsdata_init_bytes_length_partial` (normal and a
  length shorter than the source), `nsdata_length_large`, `nsmutabledata_bytes_after_append`,
  `nsmutabledata_replace_then_bridge` and `nsmutabledata_append_after_referencing`
  (interactions with the conversion and with `init(referencing:)`).
- What the compile probes cannot show: a call that fits a documented overload may also fit
  another declaration, so `compile_init_contiguous` builds as well against the sequence
  initializer of `RangeReplaceableCollection`, `compile_resetBytes` against the generic
  `resetBytes(in:)` of `MutableDataProtocol`, `compile_append_contentsOf_contiguous` and
  `compile_replaceSubrange_contiguous` against their less constrained twins, and
  `compile_subscript_range` against the generic subscript. That each exists apart from its twin
  rests on the cited pages alone.
- Every symbol with behavior has at least three behavior probes: a normal case, a boundary
  (empty data, an empty range, a count of 0, the first or last index, one byte), and an
  interaction with another member (a slice, a copy that is written, a member of a protocol).
  Exceptions: the aliases, the two structs and the enum themselves, and the cases `.none`,
  `.free`, and `.custom`, which are covered through the members that take and return them;
  `.unmap` and `.virtualMemory` (see "Not probed").
- The holdout holds every fifth behavior probe or so of each group of members. The probes at
  the end of the public set with names such as `*_of_slice` and `*_slice_target` were written
  as public twins of holdout behaviors (`nashi-probe-author.md` R60), and each holdout probe of
  memory given without copying has a public probe of the same behavior with another count. The
  twinning is not complete: the review of this area found holdout probes without a public twin,
  namely for a capacity above four memory pages, a file of tens of thousands of bytes, white space
  after valid Base-64 padding without the ignore option, NUL bytes under `.ignoreUnknownCharacters`,
  and slices of buffers of some hundred bytes through `enumerateBytes(_:)`, the raw
  `withUnsafeBytes(_:)`, and the iterator. Their public twins were written on 2026-12-07 with
  other inputs: `init_capacity_40000`, `file_write_40000_round_trip`,
  `init_base64_string_padding_then_space`, `init_base64_data_ignore_unknown_nul_pair`,
  `enumerate_bytes_slice_150_350_of_400`, `with_unsafe_bytes_raw_slice_200_260_of_400` and
  `iterator_slice_120_270_of_400`. The holdout probes added on 2026-12-07 cover members and
  items of "N" whose behavior a public probe listed above also observes with other inputs.
- Bytes are recorded as arrays of integers, ranges as `[lowerBound, upperBound]`, an absent value
  as `null`. Values wider than a byte are written and read as little-endian explicitly.
- The `file_*` probes need a place to write. They take it from
  `FileManager.default.temporaryDirectory`, use one file name per probe, remove the file before
  and after, and record neither the path nor anything derived from it, so no probe depends on an
  absolute path (PROMPT.md §7.1). No probe depends on the locale, the time zone, or the clock.
- The probes of the deprecated members compile with a deprecation warning, which is not an error.
- The probes of a custom deallocator rely on the value being released at the end of its scope
  and record the number of calls after it. If the oracle's three runs disagree, they are
  quarantined in step 5 (PROMPT.md §7.2). The probes added after the review read the number of
  calls "while alive" inside `withExtendedLifetime`, so that the value cannot have been released
  before the reading; the earlier ones read it while the value is in scope after its last use.
  In the probes added after the review the deallocator only counts and the probe frees the
  memory itself at its end, so the probe is sound whenever the deallocator runs.

## Linux, before the oracle

`tools/conform --no-write --holdout --filter Foundation/Data` built and ran the probes on Linux
against the toolchain's Foundation on 2026-11-24, to see that the sources compile and end. That
run is no judgment (there are no goldens yet). No probe was changed to make it build or pass
there (PROMPT.md §2.3 item 3); what does not build or end on Linux is left as it is for the
oracle to settle, and is listed here:

- Three probes do not build on Linux, each for something the toolchain's Foundation lacks:
  `compile_Deallocator_virtualMemory` (no such case), `compile_ReferenceType` (no
  `Data.ReferenceType`), and `compile_conformances_Data` (no conformance to
  `ReferenceConvertible`).
- Two probes end the process on Linux: `reset_bytes_entirely_beyond_end` (a trap inside the
  toolchain's `Data`) and `file_read_mapped_then_mutate` (a write into a read-only mapping). If
  the oracle records values for them, the difference is on the Linux side; if they end the
  process on iOS too, they are discarded in step 5 and the item moves to "Not probed". The
  oracle settled both: the first ended the process on iOS too and was discarded, the second got
  a golden.
- The other 564 probes build and run to their end.
- One mistake of the probes themselves showed in the first run and was corrected: the
  `copy_bytes_buffer_*` probes left the result type of the call open, so the compiler chose the
  pointer overload of `copyBytes(to:from:)`, which returns nothing. They now bind the result to
  an `Int`, which only the documented buffer overload gives.

After the review, on 2026-11-24, the same run with the twelve added probes of memory given
without copying (eight public, four holdout): all twelve build and run to their end on Linux.
The toolchain's Foundation differs from the goldens at 4 bytes in
`init_bytes_no_copy_mutation_unique` and `init_bytes_no_copy_mutation_deallocator_timing` (it
writes into the given memory and has not called the deallocator after the write); these stay
failing, and no probe was changed for it.

## Declarations

`Sources/Foundation/Data/NSData.swift` and
`ThirdParty/swift-overlay/Sources/Foundation/DataBridging.swift`, listed under "What Nashi
declares". What the goldens of
O1 to O5 ask of the value type itself is not a declaration: the type is the vendored one, and
`ThirdParty/swift-foundation/README.md` records every change made to those sources ("How Nashi
implements it").
