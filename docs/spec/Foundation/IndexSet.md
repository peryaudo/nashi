<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/IndexSet

Spec memo for the value type `IndexSet` with its nested types `IndexSet.Index` and
`IndexSet.RangeView` (PROMPT.md §7.6 step 2). Every statement is an own-words summary of the
cited page; nothing is quoted. "Unspecified" marks what the pages do not say; each such item
names the probe that asks the oracle. Probe names are relative to
`conformance/probes/Foundation/IndexSet/`; holdout probes are counted but never named here
(PROMPT.md §7.4), so an item may have more probes than it lists.

## Sources

Fetched 2026-11-23 from developer.apple.com, one page at a time, more than one second apart.
Every member page is `https://developer.apple.com/documentation/foundation/indexset/<suffix>`;
the exact URL of each symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Page |
|---|---|
| [IS] | https://developer.apple.com/documentation/foundation/indexset |
| [Index] | https://developer.apple.com/documentation/foundation/indexset/index |
| [RV] | https://developer.apple.com/documentation/foundation/indexset/rangeview-swift.struct |
| [RV.*] | the seven member pages and the `Index` alias page below [RV] (`startindex`, `endindex`, `subscript(_:)-8gh0x`, `subscript(_:)-5r66q`, `index(after:)`, `index(before:)`, `makeiterator()`, `index`) |
| [init] | `init()`, `init(integer:)`, `init(integersin:)-40cz3` (Range), `init(integersin:)-2zs95` (generic), `init(integersin:)-54nqd` (RangeSet) |
| [props] | `count`, `first`, `last`, `isempty`, `startindex`, `endindex`, `rangeview-swift.property`, `element` |
| [count-in] | `count(in:)-v622` (Range), `count(in:)-7irji` (generic) |
| [subscript] | `subscript(_:)` |
| [algebra] | `union(_:)`, `intersection(_:)`, `symmetricdifference(_:)`, `formunion(_:)`, `formintersection(_:)`, `formsymmetricdifference(_:)` |
| [insert] | `insert(_:)`, `insert(integersin:)-28eld` (Range), `insert(integersin:)-9wcrp` (generic), `update(with:)` |
| [remove] | `remove(_:)`, `remove(integersin:)-7dhfw` (Range), `remove(integersin:)-54370` (ClosedRange), `removeall()` |
| [contains] | `contains(_:)`, `contains(integersin:)-9frtv` (IndexSet), `contains(integersin:)-sma8` (Range), `contains(integersin:)-4k1o8` (generic) |
| [intersects] | `intersects(integersin:)-3sdmv` (Range), `intersects(integersin:)-9cq7w` (generic) |
| [index] | `index(after:)`, `index(before:)`, `formindex(after:)`, `formindex(before:)` |
| [index-range] | `indexrange(in:)-539lz` (Range), `indexrange(in:)-6057o` (generic) |
| [find] | `integergreaterthan(_:)`, `integergreaterthanorequalto(_:)`, `integerlessthan(_:)`, `integerlessthanorequalto(_:)` |
| [filter] | `filteredindexset(includeinteger:)`, `filteredindexset(in:includeinteger:)-6cdvc` (Range), `filteredindexset(in:includeinteger:)-9dn86` (ClosedRange) |
| [iter] | `makeiterator()` |
| [shift] | `shift(startingat:by:)` |
| [rv-of] | `rangeview(of:)-5xqe8` (Range), `rangeview(of:)-4jdy1` (generic) |
| [OvI] | https://github.com/apple/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/IndexSet.swift (Apple's official open source, Apache-2.0 with the runtime library exception; read 2026-12-08 for the decode path, and again that day for `union`, `formUnion`, the four integer searches and the range conversion of `insert(integersIn:)`, see "Negative locations and lengths") |
| [req] | the requirement pages of the protocols the three types conform to (fetched 2026-11-24): under https://developer.apple.com/documentation/swift/ `customstringconvertible/description`, `customdebugstringconvertible/debugdescription`, `customreflectable/custommirror`, `hashable/hash(into:)`, `equatable/==(_:_:)`, `encodable/encode(to:)`, `decodable/init(from:)`, `expressiblebyarrayliteral/init(arrayliteral:)`, `expressiblebyarrayliteral/arrayliteralelement`, the four operators of `comparable`; and https://developer.apple.com/documentation/foundation/referenceconvertible/referencetype |

Oracle observations are the goldens under `conformance/goldens/Foundation/IndexSet/`, one file
per public probe of the same name (267 files); "Oracle answers" below states what they record
and nothing else. No page was fetched again for the revision of 2026-12-07, which added that
section and the declarations.

## Scope

- In: the struct `IndexSet`, its alias `Element`, the 52 members [IS] lists, the struct
  `IndexSet.Index`, the struct `IndexSet.RangeView` with its alias `Index` and seven members,
  the documented conformances of the three types, and the members those conformances require.
  `api-docs/Foundation.json` lists them under the area `Foundation/IndexSet`: 64 symbols with
  pages under [IS], 23 conformances, and 17 requirement members, 104 entries in all.
- The requirement members have no page under [IS], [Index], or [RV]; they are recorded with
  `requirementOf` and the protocol's page [req]. For
  `IndexSet`: `description`, `debugDescription`, `customMirror`, `hash(into:)`, `==`,
  `encode(to:)`, `init(from:)`, `init(arrayLiteral:)`, `ArrayLiteralElement`, and
  `ReferenceType` (`NSIndexSet`, the reference type [IS] links to). For `IndexSet.Index`:
  `description`, `==`, `<`, `<=`, `>`, `>=`. For `RangeView`: `==`. Their compile probe is the
  conformance compile probe of their type, which builds only if the requirement is met;
  `hashValue` is not recorded, since `Hashable` derives it from `hash(into:)`.
- Overloads share a `name` in `api-docs` (`init(integersIn:)`, `count(in:)`, ...); an entry is
  identified by `name` together with `declaration` and `url`, which differ per overload.
- Out: `NSIndexSet` and `NSMutableIndexSet`, which [IS] only links to as the reference types;
  they are Objective-C classes and their own area. `ReferenceConvertible` is recorded as a
  conformance and checked by a compile probe, but no probe casts to `NSIndexSet`.
- Out: the members `IndexSet` gets from the default implementations of `SetAlgebra`,
  `Collection`, and `Sequence` (`subtracting`, `isSubset(of:)`, `map`, `reversed`, ...). [IS]
  lists none of them as symbols of `IndexSet`. A few probes use them as the "interaction"
  case (`setalgebra_*`, `collection_*`, `init_from_sequence`).
- Not in `api-docs`: `Copyable`, `Escapable`, and `SendableMetatype`, which [IS] lists under
  "Conforms To". They are marker protocols the compiler derives, with nothing to declare.
- [RV] lists `count`, `first`, `last`, `isEmpty`, and `contains(_:)` among the topics of
  `RangeView`, but the links lead to the pages of the `IndexSet` members; they are not recorded
  as symbols of `RangeView`.

## Documented behavior

The type [IS]
- A collection of unique integers, meant as indexes into another collection.
- Valid values are 0 through `Int.max - 1`; anything else is called an error, without saying
  what kind (see "Not probed").
- `Element` is `Int` [props].
- Conforms to `SetAlgebra`, `BidirectionalCollection` (so `Collection`, `Sequence`),
  `Equatable`, `Hashable`, `Encodable`, `Decodable`, `ExpressibleByArrayLiteral`,
  `CustomStringConvertible`, `CustomDebugStringConvertible`, `CustomReflectable`,
  `ReferenceConvertible`, `Sendable`.
- Available from iOS 8.0; nothing in the area is deprecated. The one later member is the
  `RangeSet` initializer, iOS 18.0.

Creating [init]
- `init()` gives an empty set; `init(integer:)` a set of one integer; `init(integersIn:)` with a
  `Range<Int>` the integers of that range.
- A generic `init(integersIn:)` takes any `RangeExpression` whose bound is `Int`.
- `init?(integersIn: RangeSet<Int>)` is failable. Its page has no description at all.

Counting and ends [props] [count-in]
- `count` is the number of integers in the set; `isEmpty` says whether there is none.
- `first` and `last` are the first and last integer, `nil` for an empty set.
- `count(in:)` is the number of members that lie inside the given range (Range and generic
  forms).

Indexes [props] [subscript] [index] [Index]
- `IndexSet.Index` is the way to reach the stored integers; it is `Comparable` and has a
  `description`.
- `startIndex` and `endIndex` are the beginning and the end; `subscript(_:)` reads the one
  element at an index and is read-only.
- `index(after:)` and `index(before:)` return the following and preceding index;
  `formIndex(after:)` and `formIndex(before:)` change the given index in place. Neither is
  `mutating` on the set.
- `indexRange(in:)` returns a range of indexes that can subscript the set: the indexes of the
  members that lie inside the given range of integers. The Range form's page adds that the
  result is empty when no member lies inside [index-range].

Set algebra [algebra]
- `union`, `intersection`, `symmetricDifference` return the combined set; `formUnion`,
  `formIntersection`, `formSymmetricDifference` are their mutating forms. The pages say no more
  than union, intersect, and exclusive or.

