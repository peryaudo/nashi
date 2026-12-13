<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/IndexPath

Spec memo for the value type `IndexPath`, the class `NSIndexPath`, and the bridge between them
(PROMPT.md §7.6 step 2). Every statement is an own-words summary of the cited page or source;
nothing is quoted. "Unspecified" marks what the sources do not settle; each item is stated so that
a probe's answer tells the open possibilities apart, and names the inputs that settle it. Probe
names will be relative to `conformance/probes/Foundation/IndexPath/`; holdout probes are counted
but never named here (PROMPT.md §7.4).

## Sources

Fetched 2026-12-13 from developer.apple.com (the JSON form of each page under
`https://developer.apple.com/tutorials/data/documentation/...`), one page at a time, more than one
second apart. The exact URL of every symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Page or source |
|---|---|
| [IP] | https://developer.apple.com/documentation/foundation/indexpath |
| [IP.*] | the member pages below [IP]: `init()`, `init(index:)`, `init(arrayliteral:)`, `init(indexes:)-7auqk` (Array), `init(indexes:)-55we8` (generic Sequence), `element`, `index`, `indices`, `startindex`, `endindex`, `subscript(_:)-6p6ul` (one node), `subscript(_:)-4pgu1` (Range), `+(_:_:)`, `+=(_:_:)`, `append(_:)-6dxrh` (IndexPath), `append(_:)-6vsd5` (Array), `append(_:)-7qv6f` (Element), `appending(_:)-93eco` (Element), `appending(_:)-53tcl` (IndexPath), `appending(_:)-174v0` (Array), `compare(_:)`, `droplast()`, `index(after:)`, `index(before:)`, `makeiterator()` |
| [IP.ui] | `row`, `item-6rh8l`, `init(item:section:)-359jo`, `init(item:section:)-rib` below [IP]: read only to place them out of scope |
| [NIP] | https://developer.apple.com/documentation/foundation/nsindexpath |
| [NIP.*] | the member pages below [NIP]: `init(index:)`, `init(indexes:length:)`, `init(coder:)`, `length`, `adding(_:)`, `removinglastindex()`, `compare(_:)`, `index(atposition:)`, `getindexes(_:range:)`, `getindexes(_:)`, `row` (scope only) |
| [req] | the protocol requirement pages under https://developer.apple.com/documentation/swift/ (`collection/count`, `customstringconvertible/description`, `customdebugstringconvertible/debugdescription`, `customreflectable/custommirror`, `hashable/hash(into:)`, `equatable/==(_:_:)`, the four operators of `comparable`, `encodable/encode(to:)`, `decodable/init(from:)`, `expressiblebyarrayliteral/arrayliteralelement`), and under https://developer.apple.com/documentation/foundation/ `referenceconvertible/referencetype`, `nscopying/copy(with:)`, `nscoding/encode(with:)`, `nssecurecoding/supportssecurecoding`; `NSIndexPath.init()` is https://developer.apple.com/documentation/objectivec/nsobject-swift.class/init() |
| [OSS] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/IndexPath.swift, Apple's official open source (Apache-2.0 with the runtime library exception), vendored at `ThirdParty/swift-foundation/Sources/FoundationEssentials/IndexPath.swift` with changes listed in the vendor README |

## Scope

- In: the struct `IndexPath` with the 25 members [IP] lists under its Foundation topics, its
  conformances, and the members those conformances require; the class `NSIndexPath` with its ten
  members of Foundation, `init()` inherited from `NSObject`, its conformances and the members
  `NSCopying`, `NSCoding` and `NSSecureCoding` require; the bridge between the two (the
  conformance of `IndexPath` to `ReferenceConvertible` and `_ObjectiveCBridgeable`, and the
  custom `AnyHashable` form of `NSIndexPath`), which only [OSS] describes. `api-docs` lists them
  in 88 entries. The `struct IndexPath` entry retains main's area `Foundation/TypeIndex`
  and compile probe `Foundation/TypeIndex/compile_IndexPath` (ADR-0137). The other 87
  entries are under `Foundation/IndexPath`.
- The bridge's members and the two protocols with a leading underscore are not public, so no
  probe names them (PROMPT.md §2.3a) and their eight `api-docs` entries name no compile probe.
  The bridge is observed through public syntax alone: `as`, `as?`, `as!` and `AnyHashable`.
- Out: `row`, `section`, `item`, `init(row:section:)`, `init(item:section:)` of `IndexPath` and
  `row`, `section`, `item`, `init(forRow:inSection:)`, `init(forItem:inSection:)` of
  `NSIndexPath`. [IP] and [NIP] list them, but they are added by UIKit (the identifier of the
  `IndexPath.row` page names the UIKit extension, and [NIP] says UIKit adds those members) or by
  AppKit for `NSCollectionView` ([IP.ui], introduced in macOS 10.9). They belong to UIKit's own
  areas. A probe of this area never names them.
