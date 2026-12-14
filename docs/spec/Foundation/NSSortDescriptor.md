<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSSortDescriptor

Spec memo for the class `NSSortDescriptor` (the forms that take a string key, a selector, a
comparator block, a Swift key path or a `SortDescriptor`; its properties; `compare(_:to:)`,
`reversedSortDescriptor`, `allowEvaluation()`; copying, coding, equality and description) and for
the five members that sort a collection by an array of sort descriptors:
`NSArray.sortedArray(using:)`, `NSMutableArray.sort(using:)`, `NSSet.sortedArray(using:)`,
`NSOrderedSet.sortedArray(using:)` and `NSMutableOrderedSet.sort(using:)` (PROMPT.md §7.6 step 2).

Every statement under "Documented behavior" is an own-words summary of the cited source; nothing
is quoted. "Unspecified: confirm with a probe" marks what the sources do not say; each item names
the inputs that make the open answers differ and the value that tells them apart. The oracle
observations for calls that ended the process are recorded below.

In short, the sources say: a sort descriptor is immutable and describes an order by the value of
one property common to the objects (named by a key-value-coding key path), a direction, and the
way two such values are compared (a selector, `compare:` when none is given, or a comparator
block); it compares two objects with `compare(_:to:)` and does not itself sort; the collection
members sort with an array of descriptors, the first one deciding and each later one deciding only
among objects the earlier ones found equal; the objects must be key-value-coding compliant for the
key and their values must answer the selector, else sorting raises; a descriptor that comes out of
a secure archive does not evaluate until `allowEvaluation()` is called. They do not say what a
`nil` key means, whether a sort keeps the order of equal objects, how `nil` values order, what
`selector` and `comparator` answer for the forms that did not set them, what `reversedSortDescriptor`
carries over, how descriptors compare for equality, the text of `description`, or what a
descriptor that may not evaluate does when asked to compare.

## Sources

Fetched 2026-12-13, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guide as its HTML page; the two
open-source files from their repositories at the tags named. The exact URL of each symbol is in
`api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [SD] | https://developer.apple.com/documentation/foundation/nssortdescriptor (abstract, overview, lists of members and conformances) |
| [SDm] | the member pages under [SD]: `init(key:ascending:)`, `init(key:ascending:selector:)`, `init(keypath:ascending:)`, `init(key:ascending:comparator:)`, `init(keypath:ascending:comparator:)`, `init(coder:)`, `init(_:)-7qf91`, `init(_:)-527yl`, `ascending`, `key`, `keypath`, `selector`, `comparator`, `compare(_:to:)`, `reversedsortdescriptor`, `allowevaluation()` |
| [AS] | https://developer.apple.com/documentation/foundation/nsarray/sortedarray(using:)-82wi1 |
| [MAS] | https://developer.apple.com/documentation/foundation/nsmutablearray/sort(using:)-4eh07 |
| [SS] | https://developer.apple.com/documentation/foundation/nsset/sortedarray(using:) |
| [OS] | https://developer.apple.com/documentation/foundation/nsorderedset/sortedarray(using:) |
| [MOS] | https://developer.apple.com/documentation/foundation/nsmutableorderedset/sort(using:) |
| [G] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/SortDescriptors/Articles/Creating.html (archived "Sort Descriptor Programming Topics", chapter "Creating and Using Sort Descriptors", updated 2012) |
| [Ov] | https://github.com/apple/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/NSSortDescriptor.swift (Apple's official open source, Apache-2.0 with the runtime library exception: the Swift overlay's additions to the class, as last published in source form) |
| [CL] | https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.0.3-RELEASE/Sources/Foundation/NSSortDescriptor.swift (Apple's official open source: the class as swift-corelibs-foundation, the Foundation of non-Apple platforms, writes it) |

The class pages of `NSArray`, `NSMutableArray`, `NSSet`, `NSOrderedSet` and
`NSMutableOrderedSet` were read only to find the URLs of [AS], [MAS], [SS], [OS] and [MOS]. The
guide's introduction page answered 404.

[G] is written for Objective-C and names methods by selector (`sortedArrayUsingDescriptors:` is
`sortedArray(using:)`, `initWithKey:ascending:selector:` is `init(key:ascending:selector:)`).
[Ov] is the overlay of Swift 5.4; the oracle's runtime may differ, so each fact taken from it is
marked [Ov] and has an item under "Unspecified". [CL] is a different platform's Foundation, which
states that it leaves out key-value coding and coding; its facts are marked [CL], are a hint for
Nashi's shape only, and never decide behavior against the documentation or the oracle.

## Scope

### The declarations

34 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSSortDescriptor"`:

