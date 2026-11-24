<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/IndexSet

Spec memo for the value type `IndexSet` with its nested types `IndexSet.Index` and
`IndexSet.RangeView` (PROMPT.md §7.6 step 2). Every statement is an own-words summary of the
cited page; nothing is quoted. "Unspecified" marks what the pages do not say; each such item
names the probe that asks the oracle. Probe names are relative to
`conformance/probes/Foundation/IndexSet/`; holdout probes are counted but never named here
(RULEBOOK R56), so an item may have more probes than it lists.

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
| [req] | the requirement pages of the protocols the three types conform to (fetched 2026-11-24): under https://developer.apple.com/documentation/swift/ `customstringconvertible/description`, `customdebugstringconvertible/debugdescription`, `customreflectable/custommirror`, `hashable/hash(into:)`, `equatable/==(_:_:)`, `encodable/encode(to:)`, `decodable/init(from:)`, `expressiblebyarrayliteral/init(arrayliteral:)`, `expressiblebyarrayliteral/arrayliteralelement`, the four operators of `comparable`; and https://developer.apple.com/documentation/foundation/referenceconvertible/referencetype |

No fact in this memo comes from an oracle observation yet; the goldens will be the first.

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

Text and encoded forms
- The text of `description`: `description_basic`, `description_empty`, `string_interpolation`.
- The text of `debugDescription`: a holdout probe.
- The text of `IndexSet.Index.description`: `start_index_description`,
  `index_description_middle`.
- The encoded form (keys and layout) of `Encodable`: `codable_json_encoding`; that a decode of
  another shape fails: `codable_decode_wrong_shape`; with which kind of `DecodingError`:
  `codable_decode_wrong_shape_error`.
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
  `init_rangeset_negative`, and a holdout probe.
- Whether `init(integersIn:)` with an empty range equals `init()`: `init_range_empty`.

Results the pages do not describe
- The two members of the result of `insert(_:)` for a new and for a present integer:
  `insert_existing_member`, `insert_zero`.
- What `update(with:)` returns for a new and for a present integer: `update_existing_member`.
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
  `index_range_outside`, `index_range_generic_partial_up_to`.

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
  the same for an iterator: a holdout probe.
- When two `RangeView` values are equal: the view of a copy and of another set
  `range_view_equatable`; of an equal set built another way (contents or identity)
  `range_view_equal_separately_built`; a `rangeView(of:)` with the same ranges as a plain view
  `range_view_of_whole_equals_plain` and a holdout probe.

Shifting
- [shift] describes the hole and the deleted members with bracket ranges that do not read as
  ordinary intervals, so every case is asked: `shift_right_basic`, `shift_left_basic`,
  `shift_zero_delta`, `shift_start_past_last`, `shift_right_from_zero`,
  `shift_right_start_in_gap`, `shift_left_joins_ranges`, `shift_empty_set`, and, for the
  documented deletion of the members just before the start, `shift_left_overwrites_members`.

Other
- That equal sets hash alike however they were built: `hashable_equal_sets` and
  `hashable_dictionary_key`. Hash values themselves are never recorded; they differ between
  processes.
- The largest valid value, `Int.max - 1`, as a member: `element_largest_valid`; a range of about
  4 * 10^12 integers held without enumerating it: a holdout probe.

## Not probed

A probe that ends the process gets no golden (PROMPT.md §7.2), so these stay open; the
implementation may do whatever the documentation permits (PROMPT.md §3):

- A negative integer or `Int.max` given to any member ([IS] calls it an error).
- `index(after:)` at `endIndex`, `index(before:)` at `startIndex`, and a subscript with
  `endIndex` or with an index of another set.
- A `RangeView` subscript outside `startIndex..<endIndex`.
- `shift(startingAt:by:)` with a negative amount larger than the start, which would move
  members below zero.

## Probes

332 probes: 267 public and 65 holdout (19.6%).

- Every symbol has one compile probe, `compile_*` (PROMPT.md §7.5 item 2); `api-docs` names it
  under `compileProbe`. A compile probe binds the member to a closure or a local generic
  function of the documented type and records one value, because a probe that records nothing
  stops the run. The generic members are called from a function that is itself generic over
  `RangeExpression` with `Bound == Int`, which only a declaration with the documented
  constraint accepts. The conformances of each type and the requirement members share one
  compile probe, except `RangeView: Equatable`, which has its own. No compile probe binds
  `ReferenceType` to `NSIndexSet` yet. All 66 compile probes are public, since `api-docs`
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
  members has probes in both sets.
- Sets are recorded as the array of their members and range views as arrays of
  `[lowerBound, upperBound]`. No probe depends on the locale, the time zone, the clock, or the
  file system. The JSON encoding probes set `.sortedKeys`.

`tools/conform --filter Foundation/IndexSet` built and ran the probes on Linux against the
toolchain's Foundation on 2026-11-23. That run is no judgment (there are no goldens yet), but
it shows that the sources compile and end, with these exceptions, all of them on the side of
the toolchain's Foundation and left for the oracle to settle:

- The five probes of `init?(integersIn: RangeSet<Int>)` (`compile_init_integersIn_rangeSet`
  and four behavior probes) do not build on Linux: the toolchain's `IndexSet` has no such
  initializer.
- Four probes trap inside the toolchain's `IndexSet` on Linux, among them
  `range_view_of_indexes`, `range_view_of_lower_bound_in_gap`, and `filtered_in_range_gap`. If
  the oracle records values for them, the difference is a defect of the Linux side; if they end
  the process on iOS too, they are discarded in step 5.

## Declarations: none under `Sources/` yet

No file under `Sources/` declares this API, and step 3 of §7.6 is in that part not done:

- Before M2, Nashi is built with the unmodified toolchain (PROMPT.md §6.3, RULEBOOK R16), where
  `import Foundation` is the toolchain's own Foundation (swift-corelibs-foundation, Apple's
  official OSS, PROMPT.md §2.2 item 8). It already declares `IndexSet`, and `NashiRuntime`,
  ProbeKit, and every probe import it.
- `Package.swift` has no `Foundation` target and this role may not edit `Package.swift`. A file
  under `Sources/Foundation/` would therefore be compiled by nothing: `harness/build-request`
  could not check it, and it would give app code neither a declaration nor a trap.
- `harness/build-request` succeeds on the package as it is (0 errors), and the probes were built
  through the same daemon by `tools/conform`.

Consequence for step 6 of §7.6: on Linux these probes currently judge the toolchain's
Foundation. Where it differs from the goldens, the fix belongs to the Foundation that M2 and
later milestones put in its place (§6.1 reuses swift-foundation for value types), and the
declarations with `nashiUnimplemented("IndexSet.<member>")` bodies are due when
`Sources/Foundation` becomes a target.