- Out: the members `IndexPath` receives from default implementations of `Collection`,
  `BidirectionalCollection`, `RandomAccessCollection`, `MutableCollection` and `Sequence` (`first`,
  `last`, `reversed()`, `map`, `index(_:offsetBy:)`, ...), except `count`, which [OSS] implements
  itself and is recorded as a requirement member of `Collection`. Probes may use the defaults as
  interaction cases.
- Not in `api-docs`: `Copyable`, `Escapable` and `SendableMetatype` of the "Conforms To" lists,
  marker protocols with nothing to declare.
- Overloads share a `name` in `api-docs` (`init(indexes:)`, `subscript(_:)`, `append(_:)`,
  `appending(_:)`); `declaration` and `url` tell them apart.
- `NSIndexPath.getIndexes(_:)` is marked deprecated at 27.3 on every platform by [NIP.*]; it is
  declared with that availability.

## Documented behavior

### `IndexPath` [IP], [IP.*]

- D1. A value listing indexes; read in order, each index picks a child among the children of the
  node reached so far, so the whole list names one node of a tree of nested arrays.
- D2. `init()` makes the path with no indexes. `init(index:)` makes a path of the one index.
  `init(indexes:)` takes an array, or any sequence of `Int`, and keeps its elements in order.
  `init(arrayLiteral:)` does the same for a literal.
- D3. `Element` is `Int`; `Index` is the index type of `Array<Int>` (so `Int`); `Indices` is
  `DefaultIndices<IndexPath>`.
- D4. `startIndex` is the position of the first node; `endIndex` is one past the last.
  `index(after:)` and `index(before:)` give the neighboring position.
- D5. The one-node subscript reads or writes a single index. The range subscript reads or writes
  a contiguous run of nodes as an `IndexPath`.
- D6. `+` joins two paths into a new one; `+=` appends the right path to the left one in place.
  `append(_:)` adds, in place, another path, an array of indexes, or one index at the end;
  `appending(_:)` does the same and returns a new path.
- D7. `compare(_:)` orders two paths as a depth-first traversal of the tree would visit them.
- D8. `dropLast()` returns the path without its last index.
- D9. `makeIterator()` returns an `IndexingIterator` over the nodes.
- D10. `IndexPath` conforms to `Comparable`, `Hashable`, `Codable`, `MutableCollection`,
  `RandomAccessCollection`, `ExpressibleByArrayLiteral`, the three string and mirror protocols,
  `Sendable`, and `ReferenceConvertible` with `NSIndexPath` as its reference type.

### `NSIndexPath` [NIP], [NIP.*]

- D11. The reference counterpart of `IndexPath` with the same meaning (D1); in Swift it bridges to
  `IndexPath`. It is a subclass of `NSObject` and conforms to `NSCopying`, `NSCoding`,
  `NSSecureCoding`, `Hashable`, `Equatable`, `CVarArg` and the two string protocols.
- D12. `init(index:)` makes a one-node path. `init(indexes:length:)` copies the first `length`
  indexes from the pointer; it is the designated initializer.
- D13. `length` is the number of nodes.
- D14. `adding(_:)` returns the receiver's indexes with one more index at the end, as an
  `IndexPath` in Swift. `removingLastIndex()` returns the receiver's indexes without the last one;
  for a receiver of length 0 or 1 the result is empty (never nil on iOS).
- D15. `compare(_:)` answers ascending when the receiver comes first in depth-first order,
  descending when it comes after, and same when they are the same path. Passing nil is undefined
  (not expressible from Swift, whose parameter is a non-optional `IndexPath`).
- D16. `index(atPosition:)` gives the index at a node, counting from zero, and `NSNotFound` for a
  node outside the path.
- D17. `getIndexes(_:range:)` copies the indexes at the positions of the range into a buffer the
  caller allocates; a range whose end passes the length raises a range exception.
  `getIndexes(_:)` copies all indexes; the buffer must hold at least `length` of them.

## From Apple's official OSS [OSS]

[OSS] is the source of the value type itself; its behavior is what Nashi already runs, and the
golden decides where the simulator differs (ADR-0099: the vendored type is corrected to the
goldens). What it states:

- O1. Storage takes four forms (empty, one index, two indexes, an array); every operation
  normalizes to the shortest form, so the form is never observable through equality.
- O2. `==` compares the index lists. `hash(into:)` feeds the count and then each index.
- O3. `compare(_:)` walks the common prefix and answers by the first differing index; if the
  prefix is equal, the shorter path comes first; equal length and indexes give same. `<`, `<=`,
  `>`, `>=` are defined through `compare(_:)`.
- O4. `description` and `debugDescription` are those of the `Array<Int>` of the indexes
  (`[]`, `[5]`, `[1, 2]`); `customMirror` lists the indexes as unlabeled children with display
  style `collection`.
- O5. `Codable`: a keyed container with the one key `indexes` (an `Int`-backed `CodingKey`
  enum, so string value `indexes`, int value 0), holding a nested unkeyed container of the
  indexes in order. Decoding reads every element of that container as `Int`.
- O6. `dropLast()` of the empty path is the empty path.
- O7. The one-node subscript and the range subscript trap when the position or range lies outside
  `0...count`; the range subscript returns a path whose positions start at 0 again.