- `NSSortDescriptor`, kind `class` [SD] (moved from `Foundation/TypeIndex`), and its 9
  conformances as [SD] lists them: `CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSCoding`, `NSCopying`,
  `NSObjectProtocol`, `NSSecureCoding`.
- 16 members with pages [SDm]: `init(key:ascending:)`, `init(key:ascending:selector:)`,
  `init(key:ascending:comparator:)`, `init(keyPath:ascending:)`,
  `init(keyPath:ascending:comparator:)`, `init(coder:)`, two `init(_:)` taking a
  `SortDescriptor<Compared>` (one without a constraint, deprecated since iOS 17; one constrained to
  `Compared: NSObject`, available since iOS 15 and back-deployed), `ascending`, `key`, `keyPath`,
  `selector`, `comparator`, `compare(_:to:)`, `reversedSortDescriptor`, `allowEvaluation()`.
- 3 protocol requirements without a page of the class: `copy(with:)` (`NSCopying`),
  `encode(with:)` (`NSCoding`), `supportsSecureCoding` (`NSSecureCoding`); their URLs are the
  protocols' requirement pages.
- The five sorting members [AS], [MAS], [SS], [OS], [MOS], each taking `[NSSortDescriptor]`. The
  first two share their names with the forms taking a `Selector` (area `Foundation/NSArray`).

Nashi declares all of them in `Sources/Foundation/SortDescriptor/NSSortDescriptor.swift`, every body
`nashiUnimplemented("<Type.member>")`.

### Outside the area

- The struct `SortDescriptor`, `KeyPathComparator`, `SortComparator` and `SortOrder`: area
  `Foundation/TypeIndex` (they come from swift-foundation); only the two `init(_:)` that convert a
  `SortDescriptor` belong here.
- The type alias `Comparator` and the sorting members taking a selector, a function or a block:
  areas `Foundation/NSArray` and `Foundation/NSOrderedSet`.
- Key-value coding itself (`value(forKey:)`, `value(forKeyPath:)`): area `Foundation/KVC`; this
  area relies on it to read the value of each object.
- Core Data's fetch requests, which [SD] names as a use: not in Foundation.

## Documented behavior

- D1. A sort descriptor holds a key path naming a property common to the objects being ordered,
  a direction (ascending or not), and the means of comparing two values of that property. It is
  immutable. [SD]
- D2. `init(key:ascending:)` makes a descriptor whose comparison selector is the default one,
  `compare:`. [SDm init(key:ascending:)], [G]
- D3. `init(key:ascending:selector:)` uses the given selector, which names a method of the
  property's values taking one argument (the other value) and answering a `ComparisonResult`;
  [SD] and [G] name `localizedStandardCompare(_:)` and `localizedCaseInsensitiveCompare(_:)` as
  examples. [SDm init(key:ascending:selector:)]
- D4. [G] lists the comparison methods Foundation's classes offer for this: `compare:` (strings,
  dates, numbers, and values of scalar type), and for strings `caseInsensitiveCompare:`,
  `localizedCompare:`, `localizedCaseInsensitiveCompare:` and `localizedStandardCompare:`.
- D5. `init(key:ascending:comparator:)` makes a descriptor that compares the two values with the
  given block. `comparator` is to be read only from descriptors made by that initializer.
  [SDm init(key:ascending:comparator:)], [SDm comparator]
- D6. `init(keyPath:ascending:)` and `init(keyPath:ascending:comparator:)` take a Swift
  `KeyPath<Root, Value>` in place of the string key; a true `ascending` means the forward order
  and false the reverse. `keyPath` answers the key path that names the property, and is
  `AnyKeyPath?`. [SDm init(keypath:...), keypath]
