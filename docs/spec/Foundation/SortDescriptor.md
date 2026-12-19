<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/SortDescriptor

Spec memo for Swift's value-type sorting vocabulary in Foundation: the struct `SortDescriptor`,
the protocol `SortComparator`, the comparators `KeyPathComparator`, `ComparableComparator`,
`String.StandardComparator` and `String.Comparator`, the enums `SortOrder` and
`ComparisonResult`, and the sequence members `sorted(using:)`, `sort(using:)` and
`compare(_:_:)` that take one comparator or a sequence of them; with the conversion of a
`SortDescriptor` from an `NSSortDescriptor` and `Codable` (PROMPT.md §7.6 step 2).

Every statement under "Documented behavior" is an own-words summary of the cited page; nothing is
quoted. "From Apple's official OSS" records what swift-foundation's source says, which is a hint
for the shape and the likely behavior and never decides against the oracle. Each "Unspecified:
confirm with a probe" item names inputs whose answers tell the open readings apart.

In short: a sort comparator compares two values of one type and carries a `SortOrder` (forward or
reverse) that flips its answer. `ComparableComparator` uses `<`; `KeyPathComparator` reads a
property through a key path and compares it with a nested comparator (or the property's
`Comparable` order, with strings compared the way Finder does); `SortDescriptor` is the
serializable variant, restricted to a fixed set of property types, and can be turned into or made
from an `NSSortDescriptor` when the compared type is an `NSObject`. A sequence sorts with one
comparator or with a list in which each later comparator only decides between elements the
earlier ones found equal. The pages do not say whether these sorts are stable, how `nil` orders
under each initializer, what changing `order` after creation does, or what the encoded forms
look like.

## Sources

Fetched 2026-12-14, one page at a time, more than one second apart, as the page data the
documentation site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json`
for `https://developer.apple.com/documentation/<path>`). The exact URL of every member is in
`api-docs/Foundation.json` under `url` (entries with `"area": "Foundation/SortDescriptor"`).

| Tag | Source |
|---|---|
| [SD] | https://developer.apple.com/documentation/foundation/sortdescriptor and its 45 member pages (`init(_:comparing:)`, `compare(_:_:)`, `order`, `keyPath`, `stringComparator`, 32 `init(_:order:)`, 4 `init(_:comparator:)`, 4 `init(_:comparator:order:)`) |
| [KPC] | https://developer.apple.com/documentation/foundation/keypathcomparator and its 9 member pages |
| [SC] | https://developer.apple.com/documentation/foundation/sortcomparator and its member pages (`order`, `compare(_:_:)`, `Compared`, `localized`, `localizedStandard`) |
| [SO] | https://developer.apple.com/documentation/foundation/sortorder, `forward`, `reverse` |
| [CR] | https://developer.apple.com/documentation/foundation/comparisonresult, `init(rawValue:)`, `orderedAscending`, `orderedSame`, `orderedDescending` |
| [CC] | https://developer.apple.com/documentation/foundation/comparablecomparator, `init(order:)`, `order`, `compare(_:_:)` |
| [STD] | https://developer.apple.com/documentation/swift/string/standardcomparator, `init(_:order:)`, `lexical`, `localized`, `localizedStandard` |
| [STC] | https://developer.apple.com/documentation/swift/string/comparator, `init(_:)`, `init(options:locale:order:)`, `locale`, `options` |
| [SEQ] | https://developer.apple.com/documentation/swift/sequence/sorted(using:)-95lls, https://developer.apple.com/documentation/swift/sequence/sorted(using:)-69w5u, https://developer.apple.com/documentation/swift/sequence/compare(_:_:) |
| [MC] | https://developer.apple.com/documentation/swift/mutablecollection/sort(using:)-694fo, https://developer.apple.com/documentation/swift/mutablecollection/sort(using:)-9a05g |
| [OSS-SC] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/SortComparator.swift |
| [OSS-CR] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/ComparisonResult.swift |
| [OSS-SD] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationInternationalization/String/SortDescriptor.swift |
| [OSS-KPC] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationInternationalization/String/KeyPathComparator.swift |
| [OSS-STR] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationInternationalization/String/String%2BSortComparator.swift |