Inserting and removing [insert] [remove]
- `insert(_:)` inserts one integer and returns the pair `(inserted:, memberAfterInsert:)`; the
  result may be discarded. The page does not describe the two values.
- `update(with:)` is described with the same words as `insert(_:)` and returns an optional
  integer that may be discarded.
- `insert(integersIn:)` inserts a range (Range and generic forms).
- `remove(_:)` removes one integer and returns an optional integer that may be discarded;
  `remove(integersIn:)` removes a range (Range and ClosedRange forms; there is no generic form);
  `removeAll()` removes everything.

Membership [contains] [intersects]
- `contains(_:)` says whether one integer is a member.
- `contains(integersIn:)` says whether all integers of a range (Range and generic forms) or all
  members of another index set are members.
- `intersects(integersIn:)` says whether any integer of a range is a member (Range and generic
  forms).

Finding [find]
- `integerGreaterThan`, `integerGreaterThanOrEqualTo`, `integerLessThan`,
  `integerLessThanOrEqualTo` return "an" integer of the set that stands in that relation to the
  argument, or `nil` when there is none. The pages do not say that it is the nearest one.

Selecting [filter]
- `filteredIndexSet(includeInteger:)` returns the set of the members the predicate accepts.
- The `in:` forms (Range and ClosedRange) call the predicate for the members that lie inside
  the range.
- All three rethrow what the predicate throws.

Iterating [iter]
- `makeIterator()` returns an `IndexingIterator<IndexSet>`.

Shifting [shift]
- `shift(startingAt:by:)` with a positive amount moves every member at or after the start to
  the right by that amount, leaving a hole at the start; with a negative amount it moves them to
  the left and thereby deletes the members that lay just before the start.

Range view [RV] [RV.*] [props] [rv-of]
- `rangeView` is a view of the whole set organized by ranges; `rangeView(of:)` a view of the
  part inside the given range of integers (Range and generic forms).
- `RangeView` is a `BidirectionalCollection` of `Range<Int>`, `Equatable` and `Sendable`. Its
  `Index` is `Int`; `startIndex` and `endIndex` are stored constants (`let`).
- A set made of 1..<5, 7..<10, and 13 gives three ranges from the view's iterator, then `nil`.
- `subscript(_:)` by an index gives one range; by a range of indexes a `Slice<RangeView>`.
- `index(after:)`, `index(before:)`, and `makeIterator()` as for any collection.

## Unspecified: confirm with a probe

What the public goldens answered for these items is under "Oracle answers"; the items stay
listed here because the pages still do not say it.

Text and encoded forms
- The text of `description`: `description_basic`, `description_empty`, `string_interpolation`,
  and for one member `description_single_member`.
- The text of `debugDescription`: `debug_description_two_ranges`, `debug_description_empty`,
  and holdout probes.
- The text of `IndexSet.Index.description`: `start_index_description`,
  `index_description_middle`; of `endIndex` `index_description_end_index`, of an empty set's
  `startIndex` `index_description_empty_start`, in a set of one range
  `index_description_single_range`; and holdout probes.
- The encoded form (keys and layout) of `Encodable`: `codable_json_encoding`; that a decode of
  another shape fails: `codable_decode_wrong_shape`; with which kind of `DecodingError`:
  `codable_decode_wrong_shape_error`; the order of the keys without `.sortedKeys`:
  `codable_json_key_order`, and what the form without `.sortedKeys` holds apart from that
  order (its keys, values, and length in bytes): `codable_json_unsorted_contents`; decoding ranges that overlap or come in descending order:
  `codable_decode_overlapping`, `codable_decode_unsorted`, and a holdout probe; decoding a
  range whose length is negative, whose location is negative, or whose end passes `Int.max`
  (whether it throws, with which kind of `DecodingError`, or what set it gives):
  `codable_decode_negative_location`; a negative length and an end past `Int.max` end the
  process ("Ended the process").
- What the inputs one step short of those that end the process give: the probes of "Corrections
  of the probes that end the process".
- What a negative location or length does, decoded and given to `insert(integersIn:)`: the
  probes of "Negative locations and lengths" under "Not probed".
- The children of the custom mirror: their labels `mirror_children`, the type and contents of
  the first child's value `mirror_child_value`, its text `mirror_child_text` and a holdout
  probe, the display style `mirror_display_style`, and the children for an empty set
  `mirror_empty_set`.

Initializers
- What a range without a lower bound starts at, and what a range without an upper bound ends at,
  in the generic `init(integersIn:)`: `init_generic_partial_up_to`, `init_generic_partial_from`,
  and a holdout probe. The same question for every other generic member:
  `count_in_generic_partial_from`, `count_in_generic_partial_through`,
  `contains_generic_partial`, `intersects_generic_partial_up_to`,
  `index_range_generic_partial_from`, `index_range_generic_partial_up_to`,
  `range_view_of_generic_partial_from`, `range_view_of_generic_partial_through`.
- When `init?(integersIn: RangeSet<Int>)` returns `nil` (tried with negative integers), and what
  it holds otherwise: `init_rangeset_basic`, `init_rangeset_range_view`,
  `init_rangeset_negative`, and a holdout probe; of a `RangeSet` of empty ranges
  `init_rangeset_empty_ranges`, and of one whose upper bound is `Int.max`
  `init_rangeset_reaching_max`.
- Whether `init(integersIn:)` with an empty range equals `init()`: `init_range_empty`.

Results the pages do not describe
- The two members of the result of `insert(_:)` for a new and for a present integer:
  `insert_existing_member`, `insert_zero`, `insert_absent_member_after_insert`.
- What `update(with:)` returns for a new and for a present integer: `update_existing_member`,
  `update_with_absent_member`, and a holdout probe.
- What `remove(_:)` returns for a present and for an absent integer: `remove_existing_member`,
  `remove_missing_member`.
- Which integer the four `integer...` searches return when several qualify (the nearest or
  another): `integer_greater_than_member`, `integer_greater_than_or_equal_gap`,
  `integer_less_than_non_member`, `integer_search_walks_set`.
- `contains(integersIn:)` with an empty index set or an empty range (vacuous truth or not):
  `contains_index_set_empty_argument`, `contains_range_empty`.
- `intersects(integersIn:)` and `count(in:)` with an empty range: `intersects_range_empty`,
  `count_in_range_empty_range`.
- `indexRange(in:)` when no member lies inside, for the generic form (only the Range form's page
  promises an empty result), and which empty range it is: `index_range_gap`,
  `index_range_outside`, `index_range_generic_partial_up_to`, `index_range_on_empty_set`, and
  the bounds compared with the indexes around the gap `index_range_gap_bounds`.

Predicates
- The order and the number of the predicate's calls in `filteredIndexSet`:
  `filtered_call_order`, `filtered_in_range_calls`, `filtered_in_closed_single_member`.
- Whether the predicate is called at all for an empty range, a gap, or an empty set:
  `filtered_in_range_empty_range`, `filtered_in_range_gap`, `filtered_empty_set`, and a holdout
  probe.
- That a thrown error leaves through `filteredIndexSet`: `filtered_throwing`, and through
  the two `in:` forms: `filtered_in_range_throwing`, `filtered_in_closed_throwing`.

Ranges inside the set
- That adjacent members are held as one range and that inserting, removing, and combining merge
  and split ranges accordingly (the pages speak of ranges only in [RV]):
  `array_literal_consecutive_form_one_range`, `insert_joins_ranges`, `insert_range_overlapping`,
  `insert_generic_bridges_gap`, `remove_range_splits`, `remove_closed_splits`,
  `union_adjacent_ranges_merge`, `symmetric_difference_ranges`, `range_view_after_mutation`.
- Whether `rangeView(of:)` clips a range that the given range cuts through:
  `range_view_of_basic`, `range_view_of_generic_closed`, `range_view_of_lower_bound_in_gap`.
- `rangeView(of:)` for an empty range, a gap, and an empty set: `range_view_of_empty`.
- The index values of a `RangeView`, of the whole set and of a later part (whether they start at
  zero): `range_view_indexes`, `range_view_of_indexes`, `range_view_of_later_first_element`.
- Whether a `RangeView` taken before a mutation keeps the old contents: `range_view_snapshot`;
  the same for an iterator: `iterator_before_remove` and a holdout probe.
- When two `RangeView` values are equal: the view of a copy and of another set
  `range_view_equatable`; of an equal set built another way (contents or identity)
  `range_view_equal_separately_built`; a `rangeView(of:)` with the same ranges as a plain view
  `range_view_of_whole_equals_plain`; of a part, `range_view_of_front_equals_part_set` and a
  holdout probe.

Shifting
- [shift] describes the hole and the deleted members with bracket ranges that do not read as
  ordinary intervals, so every case is asked: `shift_right_basic`, `shift_left_basic`,
  `shift_zero_delta`, `shift_start_past_last`, `shift_right_from_zero`,
  `shift_right_start_in_gap`, `shift_left_joins_ranges`, `shift_empty_set`, and, for the
  documented deletion of the members just before the start, `shift_left_overwrites_members`;
  a start inside a range with an amount reaching below that range's start,
  `shift_left_inside_range` and a holdout probe.