- D7. `key` answers the key naming the compared property, `ascending` whether the order is
  ascending, `selector` the comparison selector; `key` and `selector` are optional. [SDm]
- D8. `compare(_:to:)` reads the value at `key` of each object and compares them with `selector`;
  it answers `.orderedAscending` when the first object is less, `.orderedDescending` when it is
  greater and `.orderedSame` when they are equal. Both objects must have a property reachable by
  the key path. [SDm compare(_:to:)]
- D9. `reversedSortDescriptor` answers a descriptor whose order is the reverse of the receiver's;
  its static type is `Any`. [SDm reversedsortdescriptor]
- D10. A descriptor decoded through secure coding does not evaluate; `allowEvaluation()` turns
  evaluation on, and the documentation asks the caller first to check the key path and selector.
  [SDm allowevaluation()]
- D11. `init(_:)` taking a `SortDescriptor<Compared>` with `Compared: NSObject` makes a
  descriptor for the same order; the form without the constraint is deprecated since iOS 17.
  [SDm init(_:)-527yl, init(_:)-7qf91]
- D12. `NSArray.sortedArray(using:)` answers a new array of the receiver's objects ordered by the
  descriptors; the first decides, and each later one orders only the objects that all earlier
  ones found equal. `NSSet.sortedArray(using:)` and `NSOrderedSet.sortedArray(using:)` do the
  same with the set's members and answer an array. `NSMutableArray.sort(using:)` and
  `NSMutableOrderedSet.sort(using:)` reorder the receiver in place by the descriptors. [AS], [SS],
  [OS], [MAS], [MOS], [G]
- D13. Requirements on the objects being sorted: each must be key-value-coding compliant for the
  descriptor's key, and the value at the key must implement the descriptor's selector (`compare:`
  if none was given). Sorting objects that miss either raises an Objective-C exception. [SD], [G]
- D14. A sort descriptor does not sort; the collections do the sorting. [G]

### From Apple's official OSS

- O1. [Ov] The two key-path initializers turn the key path into its key-value-coding string and
  call the string-key initializers with it, then keep the key path attached to the object;
  `keyPath` answers that attached key path, so it is `nil` for a descriptor made with a string
  key.
- O2. [CL] `copy(with:)` answers the receiver itself, and `compare(_:to:)` reads both values,
  applies the comparator and swaps `.orderedAscending` and `.orderedDescending` when `ascending`
  is false. `reversedSortDescriptor` makes a new descriptor with the same key path (and comparator,
  if any) and the opposite direction. (Different platform; see Sources.)

## Unspecified: confirm with a probe

Each item names the inputs and the answers that tell the possible behaviors apart. The fixtures
are an `NSObject` subclass `P` with `@objc` properties `name: String`, `age: NSNumber` (or `Int`)
and `nick: String?`, and arrays of `NSNumber`, `NSString` and `NSDictionary`.

- U1. The default selector. For `NSSortDescriptor(key: "age", ascending: true)`, is
  `NSStringFromSelector(selector!)` `"compare:"` (D2) or is `selector` nil? For
  `init(key:ascending:selector: nil)`, is `selector` nil or `"compare:"`? For the comparator
  form, is `selector` nil, `"compare:"` or another name?
- U2. `comparator` of the forms D5 does not cover. Reading `comparator` of
  `NSSortDescriptor(key: "age", ascending: true)` and calling it with `NSNumber(1)`,
  `NSNumber(2)`: does it answer `.orderedAscending` (a block comparing by the selector), another
  value, or does the process end? Same for the selector form with `caseInsensitiveCompare:` and
  `"a"`, `"B"`.
- U3. Direction with a comparator. For `init(key: "self", ascending: false, comparator:)` with a
  block answering `$0 < $1` as numbers, does `compare(NSNumber(1), to: NSNumber(2))` answer
  `.orderedDescending` (the direction inverts the block, as [CL] does) or `.orderedAscending`?
  Same question for the selector form: `compare` of 1 and 2 with `ascending: false`.
- U4. The key `"self"` and a `nil` key. Does `NSSortDescriptor(key: "self", ascending: true)`
  sort `[3, 1, 2]` (as `NSArray` of `NSNumber`) to `[1, 2, 3]`? For `key: nil`: does it compare
  the objects themselves (`[1, 2, 3]`), leave the order `[3, 1, 2]`, or end the process? What do
  `key` and `description` answer for it?
