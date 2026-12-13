<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSIndexSet

Spec memo for the classes `NSIndexSet` and `NSMutableIndexSet` (creation, the queries, the
neighbours of an index, the block searches, enumeration of indexes and of ranges, filling a
buffer, iteration from Swift, mutation and shifting, `isEqual`, hashing, copying, the text
descriptions), for the struct `NSIndexSetIterator`, and for the bridge between Swift's
`IndexSet` and `NSIndexSet` in both directions (PROMPT.md §7.6 step 2). This memo also covers
the range records read by `init(coder:)` and written by `encode(with:)`. The archiver and
unarchiver belong to `Foundation/NSCoding`, whose `r9_indexset` probe exercises the bridge.

The documented behavior below summarizes the cited sources. "Unspecified" lists the
inputs that distinguish possible answers. "What the goldens answered" cites the public
probes recorded in `conformance/goldens/Foundation/NSIndexSet/`. Observations from
`Foundation/NSSet` and `Foundation/IndexSet` explain why some cases have separate probes.

`Foundation/NSIndexSet` began as a baseline area (PROMPT.md §7.6).
It is now listed in `conformance/TARGET_AREAS.txt` alongside `Foundation/IndexSet`.
`Sources/Foundation/IndexSets/` implements both classes, including coding, and
declares `NSRangePointer`. The iterator and bridge are in
`ThirdParty/swift-overlay/Sources/Foundation/IndexSetMembers.swift`.

The reference pages say that an index set holds distinct non-negative integers below
`NSNotFound`, kept sorted as ranges, that the class must not be subclassed, which initializers
are designated, that `init(indexesIn:)` answers a set whose first index is the range's location
and whose count is its length and raises on a range that overflows, what each query and each
neighbour member answers (with `NSNotFound` where nothing qualifies), how `getIndexes` walks a
range in chunks (with a worked example), that the block members run synchronously, may run in
reverse or concurrently, and stop when the block sets its flag, that `enumerateRanges(in:...)`
hands the block the intersection of each stored range with the given range, that a mutable set
stays sorted whatever the order of additions, and how `shiftIndexesStarting(at:by:)` moves the
tail of the set and what a left shift deletes. The archived "Collections Programming Topics"
adds how to make an immutable set from a mutable one, a worked example of `add(in:)` and
`add(_:)`, and the forward and backward walks with `firstIndex`/`indexGreaterThanIndex(_:)` and
`lastIndex`/`indexLessThanIndex(_:)`. The open-source overlay gives the body of
`NSIndexSetIterator`, of `makeIterator()`, of the bridge and of the `AnyHashable` form of an
`NSIndexSet`. No source gives what the block searches answer when nothing passes, what the
members do with negative indexes, with `NSNotFound`, with zero-length ranges or with ranges that
reach past the set, the class of what each initializer of the mutable class answers, whether a
copy is the same object, the value of `hash`, the text of any description, the value of
`underestimatedCount`, which object a bridge hands over, or what the shift does at its edges.

## Sources

Fetched 2026-12-08, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guide was read as the HTML page
named; the overlay files were read from their repository at the tag named. The exact URL of each
symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [IS] | https://developer.apple.com/documentation/foundation/nsindexset (overview: what an index set holds, the valid range of indexes, storage as sorted ranges, the designated initializers, no subclassing, the bridge to `IndexSet`; lists of members and conformances) |
| [ISm] | the member pages under [IS]: `init(index:)`, `init(indexesin:)`, `init(indexset:)`, `contains(_:)-bb19`, `contains(_:)-5j2kh`, `contains(in:)`, `intersects(in:)`, `count`, `countofindexes(in:)`, `index(passingtest:)`, `indexes(passingtest:)`, `index(options:passingtest:)`, `indexes(options:passingtest:)`, `index(in:options:passingtest:)`, `indexes(in:options:passingtest:)`, `enumerateranges(in:options:using:)`, `enumerateranges(_:)`, `enumerateranges(options:using:)`, `isequal(to:)`, `firstindex`, `lastindex`, `indexlessthanindex(_:)`, `indexlessthanorequal(to:)`, `indexgreaterthanorequal(to:)`, `indexgreaterthanindex(_:)`, `getindexes(_:maxcount:inindexrange:)`, `enumerate(_:)`, `enumerate(options:using:)`, `enumerate(in:options:using:)`, `makeiterator()`, `init(coder:)`, `init(indexesinrange:)-67dvw`, `init(indexesinrange:)-n2eh`, `sequence-implementations`, `underestimatedcount` |
| [MIS] | https://developer.apple.com/documentation/foundation/nsmutableindexset (overview: the valid range, sorted storage, no subclassing; lists of members and conformances) |
| [MISm] | the member pages under [MIS]: `add(_:)-6dtkj`, `add(_:)-6zmti`, `add(in:)`, `remove(_:)-5li0r`, `remove(_:)-196u2`, `removeallindexes()`, `remove(in:)`, `shiftindexesstarting(at:by:)` |
| [It] | https://developer.apple.com/documentation/foundation/nsindexsetiterator (abstract, overview, conformance to `IteratorProtocol`) |
| [SwI] | https://developer.apple.com/documentation/swift/iteratorprotocol/element (fetched to confirm that the page the entry `NSIndexSetIterator.Element` cites exists; its text is not used). The page `swift/iteratorprotocol/next()` that `NSIndexSetIterator.next()` cites was read for `Foundation/NSDictionary` and not fetched again |
| [G-IS] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Collections/Articles/index.html (archived "Collections Programming Topics", chapter "Index Sets: Storing Indexes into an Array": fundamentals, mutable index sets, iterating, index sets and blocks) |
| [OvN] | https://github.com/apple/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/NSIndexSet.swift (Apple's official open source, Apache-2.0 with the runtime library exception: `NSIndexSetIterator` and `makeIterator()`) |
| [OvI] | https://github.com/apple/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/IndexSet.swift (same repository and licence: the struct `IndexSet` over a pair of handles to `NSIndexSet` and `NSMutableIndexSet`, its conformance to `_ObjectiveCBridgeable`, and the `AnyHashable` form of `NSIndexSet`) |
| [CL] | https://github.com/swiftlang/swift-corelibs-foundation/tree/swift-6.4.3-RELEASE (Apple’s open-source Foundation at the release in `ThirdParty/swift-corelibs-foundation/VERSION`. The coding facts below come from exercising that release with the official Swift 6.4.3 Linux toolchain, separately from the simulator.) |

One path answered 404 and has no page: `foundation/nsindexsetiterator/next()`. The archived
path `Collections/Articles/IndexSets.html` answered 404 too; the chapter is at the path in the
table, found from the guide's table of contents.

[G-IS] was last updated in 2010 and is written for Objective-C; it names methods by selector
(`initWithIndexSet:` is `init(indexSet:)`, `initWithIndex:` is `init(index:)`,
`initWithIndexesInRange:` is `init(indexesIn:)`, `addIndex:` is `add(_:)`,
`addIndexesInRange:` is `add(in:)`, `removeIndex:` is `remove(_:)`, `removeIndexesInRange:` is
`remove(in:)`, `enumerateIndexesUsingBlock:` is `enumerate(_:)`). Its statements about
`NSArray` methods that take an index set are about `NSArray` and not used here.

[OvN] and [OvI] are the overlay as of Swift 5.4, the last release that carried it in the
compiler's repository; the overlay the oracle's runtime ships may differ. Their facts are taken
as what is known of the members that have no text on their pages, each is marked where used, and
each has an item under "Unspecified" that confirms it on the oracle. Nothing of their text is
copied. `NSEnumerationOptions` is specified in `docs/spec/Foundation/NSDictionary.md`,
`NSRange` and `NSNotFound` in the areas that own their entries (`Foundation/Bridge`,
`Foundation/NSString`), and `IndexSet` itself in `docs/spec/Foundation/IndexSet.md`; their
pages were not fetched again.

## Scope

### The declarations

After the oracle build corrections in K3 and K5 and the addition of `NSRangePointer`,
80 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSIndexSet"`.

- The class `NSIndexSet` [IS] has 33 members apart from the bridge. The five initializers
  are `init()`, `init(index:)`, `init(indexesIn:)`, `init(indexSet:)` and `init(coder:)`.
  The other members include `contains(_:)` (taking `Int` or `IndexSet`), `contains(in:)`,
  `intersects(in:)`, `count`, `countOfIndexes(in:)`; the six block searches
  `index(passingTest:)`, `indexes(passingTest:)`, `index(options:passingTest:)`,
  `indexes(options:passingTest:)`, `index(in:options:passingTest:)`,
  `indexes(in:options:passingTest:)`; the three `enumerateRanges` (`(_:)`, `(options:using:)`,
  `(in:options:using:)`); `isEqual(to:)`; `firstIndex`, `lastIndex`, `indexLessThanIndex(_:)`,
  `indexLessThanOrEqual(to:)`, `indexGreaterThanOrEqual(to:)`, `indexGreaterThanIndex(_:)`,
  `getIndexes(_:maxCount:inIndexRange:)`; the three `enumerate` (`(_:)`, `(options:using:)`,
  `(in:options:using:)`); `makeIterator()`, `underestimatedCount`; and 11 conformances:
  `CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`,
  `Hashable`, `NSCoding`, `NSCopying`, `NSMutableCopying`, `NSObjectProtocol`,
  `NSSecureCoding`, `Sequence`.
- `NSMutableIndexSet`, kind `class` [MIS]; 9 members: `init()` (see the decisions),
  `add(_:)` (two: `Int` and `IndexSet`), `add(in:)`, `remove(_:)` (two: `Int` and `IndexSet`),
  `removeAllIndexes()`, `remove(in:)`, `shiftIndexesStarting(at:by:)`; and 12 conformances
  (the 11 of `NSIndexSet` and `SendableMetatype`).
- `NSIndexSetIterator`, kind `struct` [It]; `next()` and `Element`, recorded as requirements of
  `IteratorProtocol` (no page of their own; [OvN] declares `next()` with the result `Int?` and
  the alias `Element = Int`); and the conformance `IteratorProtocol`.