The OSS files are the release `ThirdParty/swift-foundation/VERSION` pins (the vendored copy).
Much of what Apple ships sits there under `#if FOUNDATION_FRAMEWORK`, a branch Nashi's build
does not compile; those parts are marked "(framework branch)" below.

## Scope

### The declarations

Entries of `api-docs/Foundation.json` with `"area": "Foundation/SortDescriptor"`:

- Types: `SortDescriptor` (struct, iOS 15), `SortComparator` (protocol, iOS 15),
  `ComparableComparator` (struct, iOS 15), `KeyPathComparator` (struct, iOS 15), `SortOrder`
  (frozen enum, iOS 15), `ComparisonResult` (frozen enum, iOS 2), moved here from
  `Foundation/TypeIndex`; `String.StandardComparator` and `String.Comparator` (structs, iOS 15).
- Conformances from each type page's "Conforms To" list (less `Copyable`, `Escapable`,
  `BitwiseCopyable`, `SendableMetatype`): `SortDescriptor` is `Codable`, `Hashable`, `Sendable`
  and a `SortComparator`; `KeyPathComparator` and `ComparableComparator` are `Hashable`,
  `Sendable` and `SortComparator` (not `Codable`); `SortOrder` is `Codable`, `Hashable`,
  `Sendable`; `ComparisonResult` is `RawRepresentable` (`Int`), `Hashable`, `Sendable` and
  `Codable` (the last from iOS 17 per [OSS-CR]; the page gives no version for the conformance);
  both string comparators are `Codable`, `Hashable`, `Sendable` and `SortComparator`.
- Members, as the pages list them:
  - `SortDescriptor`: `init?(_:comparing:)` (`Compared: NSObject`); `compare(_:_:)`; `order`;
    `keyPath` and `stringComparator` (iOS 17, get-only); `init(_:order:)` in 32 forms — the
    generic `Comparable` value and optional value forms (iOS 17) and, for `Compared: NSObject`
    (iOS 15), one form for each of `Bool`, `Double`, `Float`, `Int8`, `Int16`, `Int32`, `Int64`,
    `Int`, `UInt8`, `UInt16`, `UInt32`, `UInt64`, `UInt`, `Date`, `UUID` and the optional of each;
    `init(_:comparator:)` and `init(_:comparator:order:)` for `String` and `String?` key paths,
    each once unconstrained (iOS 17) and once for `Compared: NSObject` (iOS 15), every one with
    the comparator defaulting to `.localizedStandard`; the `Codable` requirements.
  - `KeyPathComparator`: `init(_:order:)`, `init(_:comparator:)`, `init(_:comparator:order:)`,
    each for a value and an optional value key path; `keyPath` (a `let`); `order`;
    `compare(_:_:)`.
  - `SortComparator`: associated type `Compared`, `compare(_:_:)`, `order` (get and set), and the
    static `localized` and `localizedStandard` (where `Self == String.Comparator`).
  - `SortOrder`: `forward`, `reverse`. `ComparisonResult`: `init(rawValue:)`,
    `orderedAscending`, `orderedSame`, `orderedDescending`.
  - `ComparableComparator`: `init(order:)` (iOS 17), `order`, `compare(_:_:)`.
  - `String.StandardComparator`: `init(_:order:)`, static `lexical`, `localized`,
    `localizedStandard`. `String.Comparator`: `init(_:)`, `init(options:locale:order:)`
    (locale defaults to the current one, order to forward), `options`, `locale`.
  - `Sequence.sorted(using:)` (one comparator; a sequence of comparators),
    `Sequence.compare(_:_:)` (on a sequence whose elements are comparators),
    `MutableCollection.sort(using:)` (one comparator; a sequence of comparators). The last is
    constrained to `RandomAccessCollection` in [OSS-SC]; the page shows no constraint.

### Outside the area

- `NSSortDescriptor` and its two `init(_:)` that take a `SortDescriptor`: area
  `Foundation/NSSortDescriptor` (its memo, D11, O3, U15). This area covers only the opposite
  direction, `SortDescriptor.init?(_:comparing:)`, and what a `SortDescriptor` is before the
  conversion.
- `String.compare(_:options:range:locale:)` and `String.CompareOptions`, which the string
  comparators apply: area `Foundation/String`.
- The type names printed by `String(describing:)`: area `Foundation/TypeIndex` (its goldens).

## Documented behavior