- U5. Stability. `sortedArray(using:)` with `[key "age" ascending]` of `P` objects in the input
  order `(b, 1), (a, 1), (c, 0)` (name, age): `[c, b, a]` (stable) or `[c, a, b]`? Check the same
  with 50 objects of 3 distinct ages, so that a non-stable algorithm shows. Repeat for
  `NSMutableArray.sort(using:)`, `NSOrderedSet.sortedArray(using:)` and
  `NSMutableOrderedSet.sort(using:)`.
- U6. Several descriptors and the tie-breaking (D12): `[age ascending, name descending]` on
  `(a,1), (b,1), (c,0)` must answer `[c, b, a]`; confirm. And an empty descriptor array on
  `[3, 1, 2]`: the receiver's order `[3, 1, 2]`, or some other order? For an `NSSet` with an empty
  array: the order of `allObjects`, or another?
- U7. `nil` values. Arrays of `NSDictionary` where one dictionary lacks the key, or `P` objects
  whose `nick` is nil, sorted by that key ascending and descending: does the missing value come
  first, last, or end the process? Does `NSNull` as a value behave the same?
- U8. Key paths with dots. `key: "inner.age"` on objects whose `inner` is a `P`: sorted by the
  nested value; confirm. On `NSDictionary` elements, `key: "a.b"` through nested dictionaries.
- U9. Mixed value classes. Sorting `NSNumber` and `NSString` values together with `compare:`:
  an order (which), or the process ends?
- U10. `reversedSortDescriptor`. For each of the string, selector (`caseInsensitiveCompare:`),
  comparator and key-path forms: is the answer an `NSSortDescriptor`, is it a new object
  (`!==`), are `key`, `selector` and `keyPath` the receiver's, is `ascending` flipped, does it
  keep the comparator (compare 1 and 2 through it), and is the reverse of the reverse `isEqual` to
  the original?
- U11. Equality and hashing. Is `NSSortDescriptor(key: "a", ascending: true)` `isEqual` to a second
  one made the same way (and are their `hash` values equal)? Not equal when the key, direction or
  selector differ? For two comparator descriptors with the same key and the same block, and with
  different blocks: equal or not? A key-path descriptor and a string descriptor with the same
  key: equal or not?
- U12. Copying. Does `copy()` answer the receiver itself (`===`, as [CL]) or a new object, and is
  it `isEqual` to the receiver?
- U13. Description. The exact text of `description` (and `debugDescription`, `String(describing:)`)
  for: `key "age"` ascending; descending; with selector `localizedStandardCompare:`; the comparator
  form; the key-path form; a `nil` key. Is the class name or an address part of it? The text
  must be recorded for each of these inputs, since no source gives its format.
- U14. Key-path forms (D6, O1). For `init(keyPath: \P.name, ascending: true)`: is `key`
  `"name"`, is `keyPath == \P.name`, is `selector` `"compare:"`? For a key path to a property not
  exposed to Objective-C (a plain Swift class or struct, `\S.x`): what is `key` (nil?), and does
  sorting an array of such values work, answer the input order, or end the process? Does a copy,
  a reversed descriptor and a decoded descriptor keep `keyPath` or answer nil?
- U15. `init(_:)` from a `SortDescriptor<P>` with `P: NSObject`: for
  `SortDescriptor(\P.name)`, `SortDescriptor(\P.name, order: .reverse)` and
  `SortDescriptor(\P.age)`: what are `key`, `ascending` and the selector name (`compare:`,
  `localizedStandardCompare:`, or other), and does sorting with it agree with
  `[P].sorted(using: the SortDescriptor)`?
- U16. Coding. Is `NSSortDescriptor.supportsSecureCoding` true? Does
  `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding: true)` succeed for the
  string and selector forms and for the comparator form (or fail with an error, which code)? Does
  the decoded descriptor (`unarchivedObject(ofClass:from:)`) have the same `key`, `ascending`,
  `selector`, and is it `isEqual` to the original?
