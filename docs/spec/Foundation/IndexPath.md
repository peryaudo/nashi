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
| [OSS] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/IndexPath.swift, Apple's official open source (Apache-2.0 with the runtime library exception), the release `ThirdParty/swift-foundation/VERSION` pins; the same file is vendored unchanged at `ThirdParty/swift-foundation/Sources/FoundationEssentials/IndexPath.swift` and was read there |

No golden exists for the area yet; "Oracle answers" below is empty until the probes have run.

## Scope

- In: the struct `IndexPath` with the 25 members [IP] lists under its Foundation topics, its
  conformances, and the members those conformances require; the class `NSIndexPath` with its ten
  members of Foundation, `init()` inherited from `NSObject`, its conformances and the members
  `NSCopying`, `NSCoding` and `NSSecureCoding` require; the bridge between the two (the
  conformance of `IndexPath` to `ReferenceConvertible` and `_ObjectiveCBridgeable`, and the
  custom `AnyHashable` form of `NSIndexPath`), which only [OSS] describes. `api-docs` lists them
  under the area `Foundation/IndexPath`: 88 entries.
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

## Unspecified: confirm with a probe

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

## Not probed

Each of these ends the process on the oracle, or may; a probe would only crash, so none is run.
The behavior is recorded as: the process ends; the precondition; the bounding probes that stay on
the valid side.

- C1. One-node subscript get or set at a position outside `0..<count` (for example `[1, 2][2]`,
  `[][0]`, `[1][-1]`): the process ends per O7. Precondition: `0 <= position < count`. Bounding
  probes: U9 and U11 read and write the last valid position.
- C2. Range subscript get or set with a range outside `0...count` (for example `[1, 2][1..<3]`):
  the process ends per O7. Precondition: `0 <= lower <= upper <= count`. Bounding probes: U7 and
  U8 use `count..<count` and `0..<count`.
- C3. `getIndexes(_:range:)` with `location + length > self.length`: [NIP.*] says it raises a range
  exception, which ends a Swift process. Precondition: the range lies inside the path. Bounding
  probe: U25 with `(length, 0)` and `(0, length)`.
- C4. `NSIndexPath(indexes: nil, length: n)` with `n > 0`, and a negative `length`: not settled by
  any page; whether the process ends is open. Inputs that would settle it: `(nil, 1)`, `(p, -1)`.
  Not probed, because a probe that may crash would be discarded and gives no golden.
- C5. Decoding an `IndexPath` from JSON whose indexes overflow `Int` (`{"indexes":[1e30]}`): the
  decoder's own error, belonging to `Foundation/JSONDecoder`; not probed here.
- C6. Hash values (U4) and `NSIndexPath.hash` across inputs no probe lists: no rule is known; if
  U21 shows the values depend only on the indexes, an implementation still has only the recorded
  points, and the domain cannot be recorded whole. The implementation then needs only equal
  hashes for equal paths.

## Oracle answers

None yet: no golden exists under `conformance/goldens/Foundation/IndexPath/`. Each answer will be
stated here with the golden that records it, after the area's probes have run on the oracle.

## Probes

The probe author writes, per item above, a behavior probe for U1 to U34 (several items may share a
probe where the inputs do), a compile probe per `api-docs` entry with no `compileProbe`, and holdout
probes for the comparison (U3, U20), coding (U13 to U15, U27, U28) and bridge (U30 to U33) groups.
No probe names a member listed as out of scope.

## Implementation notes

- `IndexPath` is swift-foundation's, vendored unchanged; where a golden differs from O1 to O9 the
  vendored file is changed under `ThirdParty/swift-foundation/` with a named change in its README
  (ADR-0099).
- `NSIndexPath`, the conformance of `IndexPath` to `ReferenceConvertible` and its bridge are
  declared in `Sources/Foundation/IndexPaths/NSIndexPath.swift`, every body
  `nashiUnimplemented`, until the implementation item.