- D1. A `SortComparator` gives the relative order of two values of its `Compared` type and holds
  a `SortOrder`; a conforming type answers the opposite of its forward result when `order` is
  `reverse`. Conformers are `Hashable` and `Sendable`. [SC]
- D2. `SortOrder.forward` puts the first of two items first when their comparison is
  `orderedAscending`; `reverse` puts it after. [SO]
- D3. `ComparisonResult` reports how the left operand relates to the right one:
  `orderedAscending` when it is smaller, `orderedSame` when equal, `orderedDescending` when
  larger; it is made from its raw `Int` by `init?(rawValue:)`. [CR]
- D4. `ComparableComparator` orders values by their `Comparable` conformance and answers flipped
  results in reverse order; `init(order:)` defaults to forward. [CC]
- D5. `KeyPathComparator` compares two values by the properties a key path reaches, using another
  comparator for those properties; reverse order flips its results. `keyPath` answers the key
  path it was made with. [KPC]
- D6. `SortDescriptor` is a serializable description of a sort of numbers and strings; it compares
  two values (`compare(_:_:)`) and holds an `order`. [SD]
- D7. `SortDescriptor.keyPath` is `nil` when `Compared` is not an `NSObject`; that is all the page
  says of it. `stringComparator` is non-`nil` when the descriptor was made with a string
  comparator. [SD keypath, stringcomparator]
- D8. `SortDescriptor.init?(_:comparing:)` answers `nil` when no `SortDescriptor` matches the given
  `NSSortDescriptor`, or when its selector is neither `compare(_:)` nor one of the standard
  string comparisons; a descriptor it makes compares by calling that selector, so it fails where
  the `NSSortDescriptor` would. [SD init(_:comparing:)]
- D9. `String.StandardComparator` compares strings with one of a fixed set of algorithms:
  `lexical`; `localized`, a localized comparison in the current locale; `localizedStandard`, a
  Finder-like localized numeric comparison in the current locale, which is the default string
  comparator. `init(_:order:)` copies a standard comparator with a new order. [STD]
- D10. `String.Comparator` compares strings with given `options` and an optional `locale`
  (`nil` when the comparison is not localized); `init(_:)` makes one that performs the same
  comparison as a standard comparator. `SortComparator.localized` and `.localizedStandard`
  (for `String.Comparator`) are the localized and the localized-numeric comparisons in the
  current locale. [STC], [SC localized, localizedstandard]
- D11. `sorted(using:)` with one comparator answers an array of the sequence's elements ordered by
  it. With a sequence of comparators, the first decides and each later one only refines the
  order of elements the earlier ones found equal. `sort(using:)` reorders the collection in place
  the same way. `Sequence.compare(_:_:)` on a sequence of comparators answers the ordering of two
  values under that same rule. [SEQ], [MC]

## From Apple's official OSS

- O1. [OSS-SC] `ComparableComparator.compare` answers ascending for `lhs < rhs`, descending for
  `lhs > rhs`, else same, then flips ascending and descending (never same) when the order is
  reverse. So for a type whose `<` and `>` are both false on two values (a `Double.nan` against a
  number) it answers `orderedSame`.
- O2. [OSS-SC] `sorted(using:)` and `sort(using:)` call the standard library's
  `sorted(by:)`/`sort(by:)` with "compares `orderedAscending`" as the predicate; the sequence
  `compare(_:_:)` walks the comparators in order and answers the first result that is not
  `orderedSame`, and `orderedSame` when all agree or the list is empty.
- O3. [OSS-SC] `SortOrder` encodes as a single Boolean: `true` for forward, `false` for reverse,
  and decodes the same way. [OSS-CR] `ComparisonResult` encodes as its raw `Int` (-1, 0, 1) in a
  single value, and decoding any other integer throws a data-corrupted error.
- O4. [OSS-SC] An optional key path compares `nil` with `nil` as same and orders `nil` before a
  value in forward order (after it in reverse); two values go to the wrapped comparator.
- O5. [OSS-KPC] `KeyPathComparator.init(_:order:)` uses the `localizedStandard` string comparator
  when the property's type is `String` (framework branch; the package uses `lexical`) and
  `ComparableComparator` otherwise; `init(_:comparator:)` keeps the given comparator's own order
  as its `order`; `init(_:comparator:order:)` sets the given order. Its `order` reads and writes
  the nested comparator's order. Two key path comparators are equal when their key paths and
  nested comparators are equal.
