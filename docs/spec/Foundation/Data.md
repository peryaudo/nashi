<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Data

Spec memo for the value type `Data` with its nested types `Data.Deallocator` and `Data.Iterator`
(PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page; nothing is
quoted. "Unspecified" marks what the pages do not say; each such item names the public probe
that asks the oracle. Probe names are relative to `conformance/probes/Foundation/Data/`; holdout
probes are counted but never named here (RULEBOOK R56), so an item may have more probes than it
lists. The pinned oracle is iOS 26.2 (`oracle/ORACLE_ENV.json`).

`Foundation/Data` is a baseline area (PROMPT_AMENDMENTS item 24): `Package.swift` has no
`Foundation` target, `import Foundation` in a probe is the toolchain's module, and this unit is
the memo, the `api-docs` entries, the probes, and their goldens. Nothing is written under
`Sources/` (RULEBOOK R61).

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
| [req] | https://developer.apple.com/documentation/foundation/referenceconvertible/referencetype (fetched), and the requirement pages under https://developer.apple.com/documentation/swift/ that the earlier Foundation memos cite and whose declarations are the same for every type: `customreflectable/custommirror`, `encodable/encode(to:)`, `decodable/init(from:)`, `iteratorprotocol/next()` |

Facts that come from the oracle and not from a page are marked "Oracle observation" where they
stand. Where a golden and a page disagree, the golden decides (RULEBOOK R2).

## Scope

- In: the struct `Data`; its aliases `Index`, `Indices`, `ReadingOptions`, `WritingOptions`,
  `Base64EncodingOptions`, `Base64DecodingOptions`, `SearchOptions`; the enum `Data.Deallocator`
  with five cases; the struct `Data.Iterator`; 17 initializers, 9 properties, 3 subscripts,
  28 methods, and `==`, which are the symbols [D] lists; the documented conformances; and the
  requirement members named below. `api-docs/Foundation.json` lists them under the area
  `Foundation/Data`: 102 entries (73 symbols with a page under [D], 20 conformances,
  7 requirement members without one, and the two reference classes).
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
- `NSData` and `NSMutableData` are in `api-docs` at type level only (`membersTranscribed: false`),
  because `ReferenceType` and `init(referencing:)` name them. Their members, and the four option
  sets and their constants, which are declared on `NSData` ([NS]), belong to an area of their own.
  Probes here use the option constants and, to observe what `Data` did, `NSData(bytes:length:)`,
  `length`, `bytes`, and of `NSMutableData` `replaceBytes(in:withBytes:)` and `append(_:length:)`.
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
  (`init_bytes_no_copy_mutation_unique`). By R2 that is the behavior for those counts. Whether
  a larger count is kept as the page says, and from which count on, is under "Unspecified".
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
  call throws `any Error`. By R2 the method is recorded in `api-docs` as rethrowing, like the
  other forms; the clause of the page that lets the result be noncopyable is kept as documented
  and is not confirmed by a probe.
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
- Discontiguous storage: no public initializer of `Data` in this area makes a value with more
  than one region, so `enumerateBytes(_:)` and `regions` are observed for contiguous values only.

## Probes

580 probes: 466 public and 114 holdout (19.7%).

- Every `api-docs` entry has a compile probe, `compile_*` (PROMPT.md §7.5 item 2), named under
  `compileProbe`; there are 78, all public since `api-docs` names them. A compile probe binds
  the member to a closure, a key path, or a local generic function of the documented type and
  records one value. The 18 conformances of `Data` and three requirement members share
  `compile_conformances_Data`; `Data.Iterator`, its two conformances, and `next()` share
  `compile_type_Iterator`; the two reference classes share `compile_reference_classes`.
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
  as public twins of holdout behaviors (RULEBOOK R60), and each holdout probe of memory given
  without copying has a public probe of the same behavior with another count. The twinning is
  not complete: the review of this area found holdout probes without a public twin, namely for
  a capacity above four memory pages, a file of tens of thousands of bytes, white space after
  valid Base-64 padding without the ignore option, NUL bytes under `.ignoreUnknownCharacters`,
  and slices of buffers of some hundred bytes through `enumerateBytes(_:)`, the raw
  `withUnsafeBytes(_:)`, and the iterator. Those public twins are still to be written.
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
there (PROMPT_AMENDMENTS item 24); what does not build or end on Linux is left as it is for the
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

## Declarations: none

`Package.swift` has no `Foundation` target, so this baseline area has no declarations
(PROMPT_AMENDMENTS item 24, RULEBOOK R61). The declarations with
`nashiUnimplemented("Data.<member>")` bodies are due when `Sources/Foundation` becomes a target,
and the area is then judged by the gate of item 14.