Other
- That equal sets hash alike however they were built: `hashable_equal_sets` and
  `hashable_dictionary_key`. Hash values themselves are never recorded; they differ between
  processes.
- The largest valid value, `Int.max - 1`, as a member: `element_largest_valid`; a range of about
  3 * 10^12 integers held as one range: `init_range_large`, and a holdout probe.

## Oracle answers

Each line names the golden that records it (`conformance/goldens/Foundation/IndexSet/<name>.json`)
and the input of the probe of that name. `S` is the set of 1, 2, 3, 4, 7, 8, 9, 13 (three
ranges: 1..<5, 7..<10, 13..<14). An answer holds for the inputs given; what a golden does not
record is under "Not probed". The answers of holdout probes are not stated here.

Text and encoded forms
- `description` is the count followed by the word "indexes": "8 indexes" for `S`
  (`description_basic`), "0 indexes" for the empty set (`description_empty`), "3 indexes" for
  3..<6, and string interpolation gives the same text (`string_interpolation`); "1 indexes"
  for one member, the plural kept (`description_single_member`).
- `debugDescription` is the same text: "4 indexes" for 0, 1, 2, 10
  (`debug_description_two_ranges`), "0 indexes" for the empty set (`debug_description_empty`).
- `Index.description` of `S.startIndex` is "index 1 in a range of 1..<5 [range #1/3]"
  (`start_index_description`); of the index five steps later, whose element is 8, it is
  "index 8 in a range of 7..<10 [range #2/3]" (`index_description_middle`). So the text holds
  the element, the range that contains it, the position of that range counted from 1, and the
  number of ranges. `endIndex` of 0, 1, 5 is "index 6 in a range of 5..<6 [range #2/2]", the
  upper bound of the last range held in that range (`index_description_end_index`); the empty
  set's `startIndex` is "index 0 in a range of 0..<0 [range #0/0]"
  (`index_description_empty_start`) and equals its `endIndex` (`start_index_equals_end_empty`);
  in 3, 4, 5 the second index is "index 4 in a range of 3..<6 [range #1/1]"
  (`index_description_single_range`).
- JSON of `S` with sorted keys: an object with the one key `indexes`, whose value is an array
  with one object per range in ascending order, each with `length` and `location`: (4, 1),
  (3, 7), (1, 13) (`codable_json_encoding`). Encoding and decoding gives an equal set
  (`codable_round_trip`).
- Decoding ranges that overlap (location 1 length 5, location 3 length 5) gives the one range
  1..<8 (`codable_decode_overlapping`); ranges in descending order (10 length 2, then 1 length
  2) give 1..<3, 10..<12 (`codable_decode_unsorted`); neither throws. The key order without
  `.sortedKeys` has no golden: the oracle's three runs did not agree (`quarantine.txt`).
- Without `.sortedKeys`, the encoding of 5, 6, 20 is 66 bytes long; decoded, its one top key is
  `indexes`, holding two objects whose keys are `length` and `location`: length 2 location 5,
  then length 1 location 20 (`codable_json_unsorted_contents`). The golden records no key
  order; 66 is the length of the form with no whitespace, which the implementation writes.
- `IndexSet` builds as `SetAlgebra`, `BidirectionalCollection`, `Hashable`, `Codable`,
  `Sendable`, `CustomStringConvertible`, `CustomDebugStringConvertible`, `CustomReflectable`
  and `ExpressibleByArrayLiteral` together (`compile_conformances_IndexSet_unbridged`).
- Decoding the JSON array `[1, 2, 3]` as an `IndexSet` throws (`codable_decode_wrong_shape`),
  and the error is `DecodingError.typeMismatch` (`codable_decode_wrong_shape_error`).
- Decoding the one range location -1, length 3 does not throw and gives the set whose one
  range is 63..<64 (`codable_decode_negative_location`, oracle run of 2026-12-07). This
  contradicts the statement this memo made before that run (a negative location is held as
  -1..<2, as plain integer arithmetic gives), and no documented rule yields it.
- Location -1 with a length from 1 to 65 gives the one member 63 and nothing else, in the
  decode and in `insert(integersIn:)` alike; length 0 gives the empty set; the members already
  there stay, and the order of the decoded objects does not matter. A longer range is held as
  given, and `insert(-1)` holds -1. The rule, its probes and the locations below -1 are under
  "Negative locations and lengths" (oracle runs of 2026-12-08).
- The mirror of `S` has one child labeled `ranges` (`mirror_children`); the empty set's mirror
  has the same one label (`mirror_empty_set`). The child's value is a `[Range<Int>]` holding
  1..<5, 7..<10, 13..<14, not an array of closed ranges and not a `RangeView`
  (`mirror_child_value`); `String(describing:)` of it is
  "[Range(1..<5), Range(7..<10), Range(13..<14)]" (`mirror_child_text`). The display style is
  `struct` (`mirror_display_style`).

Initializers and partial ranges
- A range without a lower bound starts at 0: `init(integersIn: ..<4)` holds 0, 1, 2, 3
  (`init_generic_partial_up_to`); `count(in: ..<0)` is 0, `..<3` is 2 and `...3` is 3 for `S`
  (`count_in_generic_partial_through`); `intersects(integersIn: ..<1)` is false and `...1`
  true (`intersects_generic_partial_up_to`); for 0..<6, `contains(integersIn:)` is true for
  `...5` and `..<6`, false for `...6` (`contains_generic_partial`).
- A range without an upper bound ends with `Int.max - 1` as its last member:
  `init(integersIn: (Int.max - 4)...)` has 4 members, the first `Int.max - 4`, the last
  `Int.max - 1` (`init_generic_partial_from`). `init(integersIn: 0..<3_000_000_000_000)` has
  that count, last member 2999999999999 and one range (`init_range_large`). For `S`, `count(in: 7...)` is 4 and `14...` is
  0 (`count_in_generic_partial_from`); `indexRange(in: 8...)` covers 8, 9, 13 and its upper
  bound equals `endIndex` (`index_range_generic_partial_from`); `rangeView(of: 8...)` is
  8..<10, 13..<14 and of `14...` has no range (`range_view_of_generic_partial_from`).
- `init?(integersIn:)` of a `RangeSet` of 1..<4 and 7..<9 is not `nil` and holds 1, 2, 3, 7, 8
  (`init_rangeset_basic`); of 1..<3, 3..<5, 8..<9 it has the ranges 1..<5 and 8..<9
  (`init_rangeset_range_view`); of -3..<2 it is `nil` (`init_rangeset_negative`); of the
  empty ranges 3..<3 and 7..<7 it is an empty set, not `nil` (`init_rangeset_empty_ranges`);
  of (Int.max - 3)..<Int.max it holds 3 members, the last `Int.max - 1`
  (`init_rangeset_reaching_max`).
- `init(integersIn: 3..<3)` is empty and equal to `init()` (`init_range_empty`).
- `init(integer: Int.max - 1)` has one member, which `contains` finds, and does not contain
  `Int.max - 2` (`element_largest_valid`).
- An array literal may be unsorted and repeat members (`array_literal_unsorted_duplicates`).

Results the pages do not describe
- `insert(2)` into the set of 1, 2 returns `inserted` true and `memberAfterInsert` 2, and the
  set is unchanged (`insert_existing_member`): `inserted` is true for a member already
  present. `insert(0)` into the set of 3 returns `inserted` true (`insert_zero`).
- `update(with: 2)` on the set of 1, 2 returns 2 (`update_existing_member`). `update(with:)`
  changes the set as `insert(_:)` does (`update_agrees_with_insert`).
- `remove(7)` on `S` returns 7 (`remove_existing_member`); `remove(5)` returns `nil` and
  leaves the set as it was (`remove_missing_member`).
- The four searches return the nearest member. On `S`: `integerGreaterThan(2)` 3 and `(4)` 7
  (`integer_greater_than_member`); `integerGreaterThanOrEqualTo(5)` 7, `(0)` 1
  (`integer_greater_than_or_equal_gap`), `(13)` 13, `(14)` `nil`
  (`integer_greater_than_or_equal_none`); `integerLessThan(6)` 4, `(100)` 13
  (`integer_less_than_non_member`), `(1)` and `(0)` `nil` (`integer_less_than_none`);
  `integerLessThanOrEqualTo(0)` `nil` (`integer_less_than_or_equal_none`);
  `integerGreaterThan(13)` and `(50)` `nil` (`integer_greater_than_none`). On the empty set
  each of the four returns `nil` (the same four `*_none` goldens).
- `contains(integersIn:)` with an empty index set is true, on `S` and on the empty set
  (`contains_index_set_empty_argument`); with an empty range it is false, at a member (2..<2)
  and in a gap (5..<5) (`contains_range_empty`). A range that spans a gap is not contained
  (`contains_range_spanning_gap`).
- `intersects(integersIn: 2..<2)` on `S` is false, and so is 0..<10 on the empty set
  (`intersects_range_empty`); `count(in: 3..<3)` is 0 (`count_in_range_empty_range`).