- U17. Evaluation after secure decoding (D10). For a descriptor decoded by secure coding: does
  `compare(_:to:)` or `sortedArray(using: [it])` end the process, answer `.orderedSame` / the input
  order, or work as if allowed? After `allowEvaluation()`, does it sort `[3,1,2]` by `"self"` to
  `[1,2,3]`? Does a descriptor decoded without secure coding (`NSKeyedUnarchiver` with
  `requiresSecureCoding = false`) evaluate without the call? Does `allowEvaluation()` on a
  descriptor never archived do anything visible?
- U18. Result classes and receivers. Is the answer of `NSArray.sortedArray(using:)` a new array
  even when already in order (`[Any]` bridged, so compare contents only), and does
  `NSSet.sortedArray(using:)` of `{3, 1, 2}` with `"self"` answer `[1, 2, 3]`? Does
  `NSMutableOrderedSet.sort(using:)` keep membership (`count`, `contains`) and only reorder?
- U19. Strings with the selectors of D4 on the inputs `["b", "a", "B", "A", "file10", "file2",
  "é", "e"]`: the full order for each of `compare:`, `caseInsensitiveCompare:`, `localizedCompare:`,
  `localizedCaseInsensitiveCompare:`, `localizedStandardCompare:`, ascending and descending. The
  five selectors of D4 are the whole set the documentation names; each must be recorded.

## Ended the process

Public observations from oracle run `001797231028474-05547ed0`:

- P1 and P3. An `NSArray` containing two `Person` instances aged 2 and 1 ended the process
  in `sortedArray(using:)` with an ascending descriptor for `"missing"`. An ascending descriptor
  for `"age"` also ended the process in `compare(_:to:)` when invoked with a compliant person
  and a plain `NSObject`. Both reported `NSUnknownKeyException`. Objects whose keys are
  evaluated must support key-value coding for the descriptor's key. The public probes check
  the getter before comparison, sort a singleton with an unavailable key, and exercise the
  comparison and two-element sort with the available key.
- P2. An `NSArray` of `"b"` and `"a"` ended the process in `sortedArray(using:)` with an
  ascending `"self"` descriptor configured with `noSuchCompare:`. The exception was
  `NSInvalidArgumentException`. Values sent the selector must implement it. The public probes
  check the singleton boundary and sort two strings with the supported `compare:` selector.
- U2. The process ended while evaluating `descriptor.comparator(lhs, rhs)` in each of two
  cases. The receivers were an ascending default descriptor for `"age"` with numbers 1 and 2,
  and an ascending descriptor for `"name"` with `caseInsensitiveCompare:` and strings
  `"a"` and `"B"`. The oracle output did not locate the failure within the expression.
  No general precondition can be inferred. The public probes record descriptor properties
  before accessing the block and access and invoke a block on a descriptor supplied with one.
- U9. Sorting an `NSArray` containing `NSNumber(2)` and `NSString("1")` with an ascending
  default `"self"` descriptor ended the process with `NSInvalidArgumentException` involving
  `objCType`. The compared values must support the selected comparison with one another.
  The public probes sort homogeneous numbers with the default comparison and the mixed
  pair with an explicit comparator that defines an order for both types.
- U14. Constructing an ascending descriptor with `NSSortDescriptor(keyPath:ascending:)`
  and the plain Swift struct key path `\Row.score` ended the process before either inspecting
  the descriptor or sorting the rows. The diagnostic reported that the initializer could
  not extract a string from the key path. This initializer requires a key path that can be
  represented as an Objective-C key. The public probes read the plain Swift property through
  its key path and use an Objective-C-exposed key path to construct a descriptor and sort rows.
- U17. Securely decoding an ascending descriptor for `"self"` succeeded, then calling
  `compare(_:to:)` with numbers 1 and 2 or sorting an `NSArray` of `[3, 1, 2]` with that
  descriptor ended the process. Both reported `NSInternalInconsistencyException`. A descriptor
  decoded securely must have evaluation enabled with `allowEvaluation()` before it evaluates
  values. The public probes read the decoded properties before enabling evaluation, then
  exercise comparison and sorting in separate probes with evaluation enabled.

## Not probed

The deprecated `init(_:)` without the `NSObject` constraint has compile-only coverage.