- O6. [OSS-SD] A `SortDescriptor` holds an order, an optional key-value-coding key string, and
  one of a few comparison kinds: (a) a `Comparable` comparison or a string comparison through a
  Swift key path (the iOS 17 unconstrained forms; no key string); (b) the selector `compare:`
  (the `NSObject` numeric, `Bool`, `Date` and `UUID` forms, and the `NSObject` string forms
  given `lexical`); (c) a standard string comparator turned into its selector (the `NSObject`
  string forms with `localized` or `localizedStandard`). The `NSObject` forms take the key
  string from the key path's key-value-coding string and end the process when it has none
  (framework branch).
- O7. [OSS-SD] For kinds (b) and (c), `compare(_:_:)` builds the matching `NSSortDescriptor`
  (key, `ascending` from `order`, selector) and answers its `compare(_:to:)`. For kind (a), the
  forms with a `Comparable` value fix the inner comparator's order at creation, and the string
  forms with `order:` copy it into the string comparator; the descriptor's `order` property is
  read again only for `nil` in the optional string forms.
- O8. [OSS-SD] `keyPath` answers the Swift key path for kind (a) and `nil` for (b) and (c);
  `stringComparator` answers the string comparator with its order reset to forward for (a) with
  a string and for (c), else `nil`.
- O9. [OSS-SD] `init?(_:comparing:)` answers `nil` when the `NSSortDescriptor` has no key or no
  selector, or when the selector is not `compare:`, `localizedStandardCompare:` or
  `localizedCompare:`; otherwise the descriptor takes the key, the direction (`ascending` true is
  forward) and the selector (framework branch).
- O10. [OSS-SD] `SortDescriptor`'s coding is the synthesized one over its stored `order`, key
  string and comparison; the comparison encodes `{"rawValue": 0}` for `compare:` and
  `{"rawValue": 1, "stringComparator": …}` for a string selector, and encoding kind (a) throws an
  `EncodingError.invalidValue`. Decoding refuses a raw value other than 0 or 1 and a
  `stringComparator` equal to `lexical` in any order.
- O11. [OSS-STR] `String.StandardComparator` encodes `options` (the raw `UInt` of its
  `String.CompareOptions`), `isLocalized` and `order`; `localizedStandard` is localized with
  numeric, case-insensitive, width-insensitive and forced-ordering options, `localized` is
  localized with none, `lexical` is unlocalized with none. Decoding throws for any combination
  other than those three (in either order). `String.Comparator` encodes `options`, `locale` and
  `order`, and `init(_:)` takes the current locale (framework branch).
- O12. [OSS-SD] Equality and hashing of `SortDescriptor` cover the key string, the order and
  the comparison.

## Unspecified: confirm with a probe

- Q1. Stability. Unspecified: confirm with a probe. Sort records `(key, tag)` with many equal
  keys by `KeyPathComparator(\.key)` with `sorted(using:)` and with `sort(using:)` on an
  `Array`; record the tags. Readings: input order kept for equal keys, or not.
- Q2. Changing `order` after creation. Unspecified: confirm with a probe. Make
  `SortDescriptor(\S.int)` (non-`NSObject` `S`), set `order = .reverse`, and record
  `compare(a, b)` for `a.int < b.int`; repeat for an `NSObject` class with the `Int` form, for
  `KeyPathComparator(\S.int)`, and for `SortDescriptor(\S.optInt)` with one `nil`. Readings: the
  result flips, or stays as made (O7 predicts no flip for the first and a flip for the others).
- Q3. `nil` placement. Unspecified: confirm with a probe. For each optional form
  (`SortDescriptor` generic, `SortDescriptor` `String?`, `NSObject` `Int?`, `KeyPathComparator`
  with and without a comparator), forward and reverse, record `compare(nil, 1)`,
  `compare(1, nil)`, `compare(nil, nil)`.
- Q4. Default string comparison. Unspecified: confirm with a probe. Sort `["a10", "a2", "B",
  "b", "a1"]` through `KeyPathComparator(\.s)`, `SortDescriptor(\.s)`, and with `.lexical`,
  `.localized`, `.localizedStandard`; the order tells numeric and case-insensitive comparison
  from code-point comparison.
