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
the inputs that make the open answers differ and the value that tells them apart. Oracle observations are recorded below, including the calls that ended the process.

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
| [SF] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationInternationalization/String/SortDescriptor.swift (Apple’s official open source, including the Darwin conversion and its preconditions) |
| [SC] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationInternationalization/String/String%2BSortComparator.swift (Apple’s official open source for the standard Swift string comparators) |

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

Nashi implements these declarations in `Sources/Foundation/SortDescriptor/NSSortDescriptor.swift`.

### Outside the area

- The struct `SortDescriptor`, `KeyPathComparator`, `SortComparator` and `SortOrder`: area
  `Foundation/SortDescriptor` (they come from swift-foundation); only the two `init(_:)` that
  convert a `SortDescriptor` belong here.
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
- O3. [SF] Conversion uses the Swift descriptor’s KVC key string, direction, and selector.
  The deprecated overload traps if the Swift descriptor has no KVC key string.
- O4. [SC] The Darwin Swift localized standard comparator maps to `localizedStandardCompare:`.
  Its Swift implementation uses the current locale with numeric, case-insensitive,
  width-insensitive and forced comparison options.

## Oracle answers

These observations come from the public goldens for this area.

- U1. Default and explicitly nil selectors become `compare:`. The comparator initializer
  leaves `selector` nil (`properties_default`, `properties_nil_selector`, `properties_comparator`).
- U2. Calling a comparator descriptor's block returns its forward result even when the
  descriptor is descending (`read_comparator_comparator`, `read_comparator_key_path_comparator`).
  See “Ended the process” for selector descriptors.
- U3–U4. Descending comparison inverts selector and block results. Both a nil key and
  `"self"` compare the objects directly (`compare_descending_selector`,
  `compare_descending_comparator`, `sort_nil_key`, `sort_array_numbers`).
- U5–U6. Array and ordered-set sorts are stable, including the mutable forms
  (`stability_array_fifty`, `stability_mutable_array_fifty`, `stability_ordered_set_fifty`,
  `stability_mutable_ordered_set_fifty`). The `sort_tie_break` probes show that the second
  descriptor breaks ties in each of the five collection methods. Empty descriptor lists
  preserve the original sequence, including the sequence from `NSSet.allObjects`
  (`sort_array_empty_descriptors`, `sort_mutable_array_empty_descriptors`,
  `sort_ordered_set_empty_descriptors`, `sort_mutable_ordered_set_empty_descriptors`,
  `sort_set_empty_descriptors`).
- U7–U8. Missing dictionary values, nil properties and NSNull sort before present values
  in ascending order and after them in descending order (`sort_missing_ascending`,
  `sort_missing_descending`, `sort_optional_ascending`, `sort_optional_descending`,
  `sort_null_ascending`, `sort_null_descending`). Dotted paths reach nested object and
  dictionary values (`sort_nested_object`, `sort_nested_dictionary`).
- U9. Missing optional properties and explicit nulls also use missing-first ascending and
  missing-last descending order with a comparator descriptor. The comparator block is bypassed
  in those comparisons (`compare_comparator_nil_ascending`, `compare_comparator_nil_descending`,
  `compare_comparator_null_ascending`, `compare_comparator_null_descending`).
  A comparator can order mixed values (`sort_mixed_classes_comparator`). See “Ended
  the process” for default selector comparison.
- U10. Reversal creates a new descriptor and preserves the key and comparison mechanism.
  It drops the attached Swift key path, unlike the key-path preservation described in [CL].
  Reversing twice compares equal to the original, including the comparator form
  (`reverse_default`, `reverse_selector`, `reverse_comparator`, `reverse_key_path`, `reverse_nil_key`).
- U11. Equality checks key, direction and selector. An attached Swift key path does not
  affect equality, and separate comparator initializations compare unequal even with the
  same closure. The two equal pairs tested have unequal hashes
  (`equality_same_state`, `equality_key_path`, `equality_different_key`,
  `equality_different_direction`, `equality_different_selector`, `equality_same_comparator`,
  `equality_different_comparator`).