- `indexRange(in:)` on `S` is an empty range for 5..<7 (`index_range_gap`), 0..<1 and 14..<30
  (`index_range_outside`), 2..<2 (`index_range_empty_range`) and the generic 5...6
  (`index_range_generic_partial_up_to`); for 0..<100 its bounds equal `startIndex` and
  `endIndex` (`index_range_whole`). For the gap 5..<7 the empty range's lower bound is the
  index of 7, "index 7 in a range of 7..<10 [range #2/3]", neither `startIndex`, `endIndex` nor
  the index of 4 (`index_range_gap_bounds`); on an empty set it is `startIndex`
  (`index_range_on_empty_set`).
- `insert(20)` into the set of 10 returns `inserted` true and `memberAfterInsert` 20
  (`insert_absent_member_after_insert`); `update(with: 3)` on 10, 11 returns 3 and adds it
  (`update_with_absent_member`). So both return the given integer, and `inserted` is true,
  whether or not it was a member.

Predicates
- `filteredIndexSet(includeInteger:)` calls the predicate once per member in ascending order
  (`filtered_call_order`) and not at all for the empty set (`filtered_empty_set`).
- The `in:` forms call it only for the members inside the range, ascending: 3, 4, 7, 8 for
  3..<9 (`filtered_in_range_calls`), 7 alone for 7...7 (`filtered_in_closed_single_member`),
  and not at all for 3..<3 (`filtered_in_range_empty_range`) or the gap 5..<7
  (`filtered_in_range_gap`); both results are empty.
- An error thrown at the member 7 leaves all three forms as that error (`filtered_throwing`,
  `filtered_in_range_throwing`, `filtered_in_closed_throwing`).

Ranges inside the set
- The range view always shows maximal ranges: the literal 3, 4, 5, 6 is 3..<7
  (`array_literal_consecutive_form_one_range`); inserting 3 into 1, 2, 4, 5 gives 1..<6
  (`insert_joins_ranges`); inserting 3..<10 or 5...6 into `S` gives 1..<10, 13..<14
  (`insert_range_overlapping`, `insert_generic_bridges_gap`); removing 3..<6 from 0..<10
  gives 0..<3, 6..<10 and removing 3...6 gives 0..<3, 7..<10 (`remove_range_splits`,
  `remove_closed_splits`); the union of 1..<4 and 4..<8 is 1..<8
  (`union_adjacent_ranges_merge`); the symmetric difference of 0..<10 and 5..<15 is 0..<5,
  10..<15 (`symmetric_difference_ranges`); `S` after inserting 5..<7 and removing 2 is 1..<2,
  3..<10, 13..<14 (`range_view_after_mutation`).
- That holds for non-negative members. With a negative bound, `insert(_:)` and
  `insert(integersIn:)` can leave ranges that overlap or are out of order: see "Negative
  locations and lengths".
- `rangeView(of:)` clips the ranges the given range cuts: on `S`, 2..<9 and 2...8 give 2..<5,
  7..<9 (`range_view_of_basic`, `range_view_of_generic_closed`); `...2` gives 1..<3 and `..<8`
  gives 1..<5, 7..<8 (`range_view_of_generic_partial_through`); 6..<14, whose lower bound is
  in a gap, gives 7..<10, 13..<14 (`range_view_of_lower_bound_in_gap`); 0..<100 gives the
  three ranges (`range_view_of_whole`). `S.rangeView(of: 0..<5)` equals the plain view of the
  set 1..<5 (`range_view_of_front_equals_part_set`): a view of a part is the view of the
  members inside the range.
- `rangeView(of:)` has no range for 3..<3, for the gap 5..<7, and for 0..<10 on the empty set
  (`range_view_of_empty`).
- The indexes of a range view start at 0: `S.rangeView` has `startIndex` 0 and `endIndex` 3
  (`range_view_indexes`); `S.rangeView(of: 7..<14)` has 0 and 2 (`range_view_of_indexes`), and
  its element at `startIndex` is 7..<10 (`range_view_of_later_first_element`). A slice of a
  view keeps the view's indexes (`range_view_slice_keeps_indexes`).
- A range view taken before a mutation keeps the old ranges (`range_view_snapshot`), and so
  does an iterator: one made of 1, 2, 3, 6 before removing 1..<3 still gives 1, 2, 3, 6
  (`iterator_before_remove`).
- Range views are equal by contents: the views of a set and its copy are equal and those of
  `S` and of 1, 2 are not (`range_view_equatable`); the views of two equal sets built in
  different ways are equal (`range_view_equal_separately_built`); `S.rangeView(of: 0..<100)`
  equals `S.rangeView` (`range_view_of_whole_equals_plain`).

Shifting
- A positive amount adds it to every member at or after the start: 1, 2, 3, 7 with start 2 by
  3 gives 1, 5, 6, 10 (`shift_right_basic`); `S` with start 0 by 10 gives every member plus
  10 (`shift_right_from_zero`); `S` with start 5 (in a gap) by 2 gives 1, 2, 3, 4, 9, 10, 11,
  15 (`shift_right_start_in_gap`).
- A negative amount subtracts from every member at or after the start, and the members in the
  stretch of that length just below the start are gone: 1, 2, 3, 7, 8 with start 7 by -2
  gives 1, 2, 3, 5, 6 (`shift_left_basic`); 0, 1, 2, 3, 6, 7 with start 3 by -2 gives 0, 1, 4,
  5 (`shift_left_overwrites_members`); 1, 2, 5, 6 with start 5 by -2 is the one range 1..<5
  (`shift_left_joins_ranges`); 1..<10 with start 5 by -2 is 1 through 7
  (`shift_left_inside_range`).
- No change: an amount of 0 (`shift_zero_delta`), a start of 20 on `S` with 5 or -5
  (`shift_start_past_last`), the empty set (`shift_empty_set`).

Other
- Equal sets built from a range and from a literal have equal `hashValue` within a process and
  are one element of a `Set` and one key of a dictionary (`hashable_equal_sets`,
  `hashable_dictionary_key`).

The ordinary cases of the documented behavior (counting, ends, set algebra, iteration, index
movement, the `SetAlgebra` and `Collection` defaults used as interaction cases) are recorded by
the remaining goldens of the directory; they agree with "Documented behavior" and add nothing
to it. The answers for negative locations are under "Negative locations and lengths".

## Not probed

A probe that ends the process gets no golden (PROMPT.md §7.2), so these stay open; the
implementation may do whatever the documentation permits (PROMPT.md §3):

- A negative integer or `Int.max` given to any member ([IS] calls it an error).
- `index(after:)` at `endIndex`, `index(before:)` at `startIndex`, and a subscript with
  `endIndex` or with an index of another set.
- A `RangeView` subscript outside `startIndex..<endIndex`.
- `shift(startingAt:by:)` with a negative amount larger than the start, which would move
  members below zero.