- O8. `count`, `startIndex`, `endIndex`, `index(after:)`, `index(before:)` are those of the index
  array: `startIndex` is 0, `endIndex` is `count`, and the two index functions add or subtract
  one without a bounds check.
- O9. Bridge: `IndexPath` to `NSIndexPath` makes `NSIndexPath()` for the empty path,
  `init(index:)` for one index, and `init(indexes:length:)` otherwise; `NSIndexPath` to
  `IndexPath` reads `length` and the indexes. The conditional bridge always succeeds; bridging nil
  unconditionally gives the empty path. `AnyHashable` of an `NSIndexPath` is the `AnyHashable` of
  the bridged `IndexPath`.

## Questions for the oracle

Each item names the inputs whose answers settle it. Paths are written as their indexes.

### Value type

- U1. `description`, `debugDescription`, `String(reflecting:)` and `"\(p)"` of `[]`, `[5]`,
  `[1, 2]`, `[1, 2, 3]`, `[-1, Int.max]`: the Array form of O4, or another text. Record the strings.
- U2. `Mirror(reflecting:)` of `[1, 2, 3]`: display style (`collection` or other), child count,
  child labels (nil or text), and child values; and `dump` of `[1, 2]`.
- U3. `compare(_:)` and the four operators for: `[]` vs `[]`, `[]` vs `[0]`, `[1]` vs `[1, 0]`,
  `[1, 2]` vs `[1, 3]`, `[2]` vs `[1, 9]`, `[-1]` vs `[0]`, `[Int.min]` vs `[Int.max]`, and the
  same pairs swapped. Ascending, same or descending for each (O3 predicts prefix first).
- U4. `==` and equality of `hashValue` within one process between paths built differently with the
  same indexes: `IndexPath(indexes: [1, 2])`, `[1, 2]` literal, `IndexPath(index: 1).appending(2)`,
  `IndexPath(indexes: [1, 2, 3]).dropLast()`, `IndexPath(indexes: 1...2)`. Equal or not; hashes
  equal or not. Raw hash values are seeded per process and are not recorded.
- U5. `dropLast()` of `[]`, `[7]`, `[1, 2]`, `[1, 2, 3]`: the remaining indexes (O6 predicts `[]`
  for `[]`).
- U6. `append`/`appending`/`+`/`+=` of each operand kind to `[]` and to `[1, 2]`, with operands
  `[]`, `[3]`, `[3, 4]`, `[3, 4, 5]`: resulting indexes, and that `appending` leaves the receiver
  unchanged.