- U12. Copying returns the receiver, including for Swift key paths and blocks
  (`copy_string`, `copy_key_path`, `copy_comparator`, `copy_nil_key`).
- U13. All three description forms use `(key, direction, NO, selector)`. The nil key is
  empty and the block form uses `BLOCK(address)` in the selector position
  (`description_ascending`, `description_descending`, `description_nil_key`,
  `description_selector`, `description_key_path`, `description_comparator`).
- U14. An exposed Swift key path provides its KVC name and remains attached to the
  initialized descriptor and its copy. It is absent after reversal or keyed decoding
  (`properties_key_path`, `properties_key_path_comparator`, `copy_key_path`,
  `reverse_key_path`, `secure_archive_key_path`). The default initializer yields key `name`,
  the original key path, ascending `true`, and selector `compare:`. Comparing names `a` and `b`
  gives `.orderedAscending` (`properties_key_path`, `compare_key_path`). The comparator
  initializer yields key `age`, the original key path, ascending `false`, and a nil selector.
  Comparing ages 1 and 2 with the numeric comparator gives `.orderedDescending`
  (`properties_key_path_comparator`, `compare_key_path_comparator`).
- U15. Converting the tested Swift descriptors uses `localizedStandardCompare:` for a
  default string order and `compare:` for an integer. Direction carries over in both cases
  and the collection order matches Swift for the tested inputs
  (`convert_name`, `convert_name_reverse`, `convert_age`, `convert_age_reverse`).
- U16. Secure coding is supported. Round trips preserve key, direction and selector for
  the selector forms. Encoding a block descriptor fails with Cocoa error 4866. A keyed
  decoder with no fields constructs a nil-key descending descriptor
  (`supports_secure_coding`, `secure_archive_string`, `secure_archive_selector`,
  `secure_archive_nil_key`, `secure_archive_key_path`, `secure_archive_comparator`,
  `explicit_coding_absent`).
  In the tested descending `"name"` archive, `NSAscending` and `NSReverseNullOrder`
  are false booleans, and `NSKey` and `NSSelector` are object references. The object table
  contains the strings `$null`, `name` and `caseInsensitiveCompare:` (`secure_archive_field_forms`,
  oracle golden refreshed in `04313e847`). The probe uses XML property-list serialization of
  each numeric field to distinguish a boolean from a numeric zero or one.
- U17. Insecurely decoded and freshly made descriptors can evaluate immediately.
  Securely decoded descriptors can compare and sort after `allowEvaluation()`, and
  repeating that call on a fresh descriptor leaves comparison unchanged
  (`evaluation_insecure_without_allow`, `evaluation_secure_compare_after_allow`,
  `evaluation_secure_after_allow`, `evaluation_fresh_double_allow`).
  Reversing the securely decoded ascending `"self"` descriptor produces a descending
  descriptor with the same key and selector. Its comparison returns `.orderedDescending`
  for 1 against 2 both before and after enabling evaluation on the reverse
  (`evaluation_secure_reversed_properties`, `evaluation_secure_reversed_before_allow`,
  `evaluation_secure_reversed_after_allow`). D10's evaluation restriction applies to the
  decoded receiver. The simulator does not carry it over to the new descriptor.
- U18. Immutable array sorting leaves the receiver unchanged. Sorting a mutable ordered set
  preserves membership (`sort_array_preserves_receiver`, `sort_mutable_ordered_set_membership`).