The implementation takes, for these, the behavior that assumes the least: it does not trap on
any of them. A negative integer is held and moved by plain integer arithmetic, as any other
(a probe giving `insert(-1)`, `contains(-1)`, or a shift below zero would settle it, if the
oracle's process survived it); an index is used as the integer and range it carries, and a
subscript of a `RangeView` traps as an array does. A decoded range whose `length` is negative
or whose end overflows ends the process (see "Ended the process"). A negative location given to
`insert(integersIn:)`, decoded or not, follows the observed rule of the part below, and so does
`formUnion(_:)`, which inserts the ranges of one set into the other; `insert(_:)`,
`update(with:)` and `shift(startingAt:by:)` do not pass through its 64-bit word: `insert(-1)`
holds -1 (`insert_single_negative_one`); where the range goes in the list and what
`contains(_:)` answers follow the rule of the part below. `update(with:)` and
`shift(startingAt:by:)` with negative values have no golden.

### Negative locations and lengths

Source of the path: [OvI], the overlay as of Swift 5.4, which the oracle's runtime may no longer
ship. There `init(from:)` makes an empty set and, for each decoded object in order, calls
`insert(integersIn: location..<(location + length))`; the `Range` form of `insert(integersIn:)`
hands the class `NSMutableIndexSet` a range made of the lower bound and the difference of the
bounds; the generic form first resolves its argument against `0..<Int.max`; the range view reads
each range back from the class by its position. So, if the oracle still runs that path, a decode
and an `insert(integersIn:)` of the same range give the same set. The class itself stores the
range (-2, 3) as -2 through 0 (`c3_range_negative_location` of `Foundation/NSIndexSet`), which
the IndexSet datum 63..<64 does not match; whether the difference lies in storing or in reading
the ranges back is what the records below must show. Nothing on [IS] or its member pages speaks
to any of this beyond calling a negative integer an error.

Unspecified: confirm with a probe. Every probe below is one input alone (one may end the
process, and a probe that does gets no golden, PROMPT.md §7.2), and records, after the call:
for a decode the `DecodingError` kind or "none" as `codable_decode_negative_location` does;
the ranges of `rangeView` as `[lowerBound, upperBound]`; `count`; `first` and `last`;
`contains` of -1, 0, 1, 62 and 63; and the members by iteration when `count` is at most 256,
otherwise `nil`, so the cost stays bounded. Recording `count`, `contains` and iteration next to
`rangeView` tells a set that holds -1 but reads its range back as 63..<64 apart from a set that
holds 63.

Decodes, each a JSON object of one `indexes` array (names proposed for the public probes):
- location -1 with length 1, 2, 64 and 65: `codable_decode_negative_location_length_1`,
  `_length_2`, `_length_64`, `_length_65` (length 3 is the existing golden);
- location -1 with length 0: `codable_decode_negative_location_length_0`;
- location -2 and -64, each with length 1: `codable_decode_location_minus_2`,
  `codable_decode_location_minus_64`;
- the ranges (10, 2) then (-1, 3) in that order, and (-1, 3) then (10, 2):
  `codable_decode_negative_location_after_member`, `codable_decode_negative_location_before_member`.

`insert(integersIn:)` into an empty `IndexSet()` unless said otherwise:
- the `Range` form with -1..<0, -1..<1, -1..<2, -1..<63, -1..<64:
  `insert_range_negative_location_length_1`, `_length_2`, `_length_3`, `_length_64`, `_length_65`;
- -2..<-1 and -64..<-63: `insert_range_location_minus_2`, `insert_range_location_minus_64`;
- -1..<2 into the set 10..<12: `insert_range_negative_location_into_member`;
- the generic form with the `ClosedRange` -1...1: `insert_generic_negative_closed`.

The holdout twins of these probes use other negative locations and lengths in the same shapes;
they are not named here (PROMPT.md §7.4).

The answers the probes tell apart:
- (a) Plain arithmetic: location -1 length L holds -1 through L - 2. Contradicted for L = 3 by
  the existing golden, unless only the read-back differs (then `contains(-1)` is true and
  `count` is 3).
- (b) Wrap within a 64-bit word: a negative location n is held at n + 64 and the range is cut at
  64, so (-1, L) is 63..<64 for every L >= 1, (-2, 1) is 62..<63, (-64, 1) is 0..<1; lengths 64
  and 65 then tell whether the part at and above 0 is dropped or kept.
- (c) Wrap of the whole range: -1..<(L - 1) is held as 63..<64 followed by 0..<(L - 1) or some
  other placing of the non-negative part; `contains(0)` and `count` tell it from (b).
- (d) The answer depends on what the set already holds: the two probes with 10..<12 and the
  order of the decoded objects tell it.
- (e) The decode and `insert(integersIn:)` differ: the two families above, each point of one
  against the same point of the other.
- (f) The process ends for some of the inputs: those probes have no golden, and the inputs that
  did and did not end it bound the precondition ("Ended the process").

What the oracle run of 2026-12-08 recorded:
- Location -1: every probe with a length from 1 on records the one range 63..<64, `count` 1,
  `first` and `last` 63, `contains` true for 63 alone of -1, 0, 1, 62, 63, and the members [63]:
  the decodes `codable_decode_negative_location_length_1`, `_length_2`, `_length_64`,
  `_length_65` (and `codable_decode_negative_location`, length 3), and `insert(integersIn:)`
  with -1..<0, -1..<1, -1..<2, -1..<63, -1..<64 (`insert_range_negative_location_length_1` to
  `_length_65`) and with -1...1 (`insert_generic_negative_closed`). So the set really holds 63,
  not -1 read back as 63, and the length does not change it: (a) and (c) do not hold, and the
  part at and above 0 is dropped.
- Location -1 with length 0 decodes, with no error, to the empty set
  (`codable_decode_negative_location_length_0`).
- With 10..<12 in the set: 10, 11, 63, ranges 10..<12 and 63..<64, whether the negative object
  is decoded after or before (10, 2) (`codable_decode_negative_location_after_member`,
  `codable_decode_negative_location_before_member`) or -1..<2 is inserted into the set
  (`insert_range_negative_location_into_member`). So (d) does not hold, and the decode and
  `insert(integersIn:)` agree at every point both have (not (e)).
- Locations -2 and -64 with length 1: the four probes `codable_decode_location_minus_2`,
  `codable_decode_location_minus_64`, `insert_range_location_minus_2`,
  `insert_range_location_minus_64` have no golden, which is how the run shows that the process
  ended ((f); "Ended the process"). This contradicts (b), which would give 62..<63 and 0..<1.

What the oracle run of the second item of 2026-12-08 recorded:
- -1..<65 into the empty set (`insert_range_negative_location_length_66`): the one range
  -1..<65, `count` 66, `first` -1, `last` 64, and `contains` false for every one of -1, 0, 1,
  62, 63, 64. -1..<(Int.max - 1) (`insert_range_negative_location_length_int_max`): the one
  range -1..<(Int.max - 1), `count` `Int.max`, `first` -1, `last` `Int.max - 2`, `contains`
  false for all six. So a range from -1 that ends past 64 is held as given, not as 63, and
  `contains` does not answer from the range alone.
- -2..<1 into the empty set (`insert_range_location_minus_2_length_3`) does not end the process:
  the one range 62..<64, `count` 2, `first` 62, `last` 63, `contains` true for 62 and 63 alone.
- `insert(-1)` into the empty set (`insert_single_negative_one`): the one range -1..<0, `count`
  1, `first` and `last` -1, `contains(-1)` true and false for 0, 1, 62, 63, 64.
- `formUnion(IndexSet(integer: -1))` into `IndexSet(integer: 5)`
  (`form_union_set_holding_negative_one`): the ranges 5..<6 then -1..<0, in that order; `count`
  2, `first` 5, `last` -1; `contains` true for -1 alone of the six.

What the oracle run of the third item of 2026-12-08 recorded (each probe records the ranges,
`count`, `first`, `last`, `contains` of -70, -2, -1, 0, 1, 2, 5, 10, 62, 63, 64, 65, 100 and
some more named here, and the members):
- -2..<0 (`insert_range_location_minus_2_end_0`): 62..<64, `count` 2, `contains` true for 62
  and 63 alone. -2..<63 (`insert_range_location_minus_2_end_63`): 62..<63, `count` 1.
- -65..<2 (`insert_range_location_minus_65_length_67`): 63..<64. -100..<50
  (`insert_range_location_minus_100_length_150`): 28..<50, `count` 22, `contains(49)` true and
  `contains(50)` false. -70..<64 (`insert_range_location_minus_70_end_64`): 58..<64.
- -2..<70 and -2..<1000 (`insert_range_location_minus_2_end_70`,
  `insert_range_location_minus_2_end_1000`): the one range as given, `count` 72 and 1002, and
  `contains` false for every integer asked, 69, 70, 999 and 1000 among them.
- -2..<3 into `IndexSet(integer: 5)` (`insert_range_location_minus_2_into_set_holding_5`): the
  ranges 5..<6 then 62..<64, `count` 3, `contains` true for 5, 62, 63. -2..<3 into
  `IndexSet(integersIn: 100..<103)` (`insert_range_location_minus_2_into_set_above_64`): the
  ranges -2..<3 then 100..<103, `count` 8, `first` -2, `last` 102, members -2 through 2 then 100
  through 102, and `contains` false for every integer asked, 100 to 103 among them.
- `formUnion(IndexSet(integer: -1))` into `IndexSet(integer: 5)`
  (`form_union_set_holding_negative_one_members`): members [5, -1], `contains` true for -1 and 5
  alone; its JSON encoding (`codable_encode_set_holding_negative_one_and_5`) lists the objects
  (5, 1) then (-1, 1).
- `insert(-1)` into `[5, 100]` (`insert_single_negative_one_into_set_holding_5_and_100`): the
  ranges 5..<6, -1..<0, 100..<101 in that order, members [5, -1, 100], `last` 100, `contains`
  true for -1 and 5 and false for 99 and 100.
- -1..<65 (`insert_range_negative_location_length_66_members`): `contains` false also for 30
  and 40. -1..<(Int.max - 1) (`insert_range_negative_location_length_int_max_interior`):
  `contains` false also for 1000, 2^40, `Int.max - 2`, `Int.max - 3`.
- `insert(-1)` into -1..<65 (`insert_negative_one_into_range_from_negative_one`): the ranges
  -1..<0 then -1..<65, `count` 67, members -1, -1, 0 through 64, `contains` true for -1 alone.
  `remove(-1)` from -1..<65 (`remove_negative_one_from_range_from_negative_one`) changes nothing.

The rule observed, which the implementation follows with no branch for any single input. The
set is a list of ranges; the range view, iteration, `first` (the first range's lower bound),
`last` (the last range's last integer), `count` (the sum of the lengths), the mirror and the
encoding read it in its order, overlapping entries included.
- `insert(integersIn:)` (the `Range` form, which the generic form and the decode reach): a range
  whose length (upper bound less lower bound) does not fit in `Int` ends the process, as the
  subtraction of [OvI]'s range conversion traps. For a non-empty range: one that ends below 0
  ends the process. The length is otherwise taken in full: (Int.min + 1)..<0 into the empty set
  is 1..<64, `count` 63 (`insert_range_int_min_plus_1_to_0`). One that ends at 64 or below, given
  to a set whose ranges all lie in 0..<64 (the empty set too), adds the run of one 64-bit word
  that starts at the lower bound modulo 64 (the remainder in 0...63), holds ((length - 1)
  modulo 64) + 1 integers, and is cut at 64; for a range inside 0...64 that is the range itself.
  Any other range is placed as given. An empty range changes nothing.
- Placing a range (that run, a range given as is, or the one integer of `insert(_:)`) into the
  list: a binary search over the list for the first range whose upper bound, read as unsigned,
  is not below the new lower bound, settling on the last range when none is; the new range goes
  before the range found if its upper bound, read as unsigned and taken modulo 2^64, is below
  that range's lower bound, after it if its lower bound is above that range's upper bound, and
  otherwise merges with it and the ranges after it that it reaches, all read as unsigned. So
  -1..<0 goes before -1..<65 without merging, between 5 and 100, and -2..<3 before 100..<103.
- `contains(_:)` is a binary search of the list in its order, each range read as its first and
  last integer taken as unsigned; this is why -1..<65 and the set holding -2..<3 then 100..<103
  contain nothing, and the set 5, -1, 100 does not contain 100.
- `union(_:)` copies the set of more ranges, the argument when both have as many, and inserts
  each range of the other into the copy by `insert(integersIn:)`; `formUnion(_:)` assigns that
  union ([OvI]). So `IndexSet(integer: 5)` with -1 is 5..<6 then -1..<0 (5..<6 placed into the
  set -1..<0, `form_union_set_holding_negative_one`), and `IndexSet([5, 100])` with -1 is
  5..<6, -1..<0, 100..<101, equal with an equal hash to `[5, 100]` after `insert(-1)`
  (`equatable_insert_negative_one_against_union`).
- `==` and `hash(into:)`: see "Equality and hash of sets holding a negative integer".
- The four integer searches use the search of `contains(_:)` over the list as held: a range
  that holds the integer answers it; otherwise `integerGreaterThanOrEqualTo` answers the lower
  bound of the range where the search's lower end stopped and `integerLessThanOrEqualTo` the
  last integer of the range where its upper end stopped, `nil` past either end.
  `integerGreaterThan(n)` is `integerGreaterThanOrEqualTo(n + 1)`, but `nil` when `n` read as
  unsigned is `NSNotFound - 1` or more (no index lies above it), which every negative `n` is;
  `integerLessThan(n)` is `integerLessThanOrEqualTo(n - 1)`, but `nil` for `n` 0. On -1..<0
  then -1..<65 (`integer_greater_than_after_overlapping_insert`): `integerGreaterThan` of -2
  and -1 `nil` and of 0, 63, 64, 65 -1; `integerGreaterThanOrEqualTo` -1 for -2, -1, 0, 64, 65;
  `integerLessThan` `nil` for -1, 0, 1, 65; `integerLessThanOrEqualTo` -1 for -1 and `nil` for
  -2, 0, 64, 65.
- Every other member that computes a new set (`intersection`, `symmetricDifference`, `remove`,
  `shift`, the filters, `rangeView(of:)`) works on the members as plain integers and holds the
  result as its maximal ranges in the order of their lower bounds read as unsigned.
  `count(in:)`, `contains(integersIn:)` and `intersects(integersIn:)` read the same maximal
  ranges.

What the oracle run of the fourth item of 2026-12-08 recorded, for the probes of the choices
the earlier runs left open (each records what the third run's probes record):
- `insert(-1)` twice into the empty set (`insert_negative_one_twice`): the ranges -1..<0 then
  -1..<0, `count` 2, members -1, -1, `contains` true for -1 alone: the second goes before the
  first, as the placing rule gives.
- -2..<0 into `IndexSet(integersIn: 60..<70)` (`insert_range_minus_2_to_0_into_set_60_to_70`):
  the ranges -2..<0 then 60..<70 as given, not the word run, `count` 12, `contains` true for -2
  and -1 alone.
- -2..<70 into `IndexSet(integer: 5)` (`insert_range_minus_2_end_70_into_set_holding_5`) and
  -4..<80 into 5..<9 (`insert_range_minus_4_end_80_into_set_5_to_9`): the member's range, then
  the new range as given, overlapping it; `contains` true for 5 alone of the integers asked.
- The decodes of (-2, 100) (`codable_decode_negative_location_end_past_64`) and of (5, 1) then
  (-3, 80) (`codable_decode_negative_location_end_past_64_after_member`): no error, the ranges
  -2..<98, and 5..<6 then -3..<77, as `insert(integersIn:)` places them.
- `insert_range_int_min_plus_1_to_0`, `equatable_insert_negative_one_against_union` and
  `integer_greater_than_after_overlapping_insert`: see the rule above.
- Six probes have no golden (see "Ended the process").

Not probed: the bridged `NSIndexSet` of such a set. What ends the process in the five cases of
the fourth run of 2026-12-08 and the four of the run of 2026-12-11 under "Ended the process"
that no precondition bounds. These inputs, each alone, would settle it: `insert(-1)` then
`insert(integersIn: -1..<65)`, recording only `rangeView`, only `count` or only the members,
with no third call; `insert(-1)` then `insert(100)`, and `insert(-5)` then `insert(5)`, which
tell the negative integer from the positive one; 1..<4, 2..<3 and 10..<20 inserted into the set
holding -1 (5..<6 is known not to end it); and `remove(integersIn:)` and
`shift(startingAt:by:)` on a set of one negative range. The integer searches with a negative argument on a set of
non-negative members (`integerLessThan(-5)` and `integerGreaterThanOrEqualTo(-5)` on `S`), and
`integerGreaterThan(Int.max - 1)`, which the rule above answers by the unsigned search, have no
golden. `remove(integersIn: Int.min..<1)`, whose length [OvI] would also trap on, has none.

The key order of the encoded form without `.sortedKeys` stays open: the oracle's three runs of
`codable_json_key_order` did not agree (`quarantine.txt`), so the same probe on the same build
gave more than one order and no single order is the oracle's answer. A probe of the order alone
cannot be made deterministic, so `codable_json_unsorted_contents` records instead what does not
depend on it: the keys and values of each object of the form without `.sortedKeys`, each
object's keys sorted after decoding, and the form's length in bytes (which also shows whether
it has whitespace). The implementation writes `location` before `length`, one of the orders
the documentation permits.

### Equality and hash of sets holding a negative integer

What the second oracle run of 2026-12-11 recorded. Each probe gives the same answer in both
operand orders, and `!=` is its negation; "by insert" is `insert(-1)` into the members, "by union"
the members' `union(_:)` with `IndexSet(integer: -1)`:

| Public probe (`equatable_negative_one_*`) | Ranges of one set | Ranges of the other | `==` | equal hashes |
|---|---|---|---|---|
| `insert_against_union_into_empty` | -1..<0 | -1..<0 | true | true |
| `insert_against_union_with_10` | -1..<0, 10..<11 (by insert) | 10..<11, -1..<0 (by union) | false | true |
| `union_against_insert_swapped` | 4..<5, -1..<0 (by union) | -1..<0, 4..<5 (by insert) | false | true |
| `insert_against_union_with_1_to_3` | -1..<0, 1..<4 (by insert) | 1..<4, -1..<0 (by union) | false | false |
| `insert_against_union_with_3_and_20` | 3..<4, -1..<0, 20..<21 (by insert) | 3..<4, 20..<21, 63..<64 (by union) | true | false |
| `insert_against_same_without_it` | 7..<8, -1..<0, 50..<51 | 7..<8, 50..<51 | false | false |
| `insert_against_other_member_same_count` | 7..<8, -1..<0, 50..<51 | 7..<8, 50..<51, 62..<63 | false | false |

`equatable_insert_negative_one_against_union`, whose two lists are the same, is true with equal
hashes. The fifth row contradicts the documentation twice: sets that `rangeView` and iteration
show with different members (-1 against 63) are equal, and equal values have unequal hashes.

The rule the implementation follows, which gives every row:
- `==`: lists that are the same range by range are equal. Otherwise, when at least one list lies
  in 0..<64 and no range of either ends past 64, the sets are equal if both hold as many integers
  and fill the same bits of a 64-bit word, each range standing for the run `insert(integersIn:)`
  adds for it (so -1 for 63). All others are unequal; two lists that both leave 0..<64 are
  compared range by range alone (the second to fourth rows).
- `hash(into:)`: made of `count` and of `first` and `last` with no regard to which is which. The
  second and third rows show that the order of the two ends does not count; the fourth, where the
  same ranges have other ends, that the hash is not made of the ranges without their order.

Not probed, and what the rule gives there: `==` of `insert(-5)` into [9, 30] against [9, 30, 59]
(true, as the one observed pair generalizes); `insert(-1)` into [9, 63] against [9, 63], whose
words are the same and counts are not (false, the answer of the documentation); `IndexSet(integer:
-1)` against `IndexSet(integer: 63)` (true). Whether sets of non-negative members with the same
count, first and last and other members between, such as [1, 2, 4] and [1, 3, 4], have equal
hashes (they do here, which `Hashable` permits). The bridged `NSIndexSet` of such a set compares and
hashes its ranges alone, as the class does for any set.

## Ended the process

Source: the oracle run of 2026-12-07 of this area. It wrote no golden for the two public probes
below, while it wrote one for `codable_decode_negative_location`, which shares their prefix; a
probe that ends the process gets no golden (PROMPT.md §7.2). Neither range can be formed as a
`Range<Int>`, which every range member of [IS] takes.

- `codable_decode_negative_length` (location 1, length -1). Precondition: the decoded `length`
  is not negative, so that `location..<(location + length)` is a range.
- `codable_decode_overflowing_end` (location `Int.max - 1`, length 4). Precondition:
  `location + length` does not overflow `Int`.

The implementation traps on exactly these two preconditions, through the range formation and
the checked addition, and throws no `DecodingError` for them.

Source: the oracle run of 2026-12-08 of this area, which wrote goldens for the fourteen other
probes of "Negative locations and lengths" and none for these four, each one input alone:

- `codable_decode_location_minus_2` (location -2, length 1), `codable_decode_location_minus_64`
  (location -64, length 1), `insert_range_location_minus_2` (-2..<-1),
  `insert_range_location_minus_64` (-64..<-63). Precondition: a non-empty range given to
  `insert(integersIn:)`, or decoded, ends at 0 or above. Bounded by the probes of location -1
  with lengths 0 to 65 and by -2..<1 (`insert_range_location_minus_2_length_3`, a golden of the
  later run), and by -2..<0 (`insert_range_location_minus_2_end_0`) and the ranges from -65,
  -70 and -100 ending at 2, 64 and 50, goldens of the third run of 2026-12-08, and by -64..<0
  (`insert_range_location_minus_64_end_0`, `codable_decode_location_minus_64_end_0`, goldens of
  the run of 2026-12-11), which did not end it.

The probes one step short (location -1, lengths 0 to 65) and the nearest other input (-2 with
length 3) are public; what replaces the four is under "Corrections of the probes that end the
process".

The implementation traps on that precondition in `insert(integersIn:)`, with a message that
names the member, and the decode reaches it through that call; it throws no `DecodingError`.

Source: the oracle run of the fourth item of 2026-12-08, which wrote no golden for these six
public probes (each one input alone) while it wrote one for every other probe of that item:

- `insert_range_int_min_to_64` (`Int.min..<64` into the empty set). Precondition: the length of
  a range given to `insert(integersIn:)` fits in `Int`; [OvI] forms the length by a subtraction
  that traps. Bounded by `insert_range_int_min_plus_1_to_0` and
  `insert_range_length_int_max_end_64`, whose length is `Int.max`. The implementation traps on it with a message that names the member.
- `insert_range_0_3_into_set_holding_negative_one` (0..<3 into the set holding -1),
  `insert_range_minus_2_to_64_into_set_holding_negative_five` (-2..<64 into the set of
  `insert(-5)` then `insert(100)`), `form_union_after_overlapping_insert` (3 into -1..<0 then
  -1..<65), `remove_range_after_overlapping_insert` (10..<20 removed from that set) and
  `shift_after_overlapping_insert` (that set shifted from 5 by 2). No precondition stated by a
  source bounds these: `formUnion` of `IndexSet(integer: 5)` and -1, which inserts 5..<6 into the
  set holding -1, and `insert(-1)` into -1..<65 did not end the process. Any rule drawn from
  these five inputs alone would be sized to them, so the implementation does not trap on them
  and gives what the rule above computes; they are under "Not probed". What the goldens do bound
  is the step: the state of the last three is built and searched without ending the process
  (`integer_greater_than_after_overlapping_insert`), and a set of the same two ranges, built in
  the other order, is also read whole (`insert_negative_one_into_range_from_negative_one`). So
  the last call of each, or the reading of what that call made, ended it.

### Corrections of the probes that end the process

A probe that ends the process on the simulator is an error of the probe (PROMPT.md §7.2 item 5),
so none of the twelve above stays in the tree: each is discarded, its input and precondition
staying recorded in this section, and the probe beside it in the table asks the nearest input
that the recorded goldens give reason to think the process survives. The names are proposals;
no name of a discarded probe is used again for another input.

| Discarded probe | Public probe that replaces it |
|---|---|
| `codable_decode_negative_length` | `codable_decode_length_0`: decode of (1, 0), the smallest length that forms a range |
| `codable_decode_overflowing_end` | `codable_decode_end_at_int_max`: decode of (`Int.max - 1`, 1), whose end is `Int.max`, the largest sum that does not overflow |
| `codable_decode_location_minus_2` | `codable_decode_location_minus_2_end_0`: decode of (-2, 2), the shortest range from -2 that does not end below 0 |
| `codable_decode_location_minus_64` | `codable_decode_location_minus_64_end_0`: decode of (-64, 64), the same for -64 |
| `insert_range_location_minus_2` | none needed: `insert_range_location_minus_2_end_0` has its golden |
| `insert_range_location_minus_64` | `insert_range_location_minus_64_end_0`: -64..<0 into the empty set |
| `insert_range_int_min_to_64` | `insert_range_length_int_max_end_64`: (`Int.min` + 65)..<64 into the empty set, the longest range ending at 64 whose length fits in `Int` |
| `insert_range_0_3_into_set_holding_negative_one` | `insert_range_5_6_into_set_holding_negative_one`: `insert(-1)`, then `insert(integersIn: 5..<6)` |
| `insert_range_minus_2_to_64_into_set_holding_negative_five` | `insert_negative_five_then_100`: `insert(-5)`, then `insert(100)`, without the third call |
| `form_union_after_overlapping_insert` | `form_union_empty_after_overlapping_insert`: `insert(-1)`, `insert(integersIn: -1..<65)`, then `formUnion(IndexSet())` |
| `remove_range_after_overlapping_insert` | `remove_empty_range_after_overlapping_insert`: the same set, then `remove(integersIn: 10..<10)` |
| `shift_after_overlapping_insert` | `shift_by_0_after_overlapping_insert`: the same set, then `shift(startingAt: 5, by: 0)` |

What the oracle run of 2026-12-11 recorded for the replacements. Every one of the seven goldens
agrees with "The rule observed", which the implementation already followed:
- `codable_decode_length_0`: no error and the empty set, as (-1, 0) gives.
- `codable_decode_end_at_int_max`: no error and the one range (`Int.max - 1`)..<`Int.max`,
  `count` 1.
- `codable_decode_location_minus_2_end_0`: no error and 62..<64, as `insert(integersIn:)` gives
  for the same range (`insert_range_location_minus_2_end_0`).
- `codable_decode_location_minus_64_end_0` and `insert_range_location_minus_64_end_0`: both
  0..<64, `count` 64, the decode with no error.
- `insert_range_length_int_max_end_64`: 1..<64, `count` 63.
- `insert_range_5_6_into_set_holding_negative_one`: the ranges 5..<6 then -1..<0, members
  [5, -1], `contains` true for -1 and 5 alone of the integers asked, as
  `form_union_set_holding_negative_one_members` records for `formUnion(_:)`.

The same run wrote no golden for the other four replacements, and the quarantine list names none
of them, so each crashed or timed out in it (PROMPT.md §7.2), which this memo reads as ending
the process, as for the probes they replaced:
- `insert_negative_five_then_100`: `insert(-5)`, then `insert(100)`. Nearest goldens:
  `insert_range_5_6_into_set_holding_negative_one`, also a range above a set of one negative
  integer, and `insert_single_negative_one_into_set_holding_5_and_100`, a set that holds -1 and
  100 but was built in another order. So the third call of the probe it replaces is not needed
  to end the process.
- `form_union_empty_after_overlapping_insert`, `remove_empty_range_after_overlapping_insert` and
  `shift_by_0_after_overlapping_insert`: `insert(-1)`, `insert(integersIn: -1..<65)`, then a call
  that asks for no change. Nearest goldens: `integer_greater_than_after_overlapping_insert`,
  which builds the same set and only searches it, and
  `insert_negative_one_into_range_from_negative_one`, which reads whole a set of the same two
  ranges built in the other order. All six probes of this set that read its ranges or members
  after a third call ended the process, whatever the call asked for; no probe reads them with
  no third call, so whether the call or the reading ends it stays open ("Not probed").

These four inputs state no precondition either: the implementation does not trap on them and
gives what the rule computes (100..<101 then -5..<-4; and, for the three calls that ask for no
change, the set as it was, -1..<0 then -1..<65 with `count` 67).

A replacement that itself ends the process is an answer too: its input is added to the list
above with the golden nearest to it, and the probe is discarded in the same way with no further
replacement, so that no probe without a golden is left. `codable_json_key_order` is none of
these: its process did not end, the quarantine list holds it, and it stays. The holdout probes
of the area without a golden are corrected by the same rule, with inputs of their own; the
account of them is written under the protected paths only.

## Probes

436 probes: 350 public and 86 holdout (19.7%).

- Every symbol has one compile probe, `compile_*` (PROMPT.md §7.5 item 2); `api-docs` names it
  under `compileProbe`. A compile probe binds the member to a closure or a local generic
  function of the documented type and records one value, because a probe that records nothing
  stops the run. The generic members are called from a function that is itself generic over
  `RangeExpression` with `Bound == Int`, which only a declaration with the documented
  constraint accepts. The conformances of each type and the requirement members share one
  compile probe, except `RangeView: Equatable`, which has its own. `IndexSet` has a second
  one, `compile_conformances_IndexSet_unbridged`, which asks for every conformance but
  `ReferenceConvertible`, so that the target can show those build while the class
  `NSIndexSet` was missing; `compile_conformances_IndexSet` asks for all of them. No compile probe binds
  `ReferenceType` to `NSIndexSet` (`Foundation/NSIndexSet` has `k7_referencetype`). All 67 compile probes are public, since `api-docs`
  names them.
- What the compile probes cannot show, since both are invisible to a source that must build
  on the Mac and on Linux alike: a call with a `Range<Int>` also type-checks against the
  generic `RangeExpression` overload, so the seven probes of the `Range<Int>` forms that
  have a generic twin (`init(integersIn:)`, `count(in:)`, `contains(integersIn:)`,
  `intersects(integersIn:)`, `indexRange(in:)`, `rangeView(of:)`, `insert(integersIn:)`) confirm that such a call builds, not that the non-generic declaration
  exists apart from the generic one; and a discarded result is a warning, not an error, so
  `compile_insert`, `compile_remove`, and `compile_update_with` do not verify
  `@discardableResult`. Both facts rest on the declarations of the cited pages alone.
- Some compile probes call the member at run time (the three above, `compile_type_IndexSet`,
  and the eight generic ones) while the rest only bind a closure. Once declarations with
  `nashiUnimplemented` bodies exist, the first group traps until the member is implemented and
  the second passes on the declaration alone.
- Probes written before the review of cycle 11 that record several cases under one name
  (`contains_edges`, `index_range_generic_partial_up_to`, `shift_start_past_last`,
  `range_view_of_empty`, `count_in_range_no_overlap`, the `integer_*_none` probes, and others)
  are kept as they are: a probe is removed only under the quarantine rules (PROMPT.md §2.3
  item 3). Their goldens name each case by its record key.
- Every symbol has at least three behavior probes: a normal case, a boundary (the empty set,
  an empty range, the edge of a run, a gap, zero, the largest value), and an interaction with
  another member. The nested type `Index`, the two aliases, and the structs themselves are
  covered through the members that produce and consume them.
- The holdout is every fourth behavior probe in the order of the members, so each group of
  members has probes in both sets. The probes added for the open points above follow the same split:
  each behavior a new holdout probe observes has a new public probe with other inputs.
- The probes of "Negative locations and lengths" (under "Not probed") were added in the item of
  2026-12-08 with their holdout twins; the counts above include them and the probes of the
  review answer (fifteen public, twelve holdout), whose holdout probes cover the list-placing
  rule, the unsigned search of `contains(_:)`, the out-of-order `formUnion`, the encoding order,
  `insert(-1)` and the into-a-set cases with other inputs than the public ones.
- Sets are recorded as the array of their members and range views as arrays of
  `[lowerBound, upperBound]`. No probe depends on the locale, the time zone, the clock, or the
  file system. The JSON encoding probes set `.sortedKeys`.

Against the toolchain's Foundation on Linux (`make conform FILTER=Foundation/IndexSet` as the
area is listed today), 276 of the 291 public probes with goldens match them; the other fifteen
(`docs/known-gaps.md`, "Foundation (baseline areas, before M4)") are part of the item's goal on
the target:

- `compile_init_integersIn_rangeSet`, `init_rangeset_basic`, `init_rangeset_negative`,
  `init_rangeset_range_view`, `init_rangeset_empty_ranges`, `init_rangeset_reaching_max`: the
  toolchain's `IndexSet` has no `RangeSet` initializer.
- `range_view_of_empty`, `range_view_of_front_equals_part_set`,
  `range_view_of_generic_partial_from`, `range_view_of_indexes`,
  `range_view_of_lower_bound_in_gap`, `range_view_of_whole`,
  `range_view_of_whole_equals_plain`, `filtered_in_range_gap`: the oracle recorded values for
  each (see "Oracle answers": `rangeView(of:)` with a bound in a gap or past the last member,
  and a filter over a gap), so the difference is on the toolchain's side.
- `codable_decode_negative_location`: see "Negative locations and lengths" under "Not probed".

Built for the target (the area listed in `TARGET_AREAS.txt`, `make conform
FILTER=Foundation/IndexSet` on the item branch of `Foundation/NSIndexSet`, 2026-12-08), 290 of
the 294 public probes pass: every one `conformance/PASSING.txt` lists, `compile_conformances_IndexSet`
among them. Of the four others, `codable_decode_negative_location` fails (see "Not probed"; not
listed), `codable_decode_negative_length` and `codable_decode_overflowing_end` have no golden, and
`codable_json_key_order` is quarantined.

Built for the target on the item branch of this area after the oracle run of 2026-12-08 (`make
conform FILTER=Foundation/IndexSet`, 2026-12-08): 305 of the 312 public probes pass,
`codable_decode_negative_location` and the thirteen other probes of "Negative locations and
lengths" with goldens among them; six have no golden (`codable_decode_negative_length`,
`codable_decode_overflowing_end` and the four of "Ended the process" of that run) and
`codable_json_key_order` is quarantined.

With the sixteen goldens of the third run of 2026-12-08 and the rule above (`make conform
FILTER=Foundation/IndexSet`, 2026-12-08): 326 of the 333 public probes pass, every one with a
golden but the quarantined `codable_json_key_order`; six have no golden (the two of the run of
2026-12-07 and the four of "Ended the process" of the first run of 2026-12-08).

With the goldens of the fourth run of 2026-12-08 (`make conform FILTER=Foundation/IndexSet`,
2026-12-08): 335 of the 348 public probes pass, every one with a golden but the quarantined
`codable_json_key_order`; twelve have no golden (the six above and the six of "Ended the
process" of the fourth run).

With the goldens of the oracle run of 2026-12-11: 342 of the 347 public probes had a golden. The
five without were the quarantined `codable_json_key_order` and the four replacements of "Corrections
of the probes that end the process" that had none (`insert_negative_five_then_100`,
`form_union_empty_after_overlapping_insert`, `remove_empty_range_after_overlapping_insert`,
`shift_by_0_after_overlapping_insert`). The quarantine list does not come to hold these four: only
a probe whose three runs disagree is put there, and one that crashed or timed out is an error of
the probe (PROMPT.md section 7.2 items 4 and 5). So the probe author removed their sources, as for
the twelve they replaced (`tools/conform --discard` is for quarantined probes only), with no
further replacement, by the rule above; their inputs stay recorded there. 343 public probes
remain, every one with a golden but the quarantined `codable_json_key_order`. Built for the target
(`make conform FILTER=Foundation/IndexSet`, 2026-12-11), 342 of the 343 pass, the seven with a
golden of that run among them, and the other is the quarantined one. The earlier counts above are
those of their own runs.

With the seven goldens of the second oracle run of 2026-12-11 (the `equatable_negative_one_*`
probes) every one of the 350 public probes has a golden but the quarantined
`codable_json_key_order`. Built for the target before `==` and the hash followed the rule
above, 346 passed and three of the seven failed; with the rule, 349 of the 350 pass and the
other is the quarantined one (`make conform FILTER=Foundation/IndexSet`, 2026-12-11).

## Declarations

`Sources/Foundation/ValueTypes/IndexSet.swift` and, for `IndexSet.Index`, the members that make and
move a position, the union and the coding (`Codable` with `init(from:)`, `encode(to:)` and their
private keys), `ThirdParty/swift-overlay/Sources/Foundation/IndexSetMembers.swift`
(adapted from [OvI]) declare the area for the target, where the
module `Foundation` is Nashi's own and swift-foundation, which it exports, holds no `IndexSet`.

- Declared: the three structs, the three aliases (`Element`, `ArrayLiteralElement`,
  `RangeView.Index`), every member of `api-docs` with a page under [IS], and the requirement
  members of the conformances. `RangeView.startIndex` and `endIndex` are stored constants, as
  their pages declare them; the type has no public initializer.
- The `RangeSet` initializer carries the availability of its page (iOS 18.0); the target checks
  availability as iOS does (`toolchain/README.md`).
- `IndexSet: ReferenceConvertible` with `ReferenceType` `NSIndexSet`, and the bridge both ways,
  are declared in `IndexSetMembers.swift` too (`Foundation/NSIndexSet`,
  `docs/spec/Foundation/NSIndexSet.md`, "On the target"). The set's ranges are held in an
  immutable `NSIndexSet`, the object it bridges to; a change makes a new one. The area is listed
  in `conformance/TARGET_AREAS.txt` again, and `compile_conformances_IndexSet` builds there.
- Every declared member is implemented. Those of `Sources/` are written from this memo and the
  goldens; those of `IndexSetMembers.swift` are adapted from [OvI], and nothing is adapted from
  swift-corelibs-foundation. The set is held as its maximal ranges, ascending.