- U7. Range subscript get on `[1, 2, 3, 4]` for `0..<0`, `1..<3`, `2..<4`, `4..<4`: result indexes,
  and its `startIndex`/`endIndex` (0-based per O7, or the slice's bounds).
- U8. Range subscript set on `[1, 2, 3]`: `p[1..<2] = [7, 8, 9]`, `p[0..<3] = []`,
  `p[3..<3] = [4]`, `p[0..<0] = [0]`: resulting indexes (replacement may change the length, or not).
- U9. One-node subscript set: `p[0] = 9` on `[1]`, `[1, 2]`, `[1, 2, 3]`; resulting indexes.
- U10. `index(after: endIndex)`, `index(before: startIndex)`, `index(after: -5)` on `[1, 2]`:
  returned value (O8 predicts `endIndex + 1`, `-1`, `-4`) or the process ends.
- U11. `count`, `startIndex`, `endIndex`, `indices` elements, `first`, `last`, `Array(p)`,
  `reversed()` of `[]`, `[1]`, `[1, 2, 3]`.
- U12. `init(indexes:)` from a lazy sequence, a `Set` of one element, a `stride`, and an empty
  sequence; resulting indexes.
- U13. `JSONEncoder` (with `.sortedKeys`) output for `[]`, `[1]`, `[1, 2]`, `[1, 2, 3]`,
  `[-1, Int.max]`: the text (O5 predicts `{"indexes":[...]}`).
- U14. `JSONDecoder` of `{"indexes":[]}`, `{"indexes":[4,5]}`, `{"indexes":[1.5]}`, `{"indexes":"x"}`,
  `{}`, `[1,2]`, `{"indexes":[1],"extra":0}`: the value, or the `DecodingError` case and its coding
  path (keys' string values) for the failures.
- U15. `PropertyListEncoder` (XML and binary) of `[1, 2]` and decoding back: the XML text and the
  decoded value.
- U16. `IndexPath` as a key of a `JSONEncoder`-encoded `[IndexPath: Int]` with one entry: output
  text (array of alternating key and value, or an error).

### Class

- U17. `length` and `index(atPosition:)` for `NSIndexPath()`, `NSIndexPath(index: 4)`,
  `NSIndexPath(indexes: [1, 2, 3], length: 3)`, `NSIndexPath(indexes: [1, 2, 3], length: 2)`,
  `NSIndexPath(indexes: nil, length: 0)`; positions 0, `length - 1`, `length`, -1, `Int.max`:
  the index, or `NSNotFound` (D16 says out-of-range nodes give `NSNotFound`; whether -1 counts as
  outside is open).
- U18. `description` and `debugDescription` of `NSIndexPath()`, `(index: 0)`, `[1, 2]`,
  `[1, 2, 3]`, with the address replaced by a fixed token if one appears: the text form, recorded
  whole for these inputs (whether it shows the length, the indexes and their separator).
- U19. `adding(_:)` with 0, -1, `Int.max` on `NSIndexPath()` and on `[1, 2]`; `removingLastIndex()`
  on `NSIndexPath()`, `(index: 1)`, `[1, 2]`, `[1, 2, 3]`: resulting `IndexPath` values (D14
  predicts empty for length 0 and 1).
- U20. `NSIndexPath.compare(_:)` for the pairs of U3, receiver bridged from the left operand:
  ascending, same or descending; and whether it agrees with `IndexPath.compare(_:)` on each pair.
- U21. `isEqual(_:)`, `==` and `hash` between `NSIndexPath(index: 1)`,
  `NSIndexPath(indexes: [1], length: 1)` and `[1] as NSIndexPath`; between `[1, 2]` and `[2, 1]`;
  and `isEqual` of an `NSIndexPath` with an `NSNumber`, an `NSArray` of the same integers, and nil:
  true or false. Whether `hash` of equal objects is equal; `hash` of `NSIndexPath()`, `(index: 0)`,
  `(index: 1)`, `[1, 2]` recorded as numbers, which tells whether it is a fixed function of the
  indexes across runs (the same probe run twice).
- U22. Identity: `NSIndexPath(index: 1) === NSIndexPath(index: 1)`,
  `NSIndexPath(indexes: [1, 2], length: 2) === NSIndexPath(indexes: [1, 2], length: 2)`,
  `NSIndexPath() === NSIndexPath()`: whether equal paths are one shared object.
- U23. `copy()` of `NSIndexPath()`, `(index: 3)` and `[1, 2, 3]`: whether the copy is the same
  object (`===`), its class, and its indexes.
- U24. Class of the objects: `NSStringFromClass(type(of:))` and `type(of: x) == NSIndexPath.self`
  for `NSIndexPath()`, `(index: 1)`, `[1, 2]`, `[1, 2, 3]` made by each initializer and by bridging
  from `IndexPath`: exactly `NSIndexPath` or a subclass name, recorded per input.
- U25. `getIndexes(_:range:)` with ranges `(0, 0)`, `(0, length)`, `(1, 1)`, `(length, 0)` on
  `[1, 2, 3]`, into a buffer prefilled with -9: the buffer afterwards (which slots are written).
  `getIndexes(_:)` on `[1, 2, 3]` and on `NSIndexPath()` likewise.
- U26. `NSIndexPath.supportsSecureCoding`: true or false.
- U27. `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding: true)` of
  `NSIndexPath()`, `(index: 5)`, `[1, 2]`, `[1, 2, 3]`, `[-1, Int.max]`, re-read with
  `PropertyListSerialization` and printed with `$objects` and keys sorted: the keys and values of
  the object's dictionary (key names, whether a single index and longer paths use different keys,
  how indexes are stored: numbers, a data blob, its byte order and width). Record each archive
  whole.
- U28. Unarchiving the archives of U27 with `unarchivedObject(ofClass: NSIndexPath.self, from:)`:
  equal to the original or not, and the class of the result.
- U29. Encoding a subclass of `NSIndexPath` defined by the probe that adds nothing: archived class
  name and what unarchiving it as `NSIndexPath` gives.

### Bridge

- U30. `IndexPath` to `NSIndexPath` by `as` for `[]`, `[4]`, `[1, 2]`, `[1, 2, 3]`: `length`,
  the indexes, and the class (U24); and back by `as IndexPath`: equal to the start.
- U31. `NSIndexPath` to `IndexPath` through `Any`: `(x as Any) as? IndexPath` and
  `(x as AnyObject) as? IndexPath` succeed or not; `([1, 2] as IndexPath as Any) as? NSIndexPath`
  likewise.
- U32. `AnyHashable(NSIndexPath(index: 1)) == AnyHashable(IndexPath(index: 1))`, and the
  `base` type of `AnyHashable(NSIndexPath(index: 1))` (O9 predicts `IndexPath`); a `Set<AnyHashable>`
  holding both has count 1 or 2.
- U33. `[IndexPath]` of `[[0], [1, 2]]` as `NSArray`: element class and indexes; an `NSArray` of
  `NSIndexPath` cast `as? [IndexPath]`: succeeds, values.
- U34. `String(describing:)` of a bridged `NSIndexPath` against U18's text: identical or not.

### Identity, secure coding, malformed archives and signed descriptions

- U35. `===` between two separate `init(indexes:length:)` calls with equal indexes: three, four,
  ten and a hundred nodes; `[8191]`, `[8192]`, `[8192, 1]`, `[1, 8192]`, `[8192, 8192]`, three
  nodes of 1048576 and `[1 << 32]`; `[-1]`, `[-1, -2]`, `[Int.min]`, `[Int.max]`,
  `[Int.min, Int.max]`, `[1, -1, 1]`. Shared or not, per input. Probes `ns_identity_long_paths`,
  `ns_identity_large_indexes`, `ns_identity_signed_extremes`.
- U36. A path unarchived while its original is alive, for `[]`, `[5]`, `[1, 2]`, `[1, 2, 3]`,
  three nodes of 8192 and `[-1, Int.min]`: the same object or a fresh equal one. Probe
  `ns_identity_decoded_against_live`.
- U37. `===` between a base instance and a subclass instance, and between two subclass
  instances, all of `[1, 2]`. Probe `ns_identity_base_and_subclass`.
- U38. Secure archiving of a subclass that overrides `supportsSecureCoding` (returning true) and
  `init(coder:)`: archived or the error code, what decoding gives, and how often the override of
  `init(coder:)` runs. Probe `ns_subclass_archive_secure_coding_declared`.
- U39. Unarchiving hand-written XML keyed archives of `NSIndexPath` that have a negative
  `NSIndexPathLength`; lack the value, the data, the length or some of the indexes; end inside a
  variable-length integer; hold one wider than 64 bits; or have bytes after the last index:
  the decoded path, or the error domain and code. Each probe includes a control archive. Probes
  `ns_decode_negative_count`, `ns_decode_missing_value`, `ns_decode_truncated_varint`,
  `ns_decode_overflowing_varint`, `ns_decode_trailing_bytes`.
- U40. The XML element written under `NSIndexPathValue` for one-node paths of -1, `Int.min` and
  `Int.max`, and the index decoded from it: signed or unsigned. Probe
  `ns_archive_negative_singleton`.
- U41. `description` and `debugDescription` of `[-1]` and `[Int.min, Int.max]`: signed decimals,
  unsigned ones or another form. Probe `ns_description_signed_indexes`.
- U42. `hash` where a large first index and a large last index reach the same shifted bits:
  paths of two, three and seven nodes with zeros between, for the first and last indexes
  `(1 << 28, 1)`, `(3 << 28, 1)`, `(-1, -1)`, `(Int.max, Int.max)` and `(1 << 40, 1 << 10)`, each
  alone and together. Probe `ns_hash_endpoint_overlap`.
- U43. `isEqual`, `==` and `hash` between a base instance and a subclass instance of `[1, 2]` and
  `[8192, -1]`, in both directions. Probe `ns_subclass_equality_and_hash`.
- U44. A coder without keyed coding: the type encodings and values `encode(with:)` passes to it
  for `[]`, `[5]`, `[1, 2]` and `[-1, 8192, 3]`, and what `init(coder:)` returns from a matching
  reader. Also the keys and values it passes to a coder that allows keyed coding, for the same
  paths. Probes `ns_coder_unkeyed_before_encode`, `ns_coder_keyed_calls`.
- U45. Range subscript set on paths of fewer than three nodes: inserting two or three nodes at
  `1..<1` and replacing `1..<2` with two or three on `[1, 2]`; other length changes on `[]`,
  `[5]` and `[1, 2]`; reading `1..<1` of `[1, 2]`. Probes `range_set_pair_replace_tail`,
  `range_set_short_paths`, `range_set_around_pair`, `range_get_pair_middle`.
- U46. `===` between separate initializations of equal paths of five through nine small indexes,
  which locates the identity cutoff between the four- and ten-node samples of U35. Probe
  `ns_identity_middle_lengths`.
- U47. Secure and nonsecure archiving, and reading back, of a subclass that inherits a
  `supportsSecureCoding` override from an intermediate subclass. Probe
  `ns_subclass_archive_inherited_secure`.
- U48. A subclass archive read by `NSKeyedUnarchiver(forReadingFrom:)` with
  `requiresSecureCoding` false: the path and class, or the error code. Subclasses inheriting
  `supportsSecureCoding` from the base (one also overriding `init(coder:)`, counting its calls),
  and a leaf under an intermediate override next to that intermediate. The reads of U29 and U47
  all require secure coding, so they do not settle this. Probes
  `ns_subclass_archive_nonsecure_read`, `ns_subclass_archive_nonsecure_read_inherited`.

## Not probed

- C1. One-node subscript get or set at a position outside `0..<count` (for example `[1, 2][2]`,
  `[][0]`, `[1][-1]`): the process ends per O7. Precondition: `0 <= position < count`. Bounding
  probes: U9 and U11 read and write the last valid position.
- C2. Range subscript get or set with a range outside `0...count` (for example `[1, 2][1..<3]`):
  the process ends per O7. Precondition: `0 <= lower <= upper <= count` (a set has one more, see
  "Ended the process"). Bounding probes: U7 and U8 use `count..<count` and `0..<count`.
- C3. `getIndexes(_:range:)` with `location + length > self.length`: [NIP.*] says it raises a range
  exception, which ends a Swift process. Precondition: the range lies inside the path. Bounding
  probe: U25 with `(length, 0)` and `(0, length)`.
- C4. `NSIndexPath(indexes: nil, length: n)` with `n > 0`, and a negative `length`: not settled by
  any page; whether the process ends is open. Inputs that would settle it: `(nil, 1)`, `(p, -1)`.
  Not probed, because a probe that may crash would be discarded and gives no golden.
- C5. Decoding an `IndexPath` from JSON whose indexes overflow `Int` (`{"indexes":[1e30]}`): the
  decoder's own error, belonging to `Foundation/JSONDecoder`; not probed here.

## Ended the process

Calls that ended the oracle's process through no fault of the probe's own code (R64).

- E1. Range subscript set. Receiver: an `IndexPath` of two nodes, `[1, 2]`. Inputs: range `1..<1`,
  new value `[7, 8]`. The oracle process ended. Precondition: for a set, the range is inside
  `0...count` and is not `1..<1` on a two-node path (O7; [OSS] has no case for that range in its
  two-index storage). Bounding
  probes: `range_get_pair_middle` (the same receiver and range, read only),
  `range_set_around_pair` (the neighboring ranges and path lengths),
  `range_set_pair_replace_tail`, `range_set_short_paths`.
- E2. `encode(with:)`. Receiver: an `NSIndexPath`, observed for the empty path. Input: an `NSCoder`
  subclass whose `allowsKeyedCoding` is false. `NSInvalidArgumentException`: the path cannot be
  serialized with a coder without keyed archiving. Precondition: the coder allows keyed coding.
  Bounding probes: `ns_coder_unkeyed_before_encode` (the same coder property and receiver, without
  the call), `ns_coder_keyed_calls` (the same call with a coder that allows keyed coding).
  `init(coder:)` on such a coder is not probed: nothing can be written for it to read.

## Oracle answers

- U1–U2. The strings use array syntax, including for reflection and interpolation. The mirror is
  a collection with unlabeled integer children, and the dump of `[1, 2]` is headed by
  `2 elements`. Probes `description_array_form`, `debug_description_forms`,
  `string_reflecting_and_interpolation`, `mirror_display_and_children`, and `dump_two_indexes`.
- U3–U4. The tested comparisons order prefixes before longer paths and compare the first
  differing index as signed. The operators agree with that order. Equal paths built by the
  different constructors compare equal and have equal hashes. Probes
  `compare_pairs_ascending_same_descending`, `comparison_operators`,
  `comparison_operators_swapped`, `equality_of_paths_built_differently`, and
  `hash_equal_for_equal_paths`.
- U5–U6. Dropping the last node of the empty path or a singleton gives the empty path. On longer
  paths it preserves the preceding nodes. The tested append variants concatenate the operands
  in order. The nonmutating variants preserve the receiver. Probes `drop_last_empty`,
  `drop_last_single_index`, `drop_last_longer_paths`, `append_variants_to_empty`,
  `append_element_to_empty`, `append_variants_to_two_indexes`,
  `appending_to_empty_receiver`, `appending_leaves_receiver_unchanged`, `plus_operator`,
  and `plus_assign_operator`.
- U7–U9. A range read produces a zero-based path. The tested replacements can expand, empty,
  prepend to, and extend the path. Setting one node changes only that node. Probes
  `range_subscript_get`, `range_subscript_bounds_zero_based`, `range_subscript_set`,
  `subscript_set_first`, and `subscript_set_last_and_read`.
- U10–U12. The neighboring-index calls return 3 after the end of the two-node path, -1 before
  the start, and -4 after -5. Collection positions are zero-based. The empty path has nil
  first and last, and iteration and the sequence initializer preserve input order in the
  tested cases. Probes `index_after_end_before_start`, `collection_members_empty`,
  `collection_members_single`, `collection_members_three`, `make_iterator_order`, and
  `init_indexes_sequences`.
- U13–U16. JSON encodes the signed nodes as an array under `indexes`. Decoding ignores extra
  keys. A fractional node gives `dataCorrupted` at the root, a string in place of the array
  gives `typeMismatch` at `indexes`, a missing key gives `keyNotFound` at the root, and a
  top-level array gives `typeMismatch` at the root. The XML property list holds an integer
  array under `indexes`, and both property-list formats round-trip. A single dictionary entry
  encodes as an array containing the encoded path followed by its value. Probes
  `codable_json_encode_forms`, `codable_json_decode_valid`,
  `codable_json_decode_failures`, `codable_plist_xml_and_binary`, and
  `codable_dictionary_key_json`.
- U17. The pointer initializer uses only the requested prefix and accepts a nil pointer
  with zero length. Missing positions include -1, the end index, and `Int.max`, and return
  `NSNotFound`. Probes `ns_init_indexes_length_prefix_and_nil`,
  `ns_length_and_index_atposition_basic`, and `ns_index_atposition_out_of_range`.
- U18 and U34. For the empty path, `[0]`, `[1, 2]`, and `[1, 2, 3]`,
  `description` and `debugDescription` agree after address normalization. The text
  has the form `<NSIndexPath: <addr>> {length = 2, path = 1 - 2}` for `[1, 2]`.
  Nodes are separated by ` - `, and the empty path has no text after `path = `.
  Bridged and directly constructed paths give the same normalized text for all four
  inputs. Probes `ns_description_address_normalized` and
  `ns_description_bridged_vs_constructed`.
- U19–U20. Appending preserves the receiver and the supplied signed index. Removing the sole
  node or removing from an empty path gives an empty path. Reference comparison puts
  `[-1]` after `[0]` and `[Int.min]` after `[Int.max]`, opposite to value comparison.
  The other tested pairs agree with the value type. Probes `ns_adding`,
  `ns_removing_last_index`, and `ns_compare_pairs`.
- U20 override follow-up. Direct calls and calls through a base-typed reference each
  invoke the Swift subclass override once and return `.orderedSame` in the tested case.
  A plain base instance returns `.orderedAscending` for the same comparison. Probe
  `ns_subclass_compare_override`.
- U21–U22. Equal reference paths have equal hashes. Different paths, numbers, arrays,
  and nil compare unequal. The four recorded numeric hashes are 6, 14, 270, and 4194582
  for `[]`, `[0]`, `[1]`, and `[1, 2]`. Separate initializations of each tested equal
  pair share identity. Probes `ns_equality_same_indexes`, `ns_equality_different_and_foreign`,
  `ns_hash_values_fixed`, and `ns_identity_of_equal_paths`. The explicit pointer probe
  `ns_identity_of_equal_paths_buffer` also records shared identity for equal two-node paths
  constructed from the same buffer and from separate buffers, and for the two one-node
  paths constructed from the same buffer.
- U21 hash follow-up. For lengths zero through six, all-zero hashes are
  `[6, 14, 22, 30, 38, 5, 6]`. At length four, moving one 1 across an otherwise zero
  path adds a contribution of 1 shifted left by 8, 21, 34, or 47 bits, respectively.
  The signed-extremes probe records distinct contributions when a negative value occupies
  the first versus last position. Repeated reads agree within the same process. Probes
  `ns_hash_by_length`, `ns_hash_by_position`, `ns_hash_signed_extremes`, and
  `ns_hash_repeatable`.
- U21 hash follow-up. At the tested singleton, pair, and three-node positions, 8191
  retains the compact length tag and 8192 switches to the alternate form. On seven-node
  paths the tested interior changes leave the hash at 7. The tested endpoint changes
  contribute the first index shifted by 8 and the last shifted by 36.
  Probes `ns_hash_boundary_13_bit` and `ns_hash_interior_long_paths`.
- U23–U26. Immutable copies preserve identity. Initialized and bridged instances in
  the class-name probe are `NSIndexPath`. A range copy starts writing at the beginning of
  the destination and writes no elements for an empty range. The full copy writes exactly
  the nodes. Secure coding is supported. Probes `ns_copy`, `ns_class_names`,
  `ns_get_indexes_range`, `ns_get_indexes_all`, and `ns_supports_secure_coding`.
- U27. Keyed archives record `NSIndexPathLength` for all tested lengths. The empty path has
  no other path field. The singleton adds `NSIndexPathValue` with no data object. The tested
  longer paths add `NSIndexPathData`, with an `NSMutableData` entry carrying `NS.data`.
  The two-node payload is `01 02` for `[1, 2]`. For `[-1, Int.max]` it is nine `ff` bytes
  followed by `01`, then eight `ff` bytes followed by `7f`. Probes `ns_archive_structure`
  and `ns_archive_payload_bytes`.
- U28–U29. Secure coding round-trips the five plain paths as `NSIndexPath`. The tested
  top-level and function-local subclasses archive under their runtime class names. Their
  top-level reads throw `NSCocoaErrorDomain` code 4864 with either the base class alone or
  both classes allowed, even though those writes did not require secure coding. Probes
  `ns_unarchive_roundtrip`, `ns_subclass_archive`, and `ns_subclass_archive_decode_scope`.
- U29 secure-coding follow-up. The subclass probe overrides the designated pointer
  initializer and delegates to the superclass. Secure archive creation rejects both the
  plain subclass and the subclass with an overridden decoder with error code 4866.
  The overridden decoder is never called. Probe `ns_subclass_archive_secure_coding`.
  Direct reads of `supportsSecureCoding` return true on the base, both tested subclass
  metatypes, and the dynamic type of the plain subclass instance. Probe
  `ns_subclass_supports_secure_coding_direct`.
- U30–U33. The paths preserve their lengths and indexes in both directions, including casts
  through `Any`, `AnyObject`, and `NSArray`. The reference path supplies the value path as
  its `AnyHashable` base, and a set containing both equivalent forms has one element.
  Probes `bridge_to_ns_values`, `bridge_any_casts`, `bridge_any_hashable`, and
  `bridge_arrays`.

- U35. Separate initializers share the three- and four-node samples and the singleton
  `[8191]`. The ten- and hundred-node samples and all tested paths with negative
  indexes or indexes of at least 8192 produce distinct objects. Probes
  `ns_identity_long_paths`, `ns_identity_large_indexes`, and `ns_identity_signed_extremes`.
- U36. Decoding returns the live original for the tested empty, singleton, two-node,
  and three-node paths with small indexes. The large and negative samples decode to
  distinct equal objects. Probe `ns_identity_decoded_against_live`.
- U37. Equal base instances share identity. Instances of the tested subclass are
  distinct from each other and from the equal base instance, and retain their class.
  Probe `ns_identity_base_and_subclass`.
- U38. The subclass that overrides both `supportsSecureCoding` and `init(coder:)`
  archives securely. Both allowed-class lists recover the subclass with its two
  indexes. The decoder override runs twice across the two reads. Probe
  `ns_subclass_archive_secure_coding_declared`.
- U39. The negative length, missing fields, insufficient indexes, unfinished required
  index, and extra completed index samples fail with `NSCocoaErrorDomain` code 4864.
  The tested overflow encodings decode to `[-1, 2]`. The unfinished suffix after two
  complete indexes decodes to `[1, 2]`. Probes `ns_decode_negative_count`,
  `ns_decode_missing_value`, `ns_decode_truncated_varint`, `ns_decode_overflowing_varint`,
  and `ns_decode_trailing_bytes`.
- U40. The singleton archive uses signed XML integers for -1, `Int.min`, and
  `Int.max`, and decoding recovers all three. Probe `ns_archive_negative_singleton`.
- U41. Description and debug description render the indexes as unsigned decimals
  for `[-1]` and `[Int.min, Int.max]`. Probe `ns_description_signed_indexes`.

- U42. When the shifted endpoint contributions overlap, the tested alternate hashes add
  them with wrapping arithmetic. For example, the two-node path with endpoints
  `(1 << 28, 1)` hashes to 137438953474. Probe `ns_hash_endpoint_overlap`.
- U43. The base and subclass instances compare equal in both directions and through
  `==`, and their hashes match for both sampled paths. Probe
  `ns_subclass_equality_and_hash`.
- U44. A keyed coder receives the length as an integer, followed by a singleton index
  as an integer or the multiple-index payload as a data object. The empty path
  writes only the length. Probe `ns_coder_keyed_calls`. See E2 for unkeyed encoding.
- U45. Reading `1..<1` of a pair returns the empty path. Replacing the head or tail
  of a pair preserves the other node. The tested zero-width replacements at either
  end prepend or append, and the three-node interior insertion preserves both sides.
  Probes `range_get_pair_middle`, `range_set_pair_replace_tail`, `range_set_short_paths`,
  and `range_set_around_pair`. See E1 for setting the interior empty range on a pair.
- U46. Separate initializers produce distinct instances for the ascending and
  all-zero paths at each tested length from five through nine. Probe
  `ns_identity_middle_lengths`.
- U47. A leaf subclass inheriting an intermediate class's true `supportsSecureCoding`
  override fails secure archiving with code 4866. Nonsecure archiving records its full
  class chain. Secure reads of those bytes fail with code 4864 for both tested allowlists.
  Probe `ns_subclass_archive_inherited_secure`.
- U48. With `requiresSecureCoding` false, all four tested subclasses decode with their
  original classes and indexes and no reader error. The custom `init(coder:)` runs once.
  Probes `ns_subclass_archive_nonsecure_read` and `ns_subclass_archive_nonsecure_read_inherited`.

## Probes

Public behavior and compilation probes are in `conformance/probes/Foundation/IndexPath/`.

## Implementation notes

- `IndexPath` uses the vendored swift-foundation implementation. Range replacement preserves
  both sides of the selected range in the three-node oracle sample (U8). The setter
  retains the vendored behavior on two-node paths, including the trap of E1 (U45).
- `NSIndexPath` owns an immutable copy of its indexes. Its comparison uses the unsigned bit
  representation of each index to match U20. The open comparison method uses Objective-C
  dispatch with the vendored `ComparisonResult` enum so base-typed calls reach subclass
  overrides as recorded by `ns_subclass_compare_override`. The reference hash models the observed contributions
  with a compact form using 13-bit index fields and an alternate form combining the length
  and shifted endpoints with wrapping addition. Both forms agree with the public boundary
  and interior samples (U21).
- The pointer initializer and keyed decoder share a locked weak cache of base-class
  instances keyed by the compact hash, which encodes the full path (U22, U35–U37).
  The empty initializer, singleton initializer, and value bridge use the pointer
  initializer. Both initializers remain designated for subclass calls.
- `supportsSecureCoding` returns true for the base class and is inherited by subclasses.
  When secure coding is required, the inherited encoder and decoder require the concrete
  subclass to implement that class property and return true (U29, U38, U47). The decoder
  skips this subclass check when secure coding is disabled (U48).
- Keyed coding uses unsigned base-128 groups of the index bit patterns for the multi-index
  payload, as inferred from U27. Decoding requires `NSIndexPathLength`, bounds the count
  by the payload length for multi-index paths, and requires exactly that many
  terminated groups. Bits beyond the index width and an unterminated suffix after
  the required groups are discarded (U39). Subclass encoders use the runtime class name.