- U19. The paired `strings_<selector>_ascending` and `strings_<selector>_descending` goldens
  give these orders for the selectors in D4. The case-insensitive forms preserve the input
  order of case ties.

  | Selector | Ascending | Descending |
  |---|---|---|
  | `compare:` | A, B, a, b, e, é, file10, file2 | file2, file10, é, e, b, a, B, A |
  | `caseInsensitiveCompare:` | a, A, b, B, e, é, file10, file2 | file2, file10, é, e, b, B, a, A |
  | `localizedCompare:` | a, A, b, B, e, é, file10, file2 | file2, file10, é, e, B, b, A, a |
  | `localizedCaseInsensitiveCompare:` | a, A, b, B, e, é, file10, file2 | file2, file10, é, e, b, B, a, A |
  | `localizedStandardCompare:` | a, A, b, B, e, é, file2, file10 | file10, file2, é, e, B, b, A, a |

## Ended the process

Public observations from oracle run `001797231028474-05547ed0`. For each, only that the process
ended, the precondition it shows, and the probes that bound it are recorded.

- P1 and P3. The process ended in `sortedArray(using:)` on an `NSArray` of two `Person` objects
  (ages 2 and 1) with an ascending descriptor for a key the objects do not have (`"missing"`), and
  in `compare(_:to:)` of an ascending `"age"` descriptor given a compliant person and a plain
  `NSObject`. Precondition: every object whose value is read must be key-value-coding compliant
  for the descriptor's key (D13). Bounding probes: the getters read before any comparison; a
  one-element array sorted with the unavailable key (no value is read); comparison and a
  two-element sort with the available key.
- P2. The process ended in `sortedArray(using:)` on `["b", "a"]` with an ascending `"self"`
  descriptor whose selector is `noSuchCompare:`. Precondition: the values must implement the
  descriptor's selector (D13). Bounding probes: the same selector on a one-element array; two
  strings sorted with `compare:`.
- U2. The process ended while evaluating `descriptor.comparator(lhs, rhs)` for an ascending
  default `"age"` descriptor with numbers 1 and 2, and for an ascending `"name"` descriptor with
  `caseInsensitiveCompare:` and strings `"a"`, `"B"`. Which part of the expression (reading the
  property or calling the block) ended it is not known. Precondition: read `comparator` only from
  descriptors made with a comparator (D5). Bounding probes: the other properties of those
  descriptors; reading and calling the block of descriptors made with one.
- U9. The process ended sorting an `NSArray` of `NSNumber(2)` and `NSString("1")` with an
  ascending default `"self"` descriptor. Precondition: the values must be comparable with each
  other by the selector. Bounding probes: homogeneous numbers with the default selector; the
  mixed pair with a comparator block that orders both classes.
- U14. The process ended in `NSSortDescriptor(keyPath:ascending:)` given `\Row.score`, a key path
  of a plain Swift struct, before the descriptor could be inspected or used. Precondition: the key
  path must have a key-value-coding string form (a property exposed to Objective-C). Bounding
  probes: reading the plain Swift property through the key path; building a descriptor from an
  exposed key path and sorting with it.
- U17. Secure decoding of an ascending `"self"` descriptor succeeded; then `compare(_:to:)` with 1
  and 2, and `sortedArray(using:)` on `[3, 1, 2]`, each ended the process. Precondition: a
  descriptor decoded with secure coding must receive `allowEvaluation()` before it compares (D10).
  Bounding probes: the decoded properties read before evaluation; comparison and sorting after
  `allowEvaluation()`, each in its own probe.

## Not probed

The deprecated `init(_:)` without the `NSObject` constraint has compile-only coverage.

Additional observations would settle the following cases.

- The effect of decoding `NSReverseNullOrder` set to true. Decode otherwise identical
  descriptors with both boolean values and compare a missing value with a present value
  in both directions. Also inspect archives of reversed descriptors for that field.
- The description marker on the reversed descriptor before and after enabling evaluation.
- Localized string collation in a nondefault locale and with width variants, canonically
  equivalent strings, punctuation, and equal numeric runs of different lengths.
- Conversion of explicitly chosen Swift string comparators, including the lexical and localized
  comparators, with values whose case and numeric order distinguish their selectors.