- Q5. `keyPath` and `stringComparator` per form. Unspecified: confirm with a probe. Record
  whether each is `nil` (and for `keyPath`, whether it equals the key path given) for: the
  generic forms on a struct; the `NSObject` `Int` and `String` forms; a descriptor made by
  `init?(_:comparing:)`; and `stringComparator` after `init(_:comparator:order:)` with
  `.localized` and `.reverse` (equal to `.localized` or not).
- Q6. Equality. Unspecified: confirm with a probe. Record `==` for two `SortDescriptor`s made
  from the same key path with different orders, from different key paths of the same type, and
  from the same key path with `.lexical` vs `.localizedStandard`; same for `KeyPathComparator`;
  and `KeyPathComparator(\.s) == KeyPathComparator(\.s, comparator: String.StandardComparator.localizedStandard)`.
- Q7. Encoded forms. Unspecified: confirm with a probe. With `JSONEncoder` and `.sortedKeys`,
  record the text of: `SortOrder.forward` and `.reverse`; each `ComparisonResult`;
  `String.StandardComparator.lexical`, `.localized`, `.localizedStandard` and a reversed one;
  `String.Comparator(options: [.caseInsensitive], locale: nil)`; a `SortDescriptor` of the
  `NSObject` `Int` form and of the `NSObject` `String` form; and whether encoding the generic form
  on a struct throws (record the error's case only).
- Q8. Decoding refusals. Unspecified: confirm with a probe. Decode `ComparisonResult` from `2`,
  `SortOrder` from `1`, `String.StandardComparator` from options 1 localized `true`, and a
  `SortDescriptor<NSObject subclass>` with `rawValue` 2; record thrown or not and the
  `DecodingError` case.
- Q9. `init?(_:comparing:)`. Unspecified: confirm with a probe. Record `nil` or not for
  `NSSortDescriptor`s with selectors `compare:`, `localizedStandardCompare:`,
  `localizedCompare:`, `caseInsensitiveCompare:`, `localizedCaseInsensitiveCompare:`, with a
  comparator block, and with key `nil`; for the non-`nil` ones record `order` and the result of
  `compare` on two objects in each direction, and the sort order of an array by it.
- Q10. Multi-comparator rules. Unspecified: confirm with a probe. Record `sorted(using: [])`
  (empty list) on an unsorted array; `[c1, c2].compare(a, b)` for pairs equal under `c1`; and
  sorting by `[KeyPathComparator(\.last), KeyPathComparator(\.first, order: .reverse)]`.
- Q11. NaN. Unspecified: confirm with a probe. `ComparableComparator<Double>().compare(.nan, 1)`
  and the reverse, and `[3, .nan, 1, 2].sorted(using: KeyPathComparator(\Double.self))` written
  as text.
- Q12. `String.Comparator` defaults. Unspecified: confirm with a probe. Record
  `String.Comparator(.lexical).locale == nil`, `String.Comparator(.localized).locale ==
  Locale.current`, `String.Comparator(options: []).locale == Locale.current`, and `options.rawValue`
  of `String.Comparator(.localizedStandard)` (O11 predicts 833).

## Oracle answers

From public goldens already recorded (other areas):

- A1. `String(describing:)` of `SortDescriptor<Int>.self` is `SortDescriptor<Int>`, of
  `KeyPathComparator<String>.self` is `KeyPathComparator<String>`, of `SortOrder.self` is
  `SortOrder`, and of `ComparisonResult.self` is `NSComparisonResult`
  (`Foundation/TypeIndex/compile_SortDescriptor_name`, `compile_KeyPathComparator_name`,
  `compile_SortOrder_name`, `compile_ComparisonResult_name`).
- A2. For an `NSObject` subclass, `SortDescriptor(\Person.age, order:)` (an `Int` property) and
  `SortDescriptor(\Person.name, order:)` (a `String`) convert to `NSSortDescriptor`s with keys
  `age` and `name`, selectors `compare:` and `localizedStandardCompare:`, and `ascending` true for
  `.forward` and false for `.reverse`; and `people.sorted(using:)` with the Swift descriptor
  orders the three test objects as `NSArray.sortedArray(using:)` with the converted one
  (`Foundation/NSSortDescriptor/convert_age`, `convert_age_reverse`, `convert_name`,
  `convert_name_reverse`).

The following answers cite the public `Foundation/SortDescriptor` goldens:

- Q1. Both operations retain the input order within each group of equal keys in
  `stability_sorted` and `stability_sort`.
- Q2. Mutating order flips the comparison in `mutate_descriptor_object` and
  `mutate_key_path`. The Swift value and optional-integer descriptors retain their initial
  comparison in `mutate_descriptor_value` and `mutate_descriptor_optional`.
- Q3. In `nil_descriptor_optional`, `nil_descriptor_optional_string`,
  `nil_key_path_optional`, `nil_key_path_optional_custom`, and
  `nil_object_optional_string`, forward puts nil first and reverse puts nil last.
  Two nils compare equal in both directions.
- Q4. `string_descriptor_default`, `string_key_path_default`, and
  `string_localized_standard` put a2 before a10. `string_lexical` and
  `string_localized` put a10 before a2.
- Q5. `properties_value` and `properties_string` expose the original Swift key path,
  contrary to D7's description of non-NSObject types. `properties_object_value` and
  `properties_object_string` expose no Swift key path. The localized string descriptors
  expose a forward comparator even when created in reverse order. `bridge_compare`,
  `bridge_localized`, and `bridge_localized_standard` expose no Swift key path and
  expose a string comparator for the two localized selectors.
- Q6. `equality_descriptor` and `equality_key_path` distinguish changes in order,
  key path, and algorithm. `equality_key_path_default` equates the default string
  comparator with an explicit localized-standard comparator.
- Q7. `encode_order` and `encode_result` record Boolean and integer single values.
  `encode_standard_string` records options, isLocalized and order, with options 833
  for localized-standard. `encode_custom_string` records a null locale for an explicit
  nil locale. `encode_object_value` and `encode_object_string` match O10's keyed
  encoding. `encode_generic` records invalidValue.
- Q8. `decode_reject_order` records typeMismatch. `decode_reject_standard_string` and
  `decode_reject_descriptor` record dataCorrupted. `decode_reject_result` accepts 2,
  contrary to O3's vendored Swift implementation. `raw_result` preserves 2 and both
  Int bounds through raw-value initialization.
- Q9. `bridge_compare`, `bridge_localized`, and `bridge_localized_standard` accept
  their selectors and compare in the given direction. `bridge_block`,
  `bridge_nil_key`, `bridge_case_insensitive`, and
  `bridge_localized_case_insensitive` reject their inputs.
- Q10. `empty_sort` and `empty_in_place` preserve input order, and `empty_compare`
  returns same. `tie_compare`, `tie_sort`, `sort_multiple`, and `sorted_multiple`
  show that later comparators break ties.
- Q11. `comparable_nan` compares NaN and 1 as same in each operand order.
  `key_path_nan` retains the input order of [3, NaN, 1, 2].
- Q12. `string_default_locale` records a non-nil locale for the lexical conversion,
  current locale for the localized conversion and default options initializer, and
  raw options 833 for localized-standard.

## Probe coverage

All 32 documented `SortDescriptor.init(_:order:)` entries link to existing public
compile probes in the API inventory. The generic value and optional value forms
use `compile_descriptor_generic_key` and `compile_descriptor_generic_optional`.
The 30 NSObject forms use the corresponding `compile_object_init_*` probes.
Their oracle goldens record successful compilation; the NSObject probes compile
the initializer inside a function without invoking it.

The public probes cover stability, order mutation, nil placement, numeric string ordering,
descriptor properties, equality, coding, selector conversion, comparator chains, NaN, and
string comparator defaults. Default string ordering uses lowercase ASCII words with digit
runs. The default-locale checks compare locale values directly and do not record the host
locale identifier.

The follow-up public goldens record these results:

- `nil_object_boxed_integer` records nil before a boxed integer in forward order,
  after it in reverse order, and equal to nil in both orders.
- `string_locale_collation` and `string_literal_collation` both record “ä” after “z”
  in Swedish and before “z” in German. The supplied locale still affects these
  comparisons when `.literal` is set.
- In en_US_POSIX, `string_width_insensitive` records fullwidth “Ａ” before “A” by
  default and equal with width insensitivity. `string_diacritic_insensitive` records
  “é” after “e” by default and equal with diacritic insensitivity.
- `string_standard_forced_ordering` records “A2” after “a2” and “a02” after “a2”.
  The lowercase-before-uppercase order also appears in the selector-based
  `Foundation/NSSortDescriptor/strings_localizedStandardCompare_ascending` golden.
- `comparable_infinity` and `object_double_infinity` record negative infinity below
  the finite operand, positive infinity above it, negative infinity below positive
  infinity, and positive infinity equal to itself. `object_double_nan` records NaN
  below its finite operand and equal to NaN.
- `decode_selector_object` and `decode_selector_struct` accept the recorded
  `compare:` payload with or without a key. `decode_selector_keyless_nsstring`
  also records successful decoding for NSString. These goldens record decoding alone.
- The keyed `NSObject` descriptor in `compare_decoded_selector_object` returns
  ascending after decoding a `compare:` payload with the KVC key `key`.
  `compare_decoded_selector_nsstring_length` returns descending for “alpha”
  and “beta” with the key `length`.
- The localized-standard width probes record “Ａ2” after “A2” through
  `String.StandardComparator.localizedStandard` and through a Swift
  `SortDescriptor` converted from an `NSSortDescriptor` using
  `localizedStandardCompare:`.

Holdout coverage includes stability, order mutation, nil placement, numeric string ordering,
coding, selector conversion, comparator chains, explicit-locale string comparison, and
compilation of the optional scalar and value-type descriptor overloads. These behaviors each
have a public probe.

## Ended the process

The oracle run `001797240568458-5450bbab` observed two process exits:

- Calling `compare(_:_:)` with `NSString` values “alpha” and “beta” on a forward
  `SortDescriptor<NSString>` decoded with `compare:` and no key ended in a fatal
  error during descriptor conversion. Public controls record successful decoding
  of the same payload and compare the same strings with the decoded KVC key
  `length`.
- Calling `compare(_:_:)` on a forward `SortDescriptor<Row>` decoded with
  `compare:` and key `key`, with struct inputs `Row(key: 1)` and `Row(key: 2)`,
  raised an undefined-key exception. A keyed selector comparison requires
  its inputs to be KVC-compliant for the descriptor's key. The existing struct
  decode probe stops after decoding the same keyed payload. The keyed object
  control completes and the new Swift key-path probe compares the same struct
  inputs through their native key path.

Oracle run `001797241141147-e4181812` observed the same fatal error during
descriptor conversion for two more forward, keyless decoded descriptors:

- `SortDescriptor<NSNumber>.compare(_:_:)` with `compare:` and boxed integers
  1 and 2.
- `SortDescriptor<NSString>.compare(_:_:)` with `localizedStandardCompare:`
  and the strings “alpha” and “beta”.

The three observed decoded selector comparisons require a KVC key for
descriptor conversion. The goldens for `decode_keyless_number` and
`decode_keyless_localized_standard` record successful decoding of the two
payloads before comparison. `compare_decoded_keyed_number` and
`compare_decoded_keyed_localized_standard` put the same boxed integers and
strings in KVC properties and exercise the same selectors with a decoded key.
Both goldens record ascending order.

O6 also describes an initializer precondition for the `NSObject` forms.
Their key path must supply a KVC key string.

## Not probed

- The direct `NSObject` optional primitive key-path initializers have compile coverage.
  A runtime fixture needs a Swift optional primitive key path with a KVC key string
  (O6 and O7). The boxed integer probe reaches the selector through a nullable
  Objective-C object property and the public descriptor conversion (D8 and O9).
- Whether `SortComparator.localized` and `String.StandardComparator.localized` follow a change of
  the current locale made after first use (both are fixed objects in [OSS-STR]); settling it needs
  a probe that compares `"ä"` and `"z"` under two locales, which the oracle app cannot set at run
  time, so it stays open.

## Declarations in Nashi

The value-type implementations come from the vendored swift-foundation (ADR-0099).
The NSObject overloads and conversions share the KVC and selector evaluation of
NSSortDescriptor. Selector-based descriptors keep the KVC key for coding and
conversion. Comparing with a decoded selector-based descriptor requires a KVC
key, as recorded under “Ended the process.” Directly constructed keyless
NSSortDescriptor instances compare the objects themselves (NSSortDescriptor
memo U3).
Swift key-path descriptors keep their typed comparison and reject encoding.
The localized string comparators and the corresponding selector comparisons
share the bundled ICU collation implementation.