- [`NSRangePointer`](https://developer.apple.com/documentation/foundation/nsrangepointer)
  is the mutable pointer alias used by `getIndexes(_:maxCount:inIndexRange:)` (G1).
- The bridge, from [OvI], without a page (entries with the URL of [OvI] and no availability, as
  the bridge entries of `Foundation/NSNumber` and `Foundation/Bridge` have):
  `IndexSet:_ObjectiveCBridgeable`, `IndexSet._ObjectiveCType` (`NSIndexSet`),
  `IndexSet._bridgeToObjectiveC()`, `IndexSet._forceBridgeFromObjectiveC(_:result:)`,
  `IndexSet._conditionallyBridgeFromObjectiveC(_:result:)`,
  `IndexSet._unconditionallyBridgeFromObjectiveC(_:)`,
  `NSIndexSet:_HasCustomAnyHashableRepresentation`, `NSIndexSet._toCustomAnyHashable()`. No
  probe calls them by name; they are what makes `as`, `as?`, `as!` and `AnyHashable` work, and
  the implementing line needs them (PROMPT.md §2.3a). They carry no compile probe.

Every other entry names a compile probe under `compileProbe`
(`Foundation/NSIndexSet/compile_<Type>_<member>`, a second overload with `_2`, a conformance as
`compile_<Type>_conforms_<protocol>`); the probes themselves are the probe author's stage.

`IndexSet:ReferenceConvertible` and `IndexSet.ReferenceType` stay entries of
`Foundation/IndexSet`; they are declared beside the bridge
(`ThirdParty/swift-overlay/Sources/Foundation/IndexSetMembers.swift`). The probes here that bridge settle what
they do; no entry moves.

### Decisions taken from the pages

- Availability is as each page gives it. From iOS 2.0: both classes and most members, the
  initializers and `countOfIndexes(in:)` among them (that page gives macOS 10.5 and Mac Catalyst
  13.1). From 4.0: the six block searches and the three `enumerate`. From 5.0: the three
  `enumerateRanges`. From 8.0: `makeIterator()`, `underestimatedCount` and
  `NSIndexSetIterator`. No member is marked deprecated.
- `init()`. [IS] lists no `init()` and [MIS] lists no initializer at all. [IS] gives `NSObject`
  as the superclass, whose `init()` has a page and an entry (`NSObject.init()`), and [OvI] makes
  an empty `IndexSet` with `NSIndexSet()`. The entries `NSIndexSet.init()` and
  `NSMutableIndexSet.init()` cite that page and say nothing more than that the inherited
  initializer is spelled `NSIndexSet()` and `NSMutableIndexSet()`, as `NSNull.init()` of
  `Foundation/NSSet` does. Whether each builds is item K1; what it answers is C1.
- The initializers of `NSIndexSet` reached through `NSMutableIndexSet`
  (`NSMutableIndexSet(index:)`, `(indexesIn:)`, `(indexSet:)`) add no entry; whether they build
  and what class they answer is K2 and C6.
- `init(indexesInRange:)`. [IS] lists two pages under that name, with no text and the
  availability of iOS 2.0; they look like the selector spelling next to the Swift name
  `init(indexesIn:)`. The oracle build refused the calls with the longer label (K3).
  Only `init(indexesIn:)` remains in the catalog.
- The parameters of type `IndexSet` (`init(indexSet:)`, `contains(_:)`, `isEqual(to:)`,
  `add(_:)`, `remove(_:)`) and the results of type `IndexSet` (`indexes(...passingTest:)`) are
  kept as the pages spell them. A probe passes an `NSIndexSet` there only through `as IndexSet`
  or a literal, as K4 asks.
- `Sendable` and `SendableMetatype` are listed for `NSMutableIndexSet` and not for
  `NSIndexSet`. For `NSMutableSet`, `NSMutableDictionary` and `NSMutableArray` the oracle's build
  refused the `Sendable` conformance that their pages list
  (`docs/spec/Foundation/NSSet.md`, "What the oracle's build refused"). The build also
  refused `Sendable` for both index set classes (K5). The `NSMutableIndexSet` entry for
  `SendableMetatype` remains.
- [IS] lists `Copyable` and `Escapable`; neither is an entry, as in the earlier areas.
- `NSRangePointer` is an entry of this area (a typealias of `UnsafeMutablePointer<NSRange>`,
  compile probe `compile_typealias_NSRangePointer`) because `getIndexes` takes it.
- `NSEnumerationOptions`, `NSRange`, `NSNotFound`, `ObjCBool`, `NSCoder` and
  `IndexSet` are used as the types of parameters and results and are not entries of this area.

### Not in this area

- The general rules for `NSCoding` and `NSSecureCoding` belong to `Foundation/NSCoding`.
  R1–R11 here cover the index set records and mutable secure archive round trips.
- Key-value coding and observing: not declared by [IS] or [MIS] for index sets; nothing here
  sends `value(forKey:)` to an index set.
- The `NSArray`, `NSMutableArray`, `NSOrderedSet`, `UITableView` and `UICollectionView` members
  that take an index set ([G-IS] names some): their own areas.
- `CFIndexSet`: there is none to bridge to; nothing toll-free is named by the pages.
- Subclassing either class: forbidden by [IS] and [MIS].
- The members of `IndexSet` itself, its `RangeView`, `Codable` and `SetAlgebra`:
  `Foundation/IndexSet`. Here `IndexSet` appears only as the other side of the bridge and as the
  type of parameters and results.

## Documented behavior

### What an index set holds

- D1. An index set is a collection of distinct integers used as indexes into another
  collection; it is not meant for arbitrary integers, because it is stored as sorted ranges and
  each value can be in it at most once [IS], [G-IS].
- D2. Valid indexes run from 0 up to one less than `NSNotFound` [IS], [MIS]; the initializers and
  `add(_:)`, `add(in:)` say their argument must lie there [ISm], [MISm]. [MIS] adds that using an
  index outside that range is invalid; what happens then is not said (C2, Q1, N2, M2).
- D3. `NSIndexSet` cannot be changed after it is made; `NSMutableIndexSet` can, and its indexes
  are always sorted, whatever the order in which they were added [IS], [MIS], [G-IS].
- D4. Neither class may be subclassed [IS], [MIS].

### Creating

- D5. `init(index:)` makes a set of that one index [ISm].
- D6. `init(indexesIn:)` makes a set whose `firstIndex` is the location of the range and whose
  `count` is its length; a range of length zero gives an empty set. A range whose indexes would
  go past the largest unsigned value raises a range exception [ISm].
- D7. `init(indexSet:)` makes a set of the indexes of its argument [ISm]; [G-IS] uses it to make
  an immutable set from a mutable one.
- D8. The designated initializers are `init(index:)`, `init(indexesIn:)` and `init(indexSet:)`
  by [IS]; the member pages call only `init(indexesIn:)` and `init(indexSet:)` designated, and
  declare `init(index:)` as `convenience` [ISm]. The entries follow the member pages.
- D9. `init(indexesInRange:)` and `init(coder:)` have pages without text [ISm].

### Coding

The public calls to a recording `NSCoder` in [CL] give the following format. The
recording coder implements the keyed methods. They are used even when it returns
false for `allowsKeyedCoding`.

- `NSRangeCount` is the number of ranges, encoded as an integer. For one range
  the other two fields are integers `NSLocation` and `NSLength`.
- For other counts the encoder writes an `NSData` object at `NSRangeData`, empty
  for the empty set. Each pair is a location followed by a length, in groups
  of seven low bits first, with bit 7 set when another group follows. For
  (2, 7), (128, 129), (16384, 1) the bytes are
  `02 07 80 01 81 01 80 80 01 01`. The two singleton indexes 0 and
  `NSNotFound - 1` give `00 01 fe ff ff ff ff ff ff ff 7f 01`.
- The decoder reads the count first. Counts 0 and -1 return an empty set without
  requesting data. Count 1 reads the two integers. For count 2 it requests
  `NSData` by class. With no object, an empty object, three, five or six one-byte
  integers or a fourth byte of 0x80 with no continuation it calls
  `failWithError(_:)` with `NSCocoaErrorDomain` code 4864 and returns nil
  (see also NSCoding D10–D11 and C1). A recording coder with a pre-existing
  error still receives that call for each of these malformed inputs. With
  `00 01 05 01` it receives no failure and the set contains 0 and 5 whether
  or not the coder already reports an error. On the simulator, NSCoding
  `f5_fail_twice` records that the last error supplied to the unarchiver wins.
- [CL] accepts adjacent, overlapping and unordered ranges. For (0, 4) then
  (4, 2), (0, 4) then (3, 3), and (4, 2) then (0, 2) it enumerates both
  input ranges in their original order. The simulator differs here (R8), on the
  empty keyed encoding (R1) and on unkeyed encoding (R5). See
  [the coding observations](#archive-fields-and-malformed-records-observed).

### Querying

- D10. `contains(_:)` with an `Int` answers whether that index is in the set; with an `IndexSet`,
  whether the receiver holds every index of the argument [ISm].
- D11. `contains(in:)` answers whether every index of the range is in the set; `intersects(in:)`
  whether at least one is [ISm].
- D12. `count` is the number of indexes; `countOfIndexes(in:)` the number of them that lie in the
  range [ISm].
- D13. `isEqual(to:)` answers whether the receiver and the argument hold the same indexes [ISm].

### Neighbours

- D14. `firstIndex` and `lastIndex` are the smallest and largest index, or `NSNotFound` for an
  empty set [ISm].
- D15. `indexLessThanIndex(_:)`, `indexLessThanOrEqual(to:)`, `indexGreaterThanOrEqual(to:)` and
  `indexGreaterThanIndex(_:)` answer the nearest index of the set on that side of the argument
  (strictly or not, as the name says), or `NSNotFound` when there is none [ISm].
- D16. [G-IS] walks a set forward from `firstIndex` with `indexGreaterThanIndex(_:)` and backward
  from `lastIndex` with `indexLessThanIndex(_:)`, both ending at `NSNotFound`.

### Block searches

- D17. `index(passingTest:)` and its two variants answer the first index for which the block
  answers `true`; `indexes(passingTest:)` and its variants answer the set of all such indexes.
  The variants with `in:` look only at the indexes of the range [ISm].
- D18. The block gets the index and a pointer to a stop flag; setting it to `true` stops the
  search [ISm].
- D19. The options say whether to run concurrently and whether to go in reverse
  (`NSEnumerationOptions`); the default is the empty option set [ISm].
- D20. The pages do not say what `index(...passingTest:)` answers when no index passes (S1).

### Enumerating

- D21. `enumerate(_:)` and its variants call the block once per index, synchronously; the variant
  with `in:` covers the indexes of the range; the options are as in D19; the stop flag is as in
  D18 [ISm].
- D22. `enumerateRanges(_:)` and its variants call the block with ranges of the set and a stop
  flag, synchronously. By default they go from the first to the last; `.reverse` and
  `.concurrent` change that. The variant with `in:` hands the block the intersection of each
  stored range with the given range [ISm]. A `nil` block raises, by the pages; Swift's
  declaration takes a non-optional closure, so the case cannot be written.
- D23. `makeIterator()` answers an `NSIndexSetIterator` in constant time [ISm], [It]. By [OvN]
  the iterator answers `firstIndex` first, then each `indexGreaterThanIndex(_:)` of the last
  answer, and `nil` once it reaches `NSNotFound`; after that it stays `nil`. It reads the set as
  it is at each call, so it holds a reference to the set and no copy (I3).
- D24. `underestimatedCount` is at most the number of elements, in constant time [ISm]. [OvN]
  does not define it; its value is I4.

### Filling a buffer

- D25. `getIndexes(_:maxCount:inIndexRange:)` copies into the buffer, in order, the indexes that
  are both in the set and in the range (all indexes when the range pointer is `nil`), at most
  `maxCount` of them, and answers how many it copied. On return the range holds the part of the
  input range whose indexes were not copied. The page's example: a set of 1 to 100, the range
  (1, 100) and a buffer of 20 give 20 indexes, 1 to 20, and the range (21, 80). A result smaller
  than `maxCount` means the range is exhausted [ISm].

### Changing a mutable set

- D26. `add(_:)` adds one index or the indexes of an `IndexSet`; `add(in:)` the indexes of a
  range, raising a range exception when the range would go past the largest unsigned value;
  `remove(_:)` removes one index or those of an `IndexSet`; `remove(in:)` those of a range;
  `removeAllIndexes()` all of them [MISm]. [G-IS]'s example adds (1, 2), (5, 3) and 10 to an
  empty set and gets 1, 2, 5, 6, 7, 10.
- D27. `shiftIndexesStarting(at:by:)` moves the argument index and every index after it by the
  delta, right for a positive delta and left for a negative one. A left shift first deletes the
  indexes in the stretch of the delta's length just before the argument index; a right shift
  leaves an empty stretch of the delta's length starting at the argument index. Every resulting
  index must be valid (D2) [MISm]. What happens at the edges is items H1–H6.

### The bridge

- D28. `IndexSet` bridges to `NSIndexSet` and to `NSMutableIndexSet`; the class is for reference
  semantics or behaviour particular to Foundation [IS], [MIS].
- D29. By [OvI], `IndexSet` keeps a handle to either an immutable or a mutable set. Bridging to
  Objective-C answers the object the handle holds, without copying; bridging from Objective-C
  (forced, conditional or unconditional) keeps a `copy()` of the class object, the conditional
  form always succeeds, and the unconditional form makes an empty set from `nil`. A mutation of
  an `IndexSet` whose handle is shared, or holds an immutable object, first takes a
  `mutableCopy()`. `IndexSet()` is made from `NSIndexSet()`, `IndexSet(integer:)` from
  `init(index:)`, and `IndexSet(integersIn:)` from `init(indexesIn:)`.
- D30. By [OvI], an `NSIndexSet` placed in an `AnyHashable` is represented by the `IndexSet` it
  bridges to, so it compares and hashes as that value.

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- **Record Swift values only.** `Bool`, `Int`, `String`, and arrays of them. Never hand an
  `NSIndexSet`, an `IndexSet`, an `NSRange` or a value of type `Any` to the recorder. A set is
  recorded as its `count` and the array of its indexes in the order the probe reads them, taken
  with `for i in set` only where the item is not about iteration, and otherwise with
  `firstIndex`/`indexGreaterThanIndex(_:)` (D16). A range is recorded as the pair
  `[location, length]`.
- **`NSNotFound`** is written as `nf` and nearby large values as offsets such as `nf-1`
  in the neighbour probes and range endpoints (for example `n4_top_index`, `c3_range_values`).
- **Hash values** are recorded as equalities between two hashes, never as numbers.
- **Identity** is observed with `===` on two `AnyObject`s that are both alive at that point; each
  object whose identity matters is kept in a constant to the end of the probe.
- **Class and mutability** of a result are recorded only through `isKind(of:)` or `is` with
  `NSIndexSet` or `NSMutableIndexSet`, never through `type(of:)` or a class name, which can give
  private class names.
- **Blocks.** Calls of a block are counted, and the indexes or ranges it gets are appended to a
  local array, in the order of the calls; with `.concurrent` the probe guards the array with an
  `NSLock` and records only the count and the sorted contents, never the order.
- **Buffers** for `getIndexes` are arrays of `Int` filled with `-7` before the call. G2 records
  the result and buffer with a nil range. G1 and G3–G6 record the result and updated range,
  with the buffer in `g1_page_example` and G4–G6.
- **Text** uses `0x?` in place of a hexadecimal address. In `t3_description_top` the probe
  also replaces the decimal spelling of `NSNotFound - 2` with `TOP`.
- **May end the process.** Items so marked can raise an Objective-C exception, which Swift cannot
  catch, or trap. Each such call is alone in its probe, made after every other value of its case
  has been recorded. If it ends the process, the memo records only that the process ended, the
  precondition and the bounding probes, never the text of the failure. The calls that the pages
  say raise are not made at all ("Not probed").
- **Large indexes.** `NSNotFound - 1`, `NSNotFound - 2` and nearby values are written from the
  constant, never as literals. No probe makes a set of more than 10 000 indexes by enumeration;
  sets with large ranges are made with `init(indexesIn:)` and only their counts and ends are read.
- **Building on Linux.** A baseline probe is built on Linux against the toolchain's Foundation.
  Members that module may lack or spell differently are found by building, not from this memo.
- Each item groups related questions. Some probes record several inputs together, as in
  `q1_contains_int`.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `NSIndexSet()` and `NSMutableIndexSet()` build. Each is a compile probe of its own
  (`compile_NSIndexSet_init`, `compile_NSMutableIndexSet_init`). A refusal removes that entry,
  and the way to make an empty set goes to `docs/known-gaps.md` as an API without a page.
- K2. Whether `NSMutableIndexSet(index: 3)`, `NSMutableIndexSet(indexesIn: NSRange(location: 2,
  length: 3))` and `NSMutableIndexSet(indexSet: [1, 2])` build; each alone.
- K3. Whether `NSIndexSet(indexesInRange: NSRange(location: 0, length: 2))` builds, and with
  which of the two entries; the same for `NSMutableIndexSet`. Answers: builds, refused as
  unavailable or renamed, refused as ambiguous.
- K4. Whether an `NSIndexSet` value passes where `IndexSet` is the parameter type without a cast
  (`a.contains(b)`, `a.isEqual(to: b)`, `m.add(b)` with `b: NSIndexSet`), with `b as IndexSet`,
  and whether an array literal `[1, 3]` passes there. Each spelling alone.
- K5. Whether `NSMutableIndexSet` and `NSIndexSet` satisfy a requirement of `Sendable`
  (a generic function constrained to it); each alone, and `SendableMetatype` for the metatype of
  each alone.
- K6. Whether `let x: NSIndexSet = indexSet as NSIndexSet` and
  `let y: IndexSet = nsIndexSet as IndexSet` build without `!` or `?`; whether
  `mutable as IndexSet` builds for `mutable: NSMutableIndexSet`.
- K7. Whether `IndexSet.ReferenceType.self == NSIndexSet.self` builds and answers `true`.
- K8. Whether `for i in s` over an `NSIndexSet` gives `Int` elements (a probe that assigns the
  element to an `Int` builds), and whether `s.map { $0 * 2 }` builds.
- K9. Whether the default options can be omitted in `s.enumerate(in: r) { _, _ in }`.

### C: creating

- C1. `NSIndexSet()` and `NSMutableIndexSet()`: the count, `firstIndex` and `lastIndex` (whether
  `NSNotFound`), and `isKind(of: NSMutableIndexSet.self)`.
- C2. `init(index:)` with 0, 5, `NSNotFound - 1`: count and indexes. With `NSNotFound` and with
  -1, each alone and marked "may end the process": the process ends, or the count and
  `firstIndex` show what was stored (1 and the argument, or 0 and `NSNotFound`).
- C3. `init(indexesIn:)` with (2, 3), (0, 0), (7, 0), (`NSNotFound - 1`, 1), (`NSNotFound - 3`,
  3): count, `firstIndex`, `lastIndex`. With (`NSNotFound - 1`, 2), whose last index would be
  `NSNotFound` but does not overflow the unsigned range, and with (-2, 3), each alone and marked
  "may end the process": the process ends, or count and both ends show what was stored.
- C4. `init(indexSet:)` with `[1, 3, 5]`, with `[]`, and with `m as IndexSet` for a mutable set
  holding 4, 9: the indexes; after the mutable set is then changed (`m.add(20)`), whether the new
  set still holds two indexes.
- C5. `init(indexesIn:)` with (0, 2) on `NSIndexSet` and on `NSMutableIndexSet`, then `copy()`:
  whether the copy `===` the original (the same question as H3, for a set made by range).
- C6. `NSMutableIndexSet(index: 3)`, `(indexesIn: (2, 3))`, `(indexSet: [1, 2])`, if K2 builds:
  `isKind(of: NSMutableIndexSet.self)`, and whether `add(9)` then shows 9 in the set.

### Q: querying

- Q1. `contains(_:)` of `{2, 3, 4}` with 1, 2, 4, 5, -1, `NSNotFound`, `Int.min`: the `Bool`s;
  and of the empty set with 0.
- Q2. `contains(_:)` with an `IndexSet`: `{1, 2, 3}` with `[]`, `[2]`, `[2, 9]`; the empty set
  with `[]`; `{1, 2, 3}` with itself bridged.
- Q3. `contains(in:)` of `{2, 3, 4}` with (2, 3), (2, 4), (3, 0), (9, 0), (1, 1); of the empty set
  with (0, 0). The open point is the zero-length range: `true` (vacuous) or `false`.
- Q4. `intersects(in:)` of `{2, 3, 4}` with (0, 3), (5, 2), (3, 0), (0, 2); of the empty set with
  (0, 5).
- Q5. `countOfIndexes(in:)` of `{2, 3, 4, 10}` with (0, 100), (3, 0), (3, 8), (11, 5), and with
  (0, `NSNotFound`).
- Q6. `count` of `init(indexesIn: (0, NSNotFound - 1))` and of the set
  made by adding (0, 3) and (10, 3) to a mutable set.

### N: neighbours

- N1. On `{2, 3, 4, 10}`: `indexLessThanIndex` of 2, 3, 10, 11, `NSNotFound`;
  `indexLessThanOrEqual(to:)` of 1, 2, 5, 10, `NSNotFound`; `indexGreaterThanOrEqual(to:)` of 0,
  4, 5, 11; `indexGreaterThanIndex` of 0, 4, 9, 10. Each answer with "is `NSNotFound`".
- N2. The same four members on `{2, 3}` with -1 and with `Int.min`, each alone: an index of the
  set, `NSNotFound`, or the process ends ("may end the process").
- N3. On the empty set: all four with 0 and 5; `firstIndex`, `lastIndex`.
- N4. On `{NSNotFound - 1}`: `indexGreaterThanIndex(NSNotFound - 2)` and
  `indexGreaterThanIndex(NSNotFound - 1)`, `lastIndex`.

### S: block searches

- S1. `index(passingTest:)` on `{1, 4, 6}` with a block that answers `$0 > 3`, with one that
  answers `false` always (`NSNotFound` or something else), and on the empty set (the result, and
  whether the block was called).
- S2. The order in which the block sees the indexes for the default options and for `.reverse`,
  on `{1, 4, 6, 9}`; with `.reverse`, which index `index(options:passingTest:)` answers for
  `$0 > 3` (the first passing index met in reverse, 9, or the smallest passing index, 4).
- S3. The stop flag: on `{1, 4, 6, 9}` a block that sets it at 4 and answers `false` for 4: the
  indexes seen and the result; a block that sets it at 4 and answers `true` for 4: whether 4 is
  the answer of `index` and whether 4 is in the result of `indexes`.
- S4. `indexes(passingTest:)` on `{1, 2, 3, 10, 11}` with `$0 % 2 == 1`: the result's indexes;
  with `false` always: the empty set.
- S5. The `in:` variants on `{1, 4, 6, 9}` with (3, 4), (0, 0), (10, 5), (5, 1): the indexes seen
  and the result.
- S6. `.concurrent`: the number of calls and the sorted indexes seen on 0..<100; the result of
  `indexes(options: .concurrent)` with `$0 % 3 == 0` (count and first and last); the result of
  `index(options: .concurrent)` with `$0 >= 50`, recorded as whether it is 50 and whether
  it lies in 50..<100.

### E: enumerating

- E1. `enumerate(_:)` on `{9, 1, 4}` made by `add` in that order: the order of the indexes seen.
- E2. `enumerate(options: .reverse)`: the order. `enumerate(options: [.reverse, .concurrent])`:
  the count and sorted contents only.
- E3. The stop flag in `enumerate`: set at the second index of `{1, 4, 6}`; the indexes seen.
- E4. `enumerate(in:)` on `{1, 4, 6, 9}` with (4, 3), (0, 0), (7, 1), (10, 3), and with
  `.reverse` and (2, 6).
- E5. `enumerateRanges(_:)` on the set made by adding (1, 2), (5, 3), 10 (D26): the ranges seen.
  On a set made by adding (1, 2) then (3, 2), adjacent ranges: one range (1, 4) or two.
- E6. `enumerateRanges(options: .reverse)` on the set of E5: the order of the ranges
  and whether each range comes whole (location and length as in E5).
- E7. `enumerateRanges(in:)` on the set of E5 with (2, 5), (0, 0), (11, 2), (6, 1): the ranges
  seen (D22 says the intersections).
- E8. The stop flag in `enumerateRanges`: set at the first range of E5's set.
- E9. The empty set: whether any block of E1–E8 is called.

### I: iteration from Swift

- I1. `for i in s` on `{2, 3, 7}`: the order. `Array(s)`: the array.
- I2. `makeIterator()` then `next()` five times on `{2, 3}`: `2, 3, nil, nil, nil` by [OvN].
- I3. A mutable set `{1, 5, 9}`: make the iterator, take one `next()`, add 3 and remove 5, then
  take the rest. By [OvN] the iterator reads the live set and gives 3, 9; a copy taken at
  `makeIterator()` would give 5, 9.
- I4. `underestimatedCount` of the empty set, of `{1}`, of `{1, 2, 3}`: 0 always, or the count.
- I5. The `Sequence` members reached through the iterator agree with the class's own queries:
  on `{4, 8}`, `s.contains(where: { $0 == 4 })`, `s.first(where: { $0 > 4 })` and
  `s.reduce(0, +)`, each recorded as its value.

### G: filling a buffer

- G1. The example of D25: set 1...100, range (1, 100), `maxCount` 20: the result, the 20 slots and
  the range after the call; repeated until the result is below 20: each result and range.
- G2. `inIndexRange: nil` on `{2, 5, 9}` with `maxCount` 2: the result and the buffer (2, 5), and
  with `maxCount` 5: the result 3 and untouched slots.
- G3. `maxCount` 0: the result (0) and whether the range changes.
- G4. A range that starts before the set and ends after it, (0, 50) on `{10, 20}`, `maxCount` 10:
  the range after the call (the part of the input not copied: (50, 0), (21, 29), or another).
- G5. A range with no index of the set, (30, 5) on `{10, 20}`: result and range after.
- G6. The empty set with a range (0, 10): result and range after.

### M: changing a mutable set

- M1. `add(_:)` of an index already present; of 0; of `NSNotFound - 1`: the count. `add(_:)` of
  -1 and of `NSNotFound`, each alone, "may end the process": the process ends, or the count and
  the ends show what was stored.
- M2. `add(in:)` with (3, 0), with a range adjacent to one present ((1, 2) then (3, 2)), with one
  overlapping, with one bridging two ((1, 2), (6, 2), then (2, 5)): count and ranges (E5's
  form).
- M3. `add(_:)` with an `IndexSet`: `[]`, a disjoint set, an overlapping set; and `m.add(m as
  IndexSet)` (itself): count unchanged.
- M4. `remove(_:)` of an absent index, of -1 and of `NSNotFound` (the last two alone): count, and
  whether the process ended.
- M5. `remove(in:)` with a range splitting a stored range ((1, 10) less (4, 2)): the ranges; with
  (20, 5) absent; with (0, 0); with (0, `NSNotFound`).
- M6. `remove(_:)` with an `IndexSet`: `[]`, the set itself through `as IndexSet`, an overlapping
  set.
- M7. `removeAllIndexes()` on a non-empty and on an empty set: count, `firstIndex`.
- M8. Whether a `copy()` stays unchanged after adding 9, removing 2 or removing all indexes.

### H: shifting

- H1. `{1, 5, 6}` shifted at 5 by 3: `{1, 8, 9}` by D27; at 4 by 3 (the argument index absent):
  whether 5 and 6 move; at 7 by 3 (past the last): unchanged or not; by 0: unchanged.
- H2. Left shift deleting what precedes: `{0, 1, 2, 3, 4}` at 3 by -2 (D27 deletes 1 and 2 and
  moves 3, 4 to 1, 2: `{0, 1, 2}`); `{1, 2, 3, 6, 7}` at 6 by -2 (deletes nothing in 4, 5):
  `{1, 2, 3, 4, 5}`; `{1, 2, 3, 6, 7}` at 6 by -4 (deletes 2, 3, 4, 5): which indexes remain.
- H3. Left shift past 0: `{2, 3}` at 2 by -5, alone, "may end the process": the process ends,
  the indexes are clamped at 0, or those that would go negative are dropped.
- H4. Right shift reaching `NSNotFound`: `{NSNotFound - 2}` at 0 by 1 and by 2, each alone, "may
  end the process": the indexes after, or the process ends.
- H5. Shift on the empty set at 0 by 5 and by -5: still empty.
- H6. A negative argument index: `{1, 2}` at -1 by 1, alone, "may end the process".

### P: equality, hash, copying

- P1. `isEqual(to:)`: `{1, 2}` immutable with `[1, 2]`, with `[1, 2, 3]`, with `[]`; the empty set
  with `[]`.
- P2. `isEqual(_:)` (of `NSObject`) and `==` between an `NSIndexSet` and an `NSMutableIndexSet`
  holding the same indexes, both ways; between sets that differ in one index; between an
  `NSIndexSet` and an `NSArray` of the same numbers (`false` expected, recorded).
- P3. `copy()` of an `NSIndexSet` made by each initializer: whether it `===` the receiver, and
  `isKind(of: NSMutableIndexSet.self)`. `copy()` of an `NSMutableIndexSet`: whether `===`, and
  whether it is mutable. `mutableCopy()` of each: whether `===` (expected not), whether mutable,
  and whether adding to it leaves the receiver alone.
- P4. `hash`: whether two equal sets (one immutable, one mutable; one made by range, one by
  adding) have equal hashes; whether `{1}` and `{2}` have equal hashes, and `{}` and `{0}`; the
  pairs are recorded as `Bool`s only. Whether `hash` of a mutable set changes after `add`.
- P5. `hashValue` of an `NSIndexSet` against `hash`: equal or not (both read in the probe).
- P6. An `NSIndexSet` and an equal `NSMutableIndexSet` as members of a Swift
  `Set<NSIndexSet>`: the count (1 or 2).

### T: text

- T1. `description` of the empty set, of `{5}`, of `{1, 2, 3}`, of `{1, 2, 3, 7, 9, 10}`, each
  made as an `NSIndexSet` by the plainest initializer, and the same four as `NSMutableIndexSet`.
  The text is open in every part: the class name it shows (public or private), whether it holds
  an address, how it writes a single index, a run, and several runs, and whether it gives counts.
- T2. `debugDescription` of `{1, 2, 3}`: equal to `description` or not; `String(describing:)` and
  `"\(s)"`: equal to `description` or not.
- T3. `description` of `init(indexesIn: (0, NSNotFound - 1))`: the text (how the largest index is
  written).
- T4. `description` of an `NSIndexSet` bridged from `IndexSet` `[1, 2, 3]` against that of
  `NSIndexSet(indexesIn: (1, 3))`: equal after the address rule of "Means of observation", or not.

### B: bridging

- B1. `IndexSet` `[1, 2, 5]` `as NSIndexSet`: the count and indexes; `isKind(of:
  NSMutableIndexSet.self)`.
- B2. The same `IndexSet` bridged twice: whether the two objects are `===` ([OvI]: the same
  stored object). After `var x = ...; x.insert(9)`, bridged again: whether the new object `===`
  the first, and whether the first still holds three indexes.
- B3. An `IndexSet` made by inserting into an empty one (its handle then holds a mutable object
  by [OvI]) bridged: `isKind(of: NSMutableIndexSet.self)`; then the `IndexSet` is changed again,
  and the earlier object's count is read.
- B4. `NSIndexSet` `as IndexSet`, then back `as NSIndexSet`: whether the result `===` the
  original ([OvI] keeps a `copy()`; whether the copy of an immutable set is the same object is P3).
- B5. `NSMutableIndexSet` `{1, 2}` `as IndexSet`, then the mutable set gets `add(7)`: whether the
  `IndexSet` still holds two indexes. Then the `IndexSet` bridged back: whether it `===` the
  mutable set.
- B6. Conditional casts: an `Any` holding an `NSIndexSet`, `as? IndexSet` (succeeds?), and `is
  IndexSet`; an `Any` holding an `NSMutableIndexSet`, the same; an `Any` holding an `IndexSet`,
  `as? NSIndexSet` and `as? NSMutableIndexSet`; an `Any` holding an `NSArray`, `as? IndexSet`
  (fails).
- B7. `AnyHashable(ns) == AnyHashable(ns as IndexSet)`, and their `hashValue`s equal ([OvI],
  D30); `AnyHashable(ns) == AnyHashable(mutableEqual)`; `(AnyHashable(ns).base as? IndexSet) !=
  nil`.
- B8. An `IndexSet` inside an `[Any]` bridged `as NSArray`: whether `firstObject` `is
  NSIndexSet` and its count; an `NSArray` holding an `NSIndexSet` cast `as! [IndexSet]`: the
  first element's count.
- B9. The empty `IndexSet` bridged: count, `firstIndex` is `NSNotFound`, and whether two empty
  `IndexSet`s bridge to `===` objects.
- B10. The members taking `IndexSet` called with `ns as IndexSet` (K4) give the same results as
  with the literal: `contains`, `isEqual(to:)`, `add`, `remove`.
- B11. `indexes(passingTest:)` answers an `IndexSet`; bridged back `as NSIndexSet`:
  `isKind(of: NSMutableIndexSet.self)`.

### X: together

- X1. Compare the walk of D16 with `enumerate(_:)` and `for in` on seven runs of seven indexes
  after adding an index already present. Record both comparisons and the index and range counts.
- X2. The ranges of `enumerateRanges(_:)` of an `NSIndexSet` and the `rangeView` of the
  `IndexSet` it bridges to: the same list (one `Bool`), and the list once.
- X3. A mutable set changed while `enumerate(_:)` runs over it (`add` of an index ahead of the
  current one inside the block), alone, "may end the process": whether the new index is seen,
  or the process ends.
- X4. `countOfIndexes(in:)` equals the number of indexes `enumerate(in:)` sees, for the ranges of
  E4 (one `Bool` per range).

### R: coding

The [coding observations](#archive-fields-and-malformed-records-observed) give the
answers and public probe names for R1–R11. Each recording coder is an `NSCoder`
subclass in its own probe. The encoder logs the overload, key and value or the
Objective-C type and value. The keyed decoder logs requests and calls to
`failWithError(_:)`. It answers missing integer and object keys with 0 and nil.

- R1–R4. Which fields does each class write for zero, one and two ranges?
- R5. Which calls does an unkeyed coder receive for those sets and for fields
  wider than 32 bits? What happens when it reports an error during decoding?
- R6. What does `PropertyListSerialization` read from each secure archive?
- R7. Which fields does each initializer request and what set does it return?
- R8. How does decoding handle adjacency, overlap, reversed order, negative
  lengths, a range ending at or past the index limit and a length sum above
  `Int.max`? See also [Ended the process](#ended-the-process).
- R9. Does an existing coder error change the result of a complete decode?
- R10–R11. Does a mutable set survive secure archiving, decoding and a subsequent
  addition, including when built with a negative location? How does an existing
  low or high index affect insertion of a range starting below zero?

## Boundaries and interactions of each symbol

- `NSIndexSet()`, `NSMutableIndexSet()`: K1, C1.
- `init(index:)`: C2 (valid, `NSNotFound`, negative); K2, C6 on the mutable class.
- `init(indexesIn:)`: C3 (zero length, the top of the range, past it, negative location), C5;
  K2, C6. The overflow case is "Not probed".
- `init(indexSet:)`: C4, K2, C6, K4.
- `init(indexesInRange:)`: K3 only.
- `init(coder:)`, `encode(with:)` (inherited by `NSMutableIndexSet`): compile probe here,
  secure round trip in `Foundation/NSCoding/r9_indexset`, R1–R11; [CL] under "Coding".
- `contains(_:)` (both), `contains(in:)`, `intersects(in:)`, `count`, `countOfIndexes(in:)`:
  Q1–Q6, X4, K4.
- `firstIndex`, `lastIndex` and the four neighbours: N1–N4, C1, C3.
- The six block searches: S1–S6, K9.
- The three `enumerate`: E1–E4, E9, X1, X3, X4.
- The three `enumerateRanges`: E5–E9, X2.
- `NSRangePointer` and `getIndexes(_:maxCount:inIndexRange:)`: G1–G6.
- `makeIterator()`, `NSIndexSetIterator`, `next()`, `Element`, `underestimatedCount`, `Sequence`:
  I1–I5, K8, X1.
- `isEqual(to:)`, `Equatable`, `Hashable`, `NSCopying`, `NSMutableCopying`: P1–P6, C5, M8.
- `description`, `CustomStringConvertible`, `CustomDebugStringConvertible`: T1–T4.
- `add(_:)` (both), `add(in:)`, `remove(_:)` (both), `remove(in:)`, `removeAllIndexes()`: M1–M8,
  K4.
- `shiftIndexesStarting(at:by:)`: H1–H6.
- `Sendable`, `SendableMetatype`: K5.
- `CVarArg`, `NSObjectProtocol`, `NSCoding`, `NSSecureCoding`: compile probes only.
- The bridge entries: B1–B11, K6, K7, C4, X2.

## Not probed

- The calls the pages say raise: `init(indexesIn:)` and `add(in:)` with a range whose end
  overflows the unsigned range (for example location `NSNotFound - 1`, length `Int.max`). An
  Objective-C exception ends a Swift process; the inputs that would settle what the process does
  are those two, each alone. C3 and M1 bound them from below with the valid top of the range.
- A `nil` block: Swift's declarations take non-optional closures.
- K4 without a cast. Passing `b: NSIndexSet` directly to `a.contains(b)`, `a.isEqual(to: b)`
  or `m.add(b)` would test whether Swift accepts those calls. The declarations follow
  the `IndexSet` parameter types in [ISm] and [MISm].
- `Foundation/NSCoding/r9_indexset` covers the bridged round trip and
  [R1–R11](#archive-fields-and-malformed-records-observed) cover the class
  records. A round trip with a stored negative location remains open.
  `r10_negative_build` already enumerates (61, 3) for the input (-3, 5)
  before archiving. Try `add(-1)` alone (`m1_add_negative` records first index
  -1). Record the first index, count and ranges on the same object that
  goes into the archive. Repeat those observations and check mutability
  after decoding and after `add(2)`. This separates a change during insertion
  from one during the round trip.
  To check the packed form, record the keyed encoding of a set enumerating
  (-3, 1) and (128, 1). Nashi packs locations by bit pattern.
- R1, R6. The two-range recording encoders cast the object at `NSRangeData`
  to `Data` to log its bytes. The archive lists `NSMutableData`. To check
  whether the custom coder also receives mutable data, record
  `isKind(of: NSMutableData.self)` on the object before the cast for each
  set class. Nashi supplies mutable data to both kinds of coder.
- R5, R7. The logs show which overrides ran. They cannot distinguish a
  direct call from one forwarded by `NSCoder`. For [1, 40, 3], log both
  `decodeValue` overloads separately, including the size when present.
  For the R7 two-range record, log both `decodeObject(forKey:)` and the
  array-of-classes overload, including the requested classes. Nashi calls
  the sized method with four bytes and requests `NSData` for `NSRangeData`.
  Its base coder forwards both requests to the overrides these probes log.
- R5, R9. The [unkeyed error probes](#archive-fields-and-malformed-records-observed)
  supply every field, including the zero location and zero length below.
  Try [1, 0, 3] with an error already set before the count. For comparison
  with `r5_unkeyed_decode_zero_length_with_new_error`, supply [1, 40] and
  set the same error on the third request while leaving the length unwritten.
  Record the requests, result, final error and failure calls. Nashi accepts
  an earlier error but treats a zero read with a new error as a missing field.
  The simulator accepts both supplied zeros. The result when the coder
  leaves the field unwritten remains open.
- R8. Only `r8_negative_length_data` exercises a packed negative length.
  Try two ranges with (12, -4), (66, -1) or (0, -1) first and (128, 1)
  second, each record separately. The three count-one data cases below never
  read their bytes. For the integer form, try (65, -1) and (1, -1) to check
  ends at 64 and 0. A negative location with a positive length, e.g. (-3, 5)
  as integer fields, would test whether decoding preserves the location as
  Nashi does.
- R10. To locate the change between the two observed nonempty sets, add
  (-6, 9) to {63} and {64} separately. Record first and last indexes and
  membership of -6, 0 and the original index as well as count and ranges.
  The empty enumeration for {70} alone cannot establish membership.
  Also try adding (-2, 3) to a set already holding (58, 6) and (70, 1).
  The target's IndexSets test expects all three ranges in ascending order.
  Neither R10 insertion probe starts with two ranges.
- R11 adds an existing index. To observe a change after the same round trip
  with nonnegative inputs, add 5 to the decoded (2, 3), (10, 1) and enumerate
  the ranges again. R10 already shows insertion of a separate range.
- For `NSRangeCount` 2, try absent or truncated data, an extra pair, or nine
  bytes of 0x80 followed by 0x02 as the first location and then 01 05 01.
  Nashi reports corrupt data (NSCoding D10–D11). R8 uses complete records.
- Key-value coding and observing of an index set: not declared for these classes.
- Subclasses of either class: forbidden [IS], [MIS].
- The order of the calls under `.concurrent`, and the thread they run on: no answer is stable;
  only counts and sorted contents are recorded (S6, E2).
- Speed and memory: the claims of [IS] and [G-IS] about efficient storage are not behaviour a
  probe can record.
- `CVarArg` used with a format string: the text would be that of `%@`, which is T1's text through
  another path; the inputs that would settle it are `String(format: "%@", s)` for the sets of T1.
- No member of this area answers one datum per point of a domain that no rule generates; nothing
  here has to be recorded whole.

The implementation takes these choices where no golden and no page decides; each names the
inputs that would settle it, and `Sources/Foundation/IndexSets/Tests/Programs/IndexSets` holds
them as checks:

- A range argument of negative length holds no index: `NSIndexSet(indexesIn: (5, -1))` is
  empty, and `add(in:)`, `remove(in:)` and the queries with such a range change and find
  nothing. The pages give the length as unsigned, which would make it an overflow; the inputs
  are `NSIndexSet(indexesIn: NSRange(location: 5, length: -1))` and `countOfIndexes(in:
  (0, -4))` on `{2, 3}`.
- A query range whose end does not fit in `Int` reaches the largest integer
  (`countOfIndexes(in: (1, Int.max))` on `{2, 3}` is 2); `add(in:)` with such a range ends the
  process with the precondition of `init(indexesIn:)` under "Ended the process", which no
  golden of `add(in:)` shows; the inputs are `add(in: (NSNotFound - 1, 2))` and
  `countOfIndexes(in: (1, Int.max))`.
- `indexGreaterThanIndex(Int.max)` wraps as `indexLessThanIndex(Int.min)` does
  (`n2_less_than_index_intmin`) and answers the first index; the input is
  `indexGreaterThanIndex(NSNotFound)` on `{2, 3}`.
- A negative start index moves nothing for a negative delta either, as for a positive one
  (`h6_negative_argument`); the input is `{1, 2}` at -3 by -1.
- `getIndexes` with a negative `maxCount` copies nothing and leaves the range; the input is
  `maxCount: -1` on `{1, 2}` with the range (0, 10).
- Every empty `IndexSet`, however it became empty, bridges to one object, as two `IndexSet()`
  do (`b9_empty_identity`); the input is an `IndexSet` emptied by `remove(_:)`, bridged and
  compared with `===` to `IndexSet() as NSIndexSet`.
- `.concurrent` never runs a block on another thread, which the pages permit; the goldens
  record only counts and sorted contents (S6, E2).

## What the oracle's build refused

The oracle's first run left no golden for these probes, which the build did not accept
(PROMPT.md §7.2 step 1); no diagnostic text is kept in the repository, so the memo states only that
they were removed. K3: `NSIndexSet(indexesInRange:)` and `NSMutableIndexSet(indexesInRange:)`
(probes `k3_indexesInRange_immutable`, `k3_indexesInRange_mutable`,
`compile_NSIndexSet_init_indexesInRange`, `compile_NSIndexSet_init_indexesInRange_2`, removed): the
Swift spelling is `init(indexesIn:)`, which has goldens (`c3_`,
`compile_NSIndexSet_init_indexesIn`); the two entries `NSIndexSet.init(indexesInRange:)` are removed
from `api-docs`. K5: `NSIndexSet` and `NSMutableIndexSet` where `Sendable` is required
(`k5_nsindexset_sendable`, `compile_NSMutableIndexSet_conforms_sendable`, removed), as for the
mutable collections of the earlier areas; the entry `NSMutableIndexSet:Sendable` is removed.
`SendableMetatype` has goldens (`k5_nsindexset_sendablemetatype`,
`compile_NSMutableIndexSet_conforms_sendablemetatype`).

## Ended the process

The oracle process ended without a golden in the cases below. The probes
were removed. Each entry names the observations that bound the failure.

- C2. `NSIndexSet(index: NSNotFound)` (probe `c2_index_notfound`, removed). Precondition: the
  index is less than `NSNotFound`. Bounded by `c2_index_values` (0, 5, `NSNotFound - 1`).
- C3. `NSIndexSet(indexesIn: NSRange(location: NSNotFound - 1, length: 2))` (probe
  `c3_range_end_at_notfound`, removed). Precondition: the range ends at or below `NSNotFound`
  (location + length <= `NSNotFound`). Bounded by `c3_range_values` (`(NSNotFound - 1, 1)`,
  `(NSNotFound - 3, 3)`).
- M1. `add(NSNotFound)` on an empty `NSMutableIndexSet` (probe `m1_add_notfound`, removed).
  Precondition: the index is less than `NSNotFound`. Bounded by `m1_add_top`
  (`NSNotFound - 1`) and `m1_add_negative`.
- H4. `shiftIndexesStarting(at: 0, by: 2)` on `{NSNotFound - 2}` (probe
  `h4_right_to_notfound_by2`, removed). Precondition: no shifted index reaches `NSNotFound`.
  Bounded by `h4_right_to_notfound_by1` (same set, by 1: last is `NSNotFound - 1`).
- R8. The oracle process ended for `r8_past_max_single` and `r8_past_max_data`
  (end past `Int.max`, including (`Int.max - 1`, 5)) and `r8_total_overflow`
  ((0, `Int.max - 2`), (`Int.max - 1`, 4)). These probes were removed without
  goldens. The last input also has an out-of-bounds end. With both ends
  in bounds, [R8](#archive-fields-and-malformed-records-observed) records
  successful decoding at and above a length sum of `Int.max`
  (`r8_total_sum_at`, `r8_total_sum_over`).
  The precondition for `NSIndexSet(coder:)` is that each
  decoded range ends at or below `NSNotFound`. The packed record in
  `r8_at_limit_data` reaches that limit exactly and decodes successfully.
- R8. The later run also ended for `r8_negative_length_end_below_zero_single`
  (integer fields (0, -1), discarded without a golden). The inferred precondition
  for integer fields with a nonnegative location and negative length is
  that the range end be nonnegative.
  `r8_negative_length_single` and `r8_negative_length_below_minus_one_single`
  have ends 4 and 8 and both return sets. An end of zero remains unobserved.
  The count-one data case does not test this precondition.

## Not stable

S6. The result of `indexes(options: .concurrent, passingTest:)` on 0..<100 with `$0 % 3 == 0`
(probe `s6_concurrent_indexes`, quarantined and discarded with its line: three oracle runs did not agree) is itself an
oracle observation: the result of a concurrent search is not a stable value. The public probe
`s6_concurrent_indexes_subset` records only properties (every member passes; at most 34
members). `s6_concurrent_calls` and `s6_concurrent_index_is_50` have goldens.

## Probes

Public probes are in `conformance/probes/Foundation/NSIndexSet/`: 72 compile probes (one per
entry that names a `compileProbe`: `compile_<Type>_<member>`, conformances as
`compile_<Type>_conforms_<protocol>`, and `compile_typealias_NSRangePointer`) and 263 probes
of behavior. A behavior probe takes its name from the letter and number of the item
(`c2_`, `q3_`, `s5_`, `g4_`, `m2_`, `h1_`,
`b7_` and so on, with K for what the compiler decides) and the case. The calls the items mark
"may end the process" are each alone in their probe
(`c2_index_negative`, `c3_range_negative_location`, the eight `n2_` probes, `m1_add_negative`,
`m4_remove_negative`, `m4_remove_notfound`, `h3_left_past_zero`, `h4_right_to_notfound_by1`,
`h6_negative_argument`, `x3_mutate_during_enumerate`), made after the values of their case that
cannot end it; the probes one step short of them are the cases that precede them in the same
item. The probes whose build the oracle refused and those whose process ended are removed and
named under "What the oracle's build refused" and "Ended the process".

Holdout probes exist; each observes a behavior that a public probe above also observes with
other inputs. Nothing else of them is stated here.

All 52 public coding probes have goldens, including the corrected two-range
`r8_negative_length_data` and the boundary case `r8_at_limit_data`.

## What the goldens answered

Each answer below is what the named golden records, for those inputs only.

- K1. Both empty initializers compile (`compile_NSIndexSet_init`, `compile_NSMutableIndexSet_init`).
- K4. The explicit cast to `IndexSet` works for containment, equality and addition
  (`k4_contains_cast`, `k4_isEqual_cast`, `k4_add_cast`). The literal `[1, 3]` also works
  in `contains` (`k4_contains_literal`).
- K6, K7. The two-way cast preserves [1, 2] (`k6_bridge_both_ways`), the mutable cast
  gives [4, 5] (`k6_mutable_as_indexset`), and `IndexSet.ReferenceType` is `NSIndexSet`
  (`k7_referencetype`).
- K8, K9. The `Int` elements sum to 15 (`k8_for_in_int`), doubling with `map` gives
  [2, 4, 6] (`k8_map`), and `enumerate(in:)` without options visits 4 then 6 in
  (4, 3) (`k9_default_options_omitted`).
- Coding. `compile_NSIndexSet_init_coder` records that a closure calling `NSIndexSet(coder:)`
  compiles as `(NSCoder) -> NSIndexSet?`. Both classes satisfy `NSCoding` and `NSSecureCoding`
  (`compile_NSIndexSet_conforms_nscoding`, `compile_NSIndexSet_conforms_nssecurecoding`,
  `compile_NSMutableIndexSet_conforms_nscoding`, `compile_NSMutableIndexSet_conforms_nssecurecoding`).
  [R1–R11](#archive-fields-and-malformed-records-observed) give the calls,
  archive contents and decoding results for the two classes.
- G1. `compile_typealias_NSRangePointer` confirms that Swift accepts an `NSRangePointer`
  as an `UnsafeMutablePointer<NSRange>` and vice versa without a cast.
  `compile_NSIndexSet_getIndexes_maxCount_inIndexRange` records that the call compiles
  with an `NSRangePointer?` argument. With a pointer to the range (1, 100) and capacity 20,
  `g1_page_example` records 20 copied indexes, 1 through 20, and the remaining range (21, 80).
- G2. With a nil range on `{2, 5, 9}`, capacity 2 gives two indexes [2, 5]
  (`g2_nil_range_max2`). Capacity 5 gives three indexes and leaves the final two slots
  at -7 (`g2_nil_range_max5`).
- S2. On `{1, 4, 6, 9}`, the block sees 1, 4, 6, 9 by default and 9, 6, 4, 1 in reverse.
  Searching in reverse for an index above 3 returns 9 (`s2_order_default`,
  `s2_order_reverse`, `s2_reverse_answer`).
- S5. With `.reverse` and a range, the search starts at the top of the range and answers the first
  passing index it meets, calling the block no further: on `{1, 4, 6, 9}` with (0, 10) and the test
  `>= 4`, the block saw only 9 and the answer is 9 (`s5_in_reverse_0_10`); with (3, 4) and a test
  that always passes, the block saw only 6 and the answer is 6 (`s5_in_reverse_3_4`). Without
  `.reverse`, the same range (3, 4) gives seen 4 and answer 4 (`s5_in_3_4`). The `indexes` variant
  with `.reverse` gives the passing indexes of the range: (6, 9) for `>= 6` in (0, 10), and (4, 6)
  in (3, 4).
- E3. The stop flag ends `enumerate`: set at the second index of `{1, 4, 6}`, the block saw 1, 4
  (`e3_enumerate_stop`); with `.reverse` on `{1, 4, 6, 9}`, set at the second call, it saw 9, 6
  (`e3_enumerate_stop_reverse`); set at the first call on `{2, 3, 8}` with `.reverse`, it saw 8
  only (`e3_enumerate_stop_reverse_first`).
- S6. The result of `indexes(options: .concurrent, passingTest:)` on 0..<100 with `$0 % 3 == 0`
  holds only passing indexes and at most 34 of them (`s6_concurrent_indexes_subset`); its exact
  content is not stable ("Not stable"). The always-false test received all 100 indexes once
  (`s6_concurrent_calls`). The single-index search for `$0 >= 50` returned 50 in
  `s6_concurrent_index_is_50`.

The implementation also uses these answers of the goldens, each for the inputs its probe has:

- C1. `NSIndexSet()` and `NSMutableIndexSet()` are empty, `firstIndex` and `lastIndex` are
  `NSNotFound`, and only the second is mutable (`c1_empty_immutable`, `c1_empty_mutable`).
- C2, C3, M1. A negative index is stored as given: `NSIndexSet(index: -1)` has count 1 and first
  -1 (`c2_index_negative`), `(indexesIn: (-2, 3))` has count 3, first -2, last 0
  (`c3_range_negative_location`), `add(-1)` gives count 1, first -1 (`m1_add_negative`); a
  zero-length range is empty and `(NSNotFound - 1, 1)` holds `NSNotFound - 1`
  (`c3_range_values`).
- C4. After adding 20 to the mutable source, the set made with `init(indexSet:)` still
  holds [4, 9] (`c4_indexset_from_mutable_then_change`).
- C5, P3. `copy()` of an `NSIndexSet` is the receiver; of an `NSMutableIndexSet` another,
  immutable object; `mutableCopy()` is a new mutable object (`c5_copy_range_immutable`,
  `c5_copy_range_mutable`, `p3_copy_mutable`, `p3_mutablecopy_immutable`).
- C6, K2. Each inherited initializer gives a mutable set that accepts 9
  (`c6_mutable_index_class_and_add`, `c6_mutable_range_class_and_add`,
  `c6_mutable_indexset_class_and_add`).
- Q1, Q2. On `{2, 3, 4}`, -1, `NSNotFound` and `Int.min` are absent (`q1_contains_int`).
  Both `{1, 2, 3}` and the empty set contain an empty `IndexSet` (`q2_contains_indexset`,
  `q2_contains_empty_in_empty`).
- Q3, Q4. `contains(in:)` and `intersects(in:)` with a zero-length range answer `false`
  (`q3_contains_in`, `q3_contains_in_empty_set`, `q4_intersects_in`).
- Q5, Q6. On `{2, 3, 4, 10}`, (3, 0) counts zero indexes, (3, 8) three and
  (0, `NSNotFound`) four (`q5_count_in`, `q5_count_in_huge`). The range
  (0, `NSNotFound - 1`) gives count `NSNotFound - 1` and last index `NSNotFound - 2`
  (`q6_count_whole_range`).
- N2. `indexLessThanIndex(Int.min)` on `{2, 3}` answers 3 (`n2_less_than_index_intmin`); the
  other neighbours of -1 and `Int.min` answer as signed comparison gives
  (`n2_greater_or_equal_intmin` and the six others).
- S1. A search that finds nothing answers `NSNotFound`, and on the empty set the block is not
  called (`s1_index_none_pass`, `s1_index_empty`).
- S3. The index that passes in the call that sets the stop flag is the answer and is in the
  result (`s3_stop_answers_true_index`, `s3_stop_answers_true_indexes`).
- S4, S5. Filtering for odd indexes gives [1, 3, 11] (`s4_indexes_odd`). In a gap
  (5, 1), the single search sees no index and returns `NSNotFound`, and the set
  search returns [] (`s5_in_5_1`).
- E1, E2. Enumeration visits [1, 4, 9] after insertion out of order and [9, 6, 4, 1]
  in the reverse example (`e1_enumerate_insertion_order`, `e2_enumerate_reverse`).
  Reverse concurrent enumeration visits all 60 indexes once (`e2_enumerate_reverse_concurrent`).
- E4, X4. In the gap (7, 1), enumeration visits no indexes and the count agrees
  (`e4_enumerate_in_7_1`, `x4_count_equals_enumerated_7_1`).
- E5, M2. Adjacent and overlapping ranges merge into one (`e5_ranges_adjacent`,
  `m2_add_in_bridging`, `m2_add_in_overlap`).
- E7. `enumerateRanges(in:)` hands the block the intersections (`e7_ranges_in_2_5`,
  `e7_ranges_in_6_1`).
- E6, E8, E9. Reverse order gives (10, 1), (5, 3), (1, 2) (`e6_ranges_reverse`).
  Stopping on the first forward call gives just (1, 2) (`e8_ranges_stop`). Neither
  walk calls its block on an empty set (`e9_empty_enumerate`, `e9_empty_ranges`).
- G1, G3 to G6. After a call that copied indexes, the range is the part of the given one above
  the last index copied, even when nothing of the set is left in it (`g4_range_overshoots`:
  (21, 29)); a call that copied nothing leaves it (`g3_max_zero`, `g5_range_no_index`,
  `g6_empty_set`, the last step of `g1_page_chain`).
- H1 to H6. A shift at an absent index moves the indexes above it (`h1_shift_at_absent`); a left
  shift first deletes the stretch below the start (`h2_left_deletes`, `h2_left_wide`);
  `{2, 3}` at 2 by -5 is empty (`h3_left_past_zero`), and an index a left shift would move
  below 0 is dropped, not clamped: `{1, 6, 9}` at 6 by -7 is `{2}`
  (`h3_left_past_zero_keeps_below`, oracle run of 2026-12-08); `{NSNotFound - 2}` at 0 by 1 ends at
  `NSNotFound - 1` (`h4_right_to_notfound_by1`); `{1, 2}` at -1 by 1 is unchanged
  (`h6_negative_argument`).
- I1, I2, I5. The loop and array both give [2, 3, 7] (`i1_for_in_order`, `i1_array`).
  Five calls to `next()` give 2, 3, nil, nil, nil (`i2_iterator_exhausted`). The sequence
  queries give true, 8 and 12 (`i5_sequence_members`).
- I3, I4. The iterator reads the live set (`i3_iterator_live`: 1, 3, 9); `underestimatedCount`
  is the count (`i4_underestimated_one`, `i4_underestimated_three`).
- M3, M6. Adding a bridged copy of the receiver to itself leaves count 3, removing it
  gives count 0 (`m3_add_self`, `m6_remove_self`).
- M4. On `{1, 2}`, the count remains 2 after `remove(-1)` or `remove(NSNotFound)`
  (`m4_remove_negative`, `m4_remove_notfound`).
- M5, M7, M8. Removing (4, 2) from (1, 10) leaves (1, 3) and (6, 5)
  (`m5_remove_in_split`). Clearing gives count 0 and first index `NSNotFound`
  (`m7_remove_all`, `m7_remove_all_empty`). The copy still holds [1, 2, 3] in
  `m8_copy_unchanged_after_add`, `m8_copy_unchanged_after_remove` and
  `m8_copy_unchanged_after_remove_all`.
- P1, P2. Two empty sets compare equal (`p1_isequal_to_empty_empty`), as do the
  two classes holding [1, 2, 3] in both directions (`p2_equal_mixed_classes`).
  The mutable set of 1 and 2 compares unequal to the array [1, 2] (`p2_vs_array`).
- P4. Equal sets have equal hashes, `{1}` and `{2}` differ, `{}` and `{0}` differ, and the hash
  of a mutable set changes with `add` (`p4_hash_equal_sets`, `p4_hash_different`,
  `p4_hash_after_add`).
- P5, P6. For `{1, 2}`, `hashValue == hash` (`p5_hashvalue_vs_hash`) and the two
  classes together give one member of `Set<NSIndexSet>` (`p6_set_membership`).
- T1 to T4. The text is `<` the public class name `: 0x` the address `>` and then `(no indexes)`
  for the empty set, or `[number of indexes: N (in R ranges), indexes: (...)]` with each range
  written as its index or as `first-last`, separated by spaces (the eight `t1_description_*`,
  `t3_description_top`); `debugDescription`, `String(describing:)` and interpolation give the
  same text (`t2_debug_description`, `t2_describing`). The bridged and range-created sets
  have equal descriptions after address normalization (`t4_description_bridged`).
- X1, X2. The neighbour walk agrees with enumeration and iteration for 49 indexes in
  seven ranges (`x1_walk_enumerate_forin`). Range enumeration and `rangeView` agree
  on [(1, 2), (5, 3), (10, 1)] (`x2_ranges_vs_rangeview`).
- X3. A set changed while `enumerate(_:)` runs over it: the block sees the indexes as they were
  when the walk began (`x3_mutate_during_enumerate`: 1, 2).
- B1 to B11. Bridging answers an immutable object (`b1_bridge_contents`,
  `b3_bridge_inserted_mutable_kind`, `b11_indexes_result_bridged`), the same object for the
  same unchanged `IndexSet` (`b2_bridge_twice`) and for two empty ones (`b9_empty_identity`),
  another after a change (`b2_bridge_after_mutation`); an `NSIndexSet` comes back as itself
  (`b4_roundtrip_identity`). After adding to the mutable source, the bridged value still
  has count 2 and bridges back to a different object (`b5_mutable_then_add`).
  The `AnyHashable` base casts to `IndexSet` (`b7_anyhashable_base`). The wrapped set
  compares equal to the wrapped value and to the wrapped mutable set
  (`b7_anyhashable_equal`, `b7_anyhashable_mutable`).
- B6, B8. An array of numbers fails the conditional cast to `IndexSet`
  (`b6_any_array_to_indexset`). An `IndexSet` inside a bridged array appears as an
  `NSIndexSet` of count 2 (`b8_indexset_in_array`). Casting the array containing
  a three-index `NSIndexSet` to `[IndexSet]` gives a first element of count 3
  (`b8_array_to_indexsets`).
- B10. The receiver [1, 2, 3] contains the bridged [2, 3] and compares unequal to it.
  Removing and adding that argument gives [1] then [1, 2, 3] (`b10_members_with_bridged`).

Where the oracle goes past what the documentation states: [ISm] says `init(indexesIn:)`
raises only when the range passes the largest unsigned value, and [IS], [MIS] give valid
indexes as non-negative; the oracle stored -2 to 0 for (-2, 3) (`c3_range_negative_location`)
and ended the process for (`NSNotFound - 1`, 2), whose end does not pass the unsigned range
("Ended the process").

## On Linux

Built against the toolchain's Foundation (`make conform FILTER=Foundation/NSIndexSet` on the item
branch after the oracle's second run): 254 of 282 public probes pass, 27 fail and one is
quarantined. After `compile_NSIndexSet_getIndexes_maxCount_inIndexRange` was respelled (see "On
the target"), the same run (2026-12-08) printed 253 of 282 PASS, 27 FAIL, 1 NO_GOLDEN (that
probe: its golden records the earlier source, so it waits for the oracle's next run of the
area) and 1 QUARANTINED; the 27 are the same. Of the 27, three ended the process with signal 4 (`e4_enumerate_in_7_1`,
`s5_in_5_1`, `x4_count_equals_enumerated_7_1`: on `{1, 4, 6, 9}`, a one-index range that
holds no index of the set and lies between two of its indexes); by the first
letter of the memo item they are b 7, c 1, e 1, h 1, i 2, n 1, p 1, s 1, t 11, x 1 (`t` the
descriptions, which on Linux give only the class name and address; `b` the bridge's identity and
class of the bridged object). They are listed in `docs/known-gaps.md`. The five probes added
after the first run (`s5_in_reverse_*`, `e3_enumerate_stop_reverse*`,
`s6_concurrent_indexes_subset`) pass on Linux.

After the getIndexes compile probe was restored and `h3_left_past_zero_keeps_below` added and
recorded by the oracle, the same run (2026-12-08) printed 255 of 283 PASS, 27 FAIL and 1
QUARANTINED; the 27 are the same, and the new probe passes on Linux.

## On the target

With all 52 coding probes, `harness/limited make conform FILTER=Foundation/NSIndexSet`
reported **330/335 PASS (5 FAIL)** on the Nashi target. [Known gaps](../../known-gaps.md)
lists all five for `Foundation/NSIndexSetCoding`.

- R5. The target returns nil for `r5_unkeyed_decode_zero_with_new_error`
  and `r5_unkeyed_decode_zero_length_with_new_error`. Its reader initializes
  each field to zero and treats zero with a new error as a missing field.
  Both coders explicitly write zero. The simulator reads all three fields
  in each case and returns (0, 3) for the zero location and an empty set
  for the zero length. Both coders still report the error.
- R8. The target rejects (66, -1) in `r8_negative_length_end_above_64_single`
  because the end exceeds 64. The simulator returns an immutable set of
  count -1 and enumerates (66, -1). This result cannot be expressed as
  an ascending Swift `Range<Int>` with the same bounds.
- R8. The target passes `r8_total_sum_at` but returns nil for
  `r8_total_sum_over`. Increasing the contained range's length from 1 to 2
  raises the sum from `Int.max` to `Int.max + 1`. Nashi's `decodeRanges`
  checks that sum before merging. The simulator returns the same single
  range (0, `Int.max - 1`) in both cases.
- R10. Both sides report count 10 in `r10_negative_add_to_high`. On the
  target the existing index 70 puts the set outside the first 64 indexes.
  `add(in:)` inserts the signed range unchanged and `enumerateRanges`
  visits both ranges. The simulator makes no range callbacks.

A separate R8 discrepancy has no golden and is outside the five failures.
For integer fields (0, -1) the [oracle process ended](#ended-the-process).
Nashi's `decodedSpan` rejects the negative end and the initializer calls
`failWithError(_:)`. The IndexSets test with a keyed unarchiver expects
nil and a corruption error. The discarded probe used a custom decoder.

Before the two R5 zero-field probes, the same command went from
**327/331 PASS (4 FAIL)** to **329/331 PASS (2 FAIL)** after the reader
began checking for a new error at each field. Both
`r5_unkeyed_decode_error_after_count` and `r5_unkeyed_decode_error_mid`
then passed. The new error accompanies a nonzero value in both records.

### First landing repair

Before those additions, `make conform FILTER=Foundation/NSIndexSet` reported
318/318 public probes PASS on the Nashi target, including the first 35 coding probes.

The landing repair uses the simulator records [R1–R11](#archive-fields-and-malformed-records-observed).
The keyed encoder omits data for zero ranges and supplies mutable data
for multiple ranges. The decoder checks for the data key before requesting
`NSData`, which allows secure decoding of its mutable subclass. The
recording coder can override `failWithError(_:)`. The decoder checks each
range end before adding its length to the total (R8). Incomplete unkeyed
records and further negative inputs are under
[Not probed](#not-probed).

### Coding baseline before the landing repair

On 2026-12-12, after the oracle recorded the 35 coding probes and the
quarantined `s6_concurrent_indexes` was discarded ("Not stable"),
`make conform FILTER=Foundation/NSIndexSet` reported 290/318 PASS (28 FAIL)
against the Nashi target. [Known gaps](../../known-gaps.md) lists all 28 for
`Foundation/NSIndexSetCoding`.

- Seven new probes pass. For both classes, the keyed logs for one and two
  ranges and the single-range archive match. The mutable R11 round trip also passes.
- R1, R5, R6. The target wrote empty data for the empty set, used keyed calls
  even for an unkeyed coder and archived the two-range bytes as a standalone
  data element. The simulator results are [below](#archive-fields-and-malformed-records-observed).
- R7–R9. All 14 decoder probes failed to compile. The target declared
  `failWithError(_:)` in an `NSCoder` extension that prevented the recording
  coder from overriding it. These results give no target decoder observations.
- R10. The difference started before archiving. The target enumerated (-3, 5)
  where the simulator enumerates (61, 3). The counts after decoding are 6
  and 4 respectively, then 7 and 5 after `add(2)`.

`NSIndexSet` implements `init(coder:)` and `encode(with:)` and
`NSMutableIndexSet` inherits them. The golden of `Foundation/NSCoding/r9_indexset` records
successful secure archiving of `IndexSet([1, 2, 5])`, no throw or error on decoding with
`[NSIndexSet.self]` and the indexes [1, 2, 5]. That probe observes only the bridge.
R1–R11 below separately cover the archive fields and coder calls on the simulator.

In a separate interoperability check with [CL], Swift 6.4.3 on Linux wrote
secure archives of an empty set, one range (128, 129), and four ranges
(0, 2), (128, 129), (16384, 1), (`NSNotFound - 1`, 1). The target read
and enumerated those ranges and wrote new secure archives. [CL] read back
the original indexes and class in each case, including the four ranges
sent as an `NSMutableIndexSet`. `IndexSetTests.testSecureArchivesInteroperateWithCorelibs`
checks both directions. This leaves iOS archive interchange unverified.

### Earlier target trials

Before the coding probes, on 2026-12-12, the listed area reached 283/284 PASS
(1 QUARANTINED). Both `NSRangePointer` compile probes and the four earlier
`NSArray` cases passed.

On 2026-12-08 the trial listing reached 277 of 283 PASS, 5 FAIL and 1 QUARANTINED.
Four probes needed `NSArray(array:)` or `NSArray.firstObject` (`b6_any_array_to_indexset`,
`b8_array_to_indexsets`, `b8_indexset_in_array`, `p2_vs_array`). The fifth,
`compile_NSIndexSet_getIndexes_maxCount_inIndexRange`, needed `NSRangePointer`.
On 2026-12-12 only the missing alias still prevented type-checking. Before the alias
was added, the unlisted run against the toolchain printed 255 of 283 PASS, 27 FAIL
and 1 QUARANTINED.

## For the implementer

- `NSIndexSet` and `NSMutableIndexSet` are `NSObject` subclasses holding sorted, disjoint
  ranges. Adjacent ranges merge (E5, M2).
- `NSIndexSetIterator` reads the live set ([OvN], I3).
- The bridge follows [OvI] (D29, D30) as far as the goldens of B1–B11 agree with it; where a
  golden disagrees, the golden decides.
- `Foundation/IndexSet` declares `ReferenceConvertible` and `ReferenceType`
  (`docs/spec/Foundation/IndexSet.md`, "Declarations").

### Archive fields and malformed records (observed)

The six cases in each of the R1, R5 encoding, R6 and R7 groups use the
suffixes `empty`, `single` and `two`, each followed by
`_immutable` or `_mutable`. The ranges are (location, length). Both classes
give the same encoder logs for each input.

| Input | R1–R4 keyed calls in order (`r1_keyed_*`) | R5 unkeyed values in order (`r5_unkeyed_*`) |
|---|---|---|
| Empty | `Int NSRangeCount 0` | 0 |
| (128, 129) | `Int NSRangeCount 1`, `Int NSLocation 128`, `Int NSLength 129` | 1, 128, 129 |
| (2, 7), (128, 129) | `Int NSRangeCount 2`, `object NSRangeData data:020780018101` | 2, 2, 7, 128, 129 |

The keyed calls use `encode(_:forKey:)`. The bytes agree with the low-group-first
packing in [CL]. Each unkeyed value is a separate `encodeValue(ofObjCType:at:)`
call with type `I`. For a mutable set with (2^32 + 5, 1),
`r5_unkeyed_wide_index` records 1, 5, 1. For (1, 2^32 + 3),
`r5_unkeyed_wide_length` records 1, 1, 3. Both logs show only the low
32 bits of the wide field.

**R5 decoding.** Each request logged by the unkeyed decoder is
`decodeValue(ofObjCType:at:)` with type `I`. All six calls to `NSIndexSet(coder:)`
return a set and none calls `failWithError(_:)`. Each coder writes every
requested value. In the two zero-field cases it writes the zero before
setting its error on that same request. With a zero location the initializer
still requests the length. With a zero length the result is an empty set.

| Public probe | Values supplied | Requests | Count and enumerated ranges | Coder error |
|---|---|---:|---|---|
| `r5_unkeyed_decode_single` | 1, 40, 3 | 3 | 3, (40, 3) | nil |
| `r5_unkeyed_decode_two` | 2, 2, 7, 128, 129 | 5 | 136, (2, 7), (128, 129) | nil |
| `r5_unkeyed_decode_error_after_count` | 2, 2, 7, 128, 129 | 5 | 136, (2, 7), (128, 129) | Set after value 1, still set at return |
| `r5_unkeyed_decode_error_mid` | 2, 2, 7, 128, 129 | 5 | 136, (2, 7), (128, 129) | Set after value 3, still set at return |
| `r5_unkeyed_decode_zero_with_new_error` | 1, 0, 3 | 3 | 3, (0, 3) | Set on the zero location, still set at return |
| `r5_unkeyed_decode_zero_length_with_new_error` | 1, 40, 0 | 3 | 0, no ranges | Set on the zero length, still set at return |

**R6.** In `r6_archive_*`, all six secure archives are readable. Each set
dictionary has `$class` and the integer fields above. The empty and single
archives have three entries in `$objects`. The two-range archives have five.
Their set dictionary also has `NSRangeData` classified as `other`. A second
dictionary has `$class` and `NS.data` containing `020780018101`. No archive has
a standalone `Data` element. See [ValueClasses R2](ValueClasses.md#r-archiving)
for the `NS.bytes` key seen by a custom data encoder. The recorded `$classname` followed by `$classes` is

- `NSIndexSet` followed by [`NSIndexSet`, `NSObject`] for immutable sets.
- `NSMutableIndexSet` followed by [`NSMutableIndexSet`, `NSIndexSet`, `NSObject`] for mutable sets.
- `NSMutableData` followed by [`NSMutableData`, `NSData`, `NSObject`] before the set class in both two-range archives.

**R7.** The decoder and round-trip probes in R7–R11 record mutability
with `isKind(of: NSMutableIndexSet.self)`. In `r7_decode_*`, each initializer
returns a set enumerating the input ranges above. Only
`NSMutableIndexSet(coder:)` passes the mutable class check. Neither reports
an error or calls `failWithError(_:)`. Both first request
`decodeInteger(forKey: "NSRangeCount")`.

| Record | Further requests in order | Set count |
|---|---|---|
| Empty | None, even though the decoder offers empty data | 0 |
| Single | Integer `NSLocation`, integer `NSLength` | 129 |
| Two | `containsValue(forKey:)`, then `decodeObject(forKey:)` for `NSRangeData` | 136 |

**R8.** Each record below returns a non-nil, nonmutable set with nil coder
error and no failure call. The `_single` records in the table use the R7
single requests. All others in the table use the two-range requests.
The first three results show the sorted union. [CL] keeps the input order
and separate ranges.

| Public probe | Supplied ranges | Count | Enumerated ranges |
|---|---|---:|---|
| `r8_adjacent` | (0, 4), (4, 2) | 6 | (0, 6) |
| `r8_overlap` | (0, 4), (3, 3) | 6 | (0, 6) |
| `r8_unordered` | (4, 2), (0, 2) | 4 | (0, 2), (4, 2) |
| `r8_negative_length_single` | (5, -1) | 59 | (5, 59) |
| `r8_negative_length_below_minus_one_single` | (12, -4) | 52 | (12, 52) |
| `r8_negative_length_end_above_64_single` | (66, -1) | -1 | (66, -1) |
| `r8_negative_length_data` | (5, -1), (40, 3) | 59 | (5, 59) |
| `r8_at_limit_data` | (2, 1), (`Int.max - 1`, 1) | 2 | (2, 1), (`Int.max - 1`, 1) |
| `r8_total_sum_at` | (0, `Int.max - 1`), (1, 1) | `Int.max - 1` | (0, `Int.max - 1`) |
| `r8_total_sum_over` | (0, `Int.max - 1`), (1, 2) | `Int.max - 1` | (0, `Int.max - 1`) |

The last two records have lengths totaling `Int.max` and `Int.max + 1`
respectively. Both ends fit in each record. The second range lies inside
the first, and both results count the shared indexes only once.

Three more records supply `NSRangeCount` 1 and only `NSRangeData` alongside it.
The bytes represent (12, -4) in `r8_negative_length_below_minus_one_data`,
(66, -1) in `r8_negative_length_end_above_64_data` and (0, -1) in
`r8_negative_length_end_below_zero_data`. Each log shows the R7 single
requests. The coder returns zero for both missing integer fields. All three
produce a nonmutable set of count zero with no ranges, failure call or error.
None requests `NSRangeData`.

See [Ended the process](#ended-the-process) for the integer record (0, -1),
the past-limit cases and the record whose lengths also overflow in total.

**R9.** Both `r9_error_override` and `r9_error_failwith` record the R7
two-range requests and an immutable result of count 136 enumerating (2, 7),
(128, 129). The error still has domain `R9` and code 1. The failure logs are
empty and [`R9 1`] respectively, the latter from the call before decoding.

**R10–R11.** Both secure round trips succeed with `NSMutableIndexSet` and
`NSIndexSet` allowed. Both decoded objects pass the mutable class check and cast
before `add(_:)`. The probes then record the count and ranges on that object.

- `r10_negative_build` adds (-3, 5) and (`NSNotFound - 1`, 1). Already before
  archiving, count is 4 and the ranges are (61, 3), (`Int.max - 1`, 1).
  `r10_negative_roundtrip_add` records the same result after decoding.
  `add(2)` gives count 5 and (2, 1), (61, 3), (`Int.max - 1`, 1).
- Two R10 probes check insertion before any archiving. Adding (-6, 9) to
  {8} gives count 7 and (8, 1), (58, 6) in `r10_negative_add_to_low`.
  Adding the same range to {70} gives count 10 but no calls to the range
  enumeration block in `r10_negative_add_to_high`.
- `r11_roundtrip_add` decodes (2, 3), (10, 1) with count 4. Index 4 is
  already present, so `add(4)` leaves both the count and ranges unchanged.
