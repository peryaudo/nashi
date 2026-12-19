<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Geometry

Spec memo for `CGPoint`, `CGSize`, `CGVector`, `CGRect` and `CGRectEdge`. Statements are own-words
summaries of the cited page or source. Oracle answers below refer to the public goldens of this area.

## Sources

Read 2026-12-18, one page at a time. `CF` is https://developer.apple.com/documentation/corefoundation
and `CGD` is https://developer.apple.com/documentation/coregraphics.

| Tag | Page |
|---|---|
| [P] | CF/cgpoint and its member pages |
| [S] | CF/cgsize and its member pages |
| [V] | CF/cgvector and its member pages |
| [R] | CF/cgrect and its member pages |
| [E] | CF/cgrectedge and its member pages |
| [Null], [Inf], [Zero] | CGD/cgrectnull, CGD/cgrectinfinite, CGD/cgrectzero |
| [Std], [Int] | CGD/cgrectstandardize(_:), CGD/cgrectintegral(_:) |
| [Ins], [Off] | CGD/cgrectinset(_:_:_:), CGD/cgrectoffset(_:_:_:) |
| [Uni], [Sec], [Secs] | CGD/cgrectunion(_:_:), CGD/cgrectintersection(_:_:), CGD/cgrectintersectsrect(_:_:) |
| [CPt], [CRe] | CGD/cgrectcontainspoint(_:_:), CGD/cgrectcontainsrect(_:_:) |
| [Div] | CGD/cgrectdivide |
| [Eq] | CGD/cgrectequaltorect(_:_:), CGD/cgpointequaltopoint(_:_:), CGD/cgsizeequaltosize(_:_:) |
| [Emp], [IsN], [IsI] | CGD/cgrectisempty(_:), CGD/cgrectisnull(_:), CGD/cgrectisinfinite(_:) |
| [Get] | CGD/cgrectgetwidth(_:), cgrectgetheight(_:), cgrectgetminx(_:), cgrectgetmidx(_:), cgrectgetmaxx(_:), and the y forms |
| [OV] | Apple's Swift overlay, https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/CoreGraphics/CoreGraphics.swift |
| [CL] | https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/Foundation/NSGeometry.swift |

The pages of the members of `CGRect`, `CGPoint` and `CGRectEdge` carry a declaration and no
description. The meaning of each `CGRect` operation is therefore taken from the page of the C
function it corresponds to. [OV] is an old release of the code Apple shipped for these types, and
[CL] is Apple's own version for Linux; both predict an answer and neither is proof of what the
simulator does.

## Scope

In this area: the 128 `api-docs/CoreGraphics.json` entries of `CoreGraphics/Geometry`. All but the
three `formattedDescription` entries (U23) are declared in the CoreGraphics C header
and its Swift extensions in `Sources/CoreGraphics/Geometry.swift`.

How the entries were transcribed:

- The pages write `Double` for the stored components of the point, the size and the vector, and
  list two initializers each with the same `Double` signature, which one type cannot hold. One of
  each pair has no version, like the stored components; the other is dated iOS 7.0. `CGRect`'s
  pages write `CGFloat`, [P]'s C functions take `CGFloat`, and [OV] and [CL] both have the undated one as
  `CGFloat`. The entries give `CGFloat` to the stored components and the undated initializer.
  The compile probes decide it (U1).
- The type pages and several member pages name their platforms without a version. Those entries
  have an empty `availability`, which `tools/api-coverage` counts as current. The
  three `formattedDescription` entries are marked unavailable following the oracle compile
  diagnostics (see U23).
- Conformance requirements without a member page (`==`, `hash(into:)`, `init(from:)`,
  `encode(to:)`, `debugDescription`, `customMirror`, `rawValue`) carry `requirementOf` and cite the
  protocol's page.
- [V] lists neither `CustomReflectable`, `equalTo(_:)` nor `formattedDescription` for `CGVector`.

Not in this area:

- `dictionaryRepresentation` and `init(dictionaryRepresentation:)` of the point, the size and the
  rectangle [P], [S], [R]: their type is `CFDictionary`, which no module of Nashi declares.
- `applying(_:)`: the form that takes a `CGAffineTransform` is in the area
  `CoreGraphics/CGAffineTransform`; the one that takes a `ProjectionTransform` is SwiftUI's.
- `customPlaygroundQuickLook`: deprecated.
- `CGSize.init(_: CVImageSize)`, the `Animatable` and `CVAttachmentValueRepresentable`
  conformances, `CGRect.inset(by: UIEdgeInsets)`: CoreVideo's, SwiftUI's and UIKit's areas.
- `CGRect.clip()`, `fill(using:)`, `frame(withWidth:using:)` and `CGRectEdge.init(rectEdge:)`:
  AppKit's; the page of the last names macOS only.
- The C-style functions and constants (`CGRectMake`, `CGRectUnion`, `CGRectZero`, ...). Their pages
  show Swift declarations, but the goal names the types' members, and the probe apps' usage tally
  (`docs/api-usage.md`) has no row for them.

## Documented behavior

Values
- `init()` of a size gives zero width and height [S]; of a vector, zero components [V]. `zero` is
  the origin with zero extent [Zero]. Components may be negative [S].
- `CGRectEdge` has the cases `minXEdge`, `minYEdge`, `maxXEdge`, `maxYEdge`, raw type `UInt32` [E].
  [CL] numbers them 0 to 3 in that order.

Derived values of a rectangle
- `width` and `height` are those of the standardized rectangle and are never negative [Get]. The
  stored `size` keeps its sign.
- `minX`, `maxX`, `midX` and the y forms are the smallest and largest coordinate and the center [Get].
- `standardized` is the same area with non-negative width and height; null stays null [Std].
- `integral` rounds the origin down and the far edges up to whole numbers, so that the result
  contains the source; null stays null [Int].

Classification
- `isEmpty`: null, or zero width or height [Emp].
- `isNull`: equal to the null rectangle, which stands for the empty set and is not `zero` [IsN], [Null].
- `isInfinite`: the rectangle without bounds [IsI], [Inf].

Operations
- `insetBy(dx:dy:)` standardizes, moves the origin by `(dx, dy)` and takes `2*dx`, `2*dy` off the
  size. Negative arguments enlarge. A negative resulting width or height gives null [Ins].
- `offsetBy(dx:dy:)` moves the origin and keeps the size; null stays null [Off].
- `union(_:)` standardizes both and gives the smallest rectangle that contains them; if one is
  null, the other comes back [Uni], [Null].
- `intersection(_:)` standardizes both; disjoint rectangles give null [Sec].
- [Secs] describes intersection as non-null, but the simulator returns false for rectangles
  touching only at an edge or corner (`rect_intersects_1`, `rect_intersects_2`).
- `contains(_: CGPoint)` is false for a null or empty rectangle; the minimum edges are inside [CPt].
  The page names only those edges as inside, so the maximum edges are outside.
- `contains(_: CGRect)` is true when the union with the argument equals the receiver [CRe].
- `divided(atDistance:from:)` cuts along a line parallel to the edge at that distance from it. The
  slice holds the edge, the remainder is the rest. Null gives two nulls [Div].

Equality
- `equalTo(_:)` of two rectangles: equal origins and sizes, or both null [Eq]. The C functions'
  pages send the reader to `==` instead [Eq]. In [OV], `==` of rectangles calls `equalTo`, and `==`
  of points, sizes and vectors compares the components.

## What Apple's open source says

- [OV]: `debugDescription` is `(a, b)` for the point, size and vector and `(x, y, width, height)`
  for the rectangle, each number written as `CGFloat` writes it.
- [OV]: `customMirror` has the display style `struct` and the children `x`, `y`; `width`, `height`;
  `origin`, `size`. `CGVector` has none of its own.
- [OV], [CL]: coding uses an unkeyed container: two `CGFloat` values, or for a rectangle a `CGPoint`
  and then a `CGSize`, so a rectangle is an array of two arrays.
- [CL]: hashing feeds the components in order, and a rectangle its origin and then its size, as
  stored. Its `==` of rectangles compares standardized values, so under it two equal rectangles
  could hash differently.
- [CL]: null is `(inf, inf, 0, 0)`; infinite has the origin `-greatestFiniteMagnitude / 2` and the
  size `greatestFiniteMagnitude`.
- [CL]: `offsetBy` standardizes; `isNull` looks for an infinite `x` or `y` only; `divided` limits
  the distance to the rectangle's extent; touching rectangles intersect in one of zero width.

## Questions from the specification and oracle answers

Record every component with its bits where a signed zero, a rounding or a non-finite value matters.

Declarations
- U1. The component type, `CGFloat` or `Double`: bind `\CGPoint.x` to
  `WritableKeyPath<CGPoint, CGFloat>`, and the same for the size and the vector; also record
  `String(reflecting: type(of: point.x))`. Bind each of the three initializers to its function type.
- U2. Whether `Hashable` is usable without an availability condition. The pages give no version for
  a conformance, and [OV] does not have it: a generic function constrained to `Hashable`, per type.
- U3. The module in the qualified names (`CoreGraphics.CGPoint`, `CoreFoundation.CGPoint` or
  `__C.CGPoint`): `String(reflecting:)` of each type, of `CGRectEdge`, and of an array of one.
- U4. Raw values of the four edges, and `CGRectEdge(rawValue:)` for 4 and `UInt32.max`: nil, or a
  value outside the cases. Does a switch covering just the four documented cases compile without
  a default even though raw-value reconstruction admits other values?
- U5. Memory size, stride and alignment of each structure.

Constants
- U6. The components of `null` and `infinite`, with bits.
- U7. What counts as null: an origin with only `x` infinite, only `y` infinite, `-inf`, NaN, and
  `(inf, inf)` with a nonzero size.
- U8. What counts as infinite: `infinite` built again from its components, one component one step
  smaller, the same area with negative sizes, and a rectangle from `-inf` with width `inf`.

Derived values, each with positive, negative and mixed-sign sizes
- U9. `standardized`, `minX` to `maxY` of null, `infinite`, and sizes of NaN; the sign of a zero
  size of `-0.0`.
- U10. How the center is computed: `(min + max) / 2` overflows where `min + size / 2` does not
  (origin 1.6e308, width 1e307), and the two round differently for some small values.
- U11. `integral` with fractional, already whole, negative, zero-size, null and `infinite`
  rectangles; with values above 2^53; with `x` 0.1 and width 0.9, where the far edge rounds in the
  sum; and whether a tiny excess (1e-10) still rounds up.
- U12. `isEmpty` for a negative size, for NaN sizes, and for one zero side with one negative.

Operations
- U13. `offsetBy` of a rectangle with negative size: whether the result is standardized. Also by
  zero, by an infinite distance, and of `infinite`.
- U14. `insetBy` down to exactly zero width (empty at the center, or null), one side negative and
  one not, negative source sizes, null with negative distances, `infinite`. With NaN and positive
  and negative infinity as either distance on an ordinary rectangle, record all components by bits.
- U15. `union` with an empty rectangle that is not null, such as `zero`: whether it still extends
  the result. With `infinite`, with both null, with null as either operand and a negative-size other
  one: whether that comes back standardized.
- U16. `intersection` and `intersects` of rectangles that share an edge, or a corner only; of an
  empty rectangle inside another; with `infinite`; with NaN. Whether the size is the source's own
  or the difference of the edges: `x` 0.1, width 0.2 inside a larger one, with bits.
- U17. `contains(_: CGPoint)` at each edge and corner, with negative sizes, with a NaN point
  coordinate, with a NaN-width receiver, and in `infinite`.
- U18. `contains(_: CGRect)` of itself, of null, of null in null, of an empty rectangle inside and
  outside, of negative sizes for the same area, and where the union's width rounds.
- U19. `divided` from each edge at a distance inside, zero, the extent, beyond the extent and
  negative; of negative sizes, of an empty rectangle, of `infinite`, at NaN. For the maximum
  edges, the order of the pair and the bits of the cut position.

Equality, hashing, text and coding
- U20. `==` and `equalTo` for rectangles of one area with different signs of size; null against a
  null-like one of U7; NaN components; `0.0` against `-0.0`; `infinite` against itself.
- U21. Whether two rectangles that U20 finds equal hash alike within one process, and one value's
  hash against that of its components fed to a `Hasher`. Record only comparisons, never a hash.
- U22. `debugDescription`, `String(describing:)`, interpolation, `print` and `dump` of each type,
  with whole, fractional, exponent-size and non-finite components, and of `null` and `infinite`.
  For CGRectEdge, record description, reflection, interpolation and dump for all four documented
  cases and raw values 4 and UInt32.max.
- U23. The documentation lists `formattedDescription` for the point, size and rectangle. Both
  oracle builds reject the member as absent, including with `CoreFoundation` explicitly imported.
  The three inventory entries retain the documentation URLs with unavailable platform values and
  no compile probe association. Its implementation and behavior await an SDK that declares it.
  The repaired probes observe `String(reflecting:)` of the original input values instead.
- U24. The mirrors: child labels, child types, display style, subject type; for `CGVector` the
  default mirror. For CGRectEdge, record display style, child labels and descriptions, and
  subject metatype equality for the four documented cases and the two unknown values of U22.
- U25. JSON text of each type; the calls a probe's own encoder and decoder see; and decoding an
  array that is too short, too long, a flat array of four for a rectangle, a keyed object, and
  `null`: the error case, its coding path, or the value.

## For the implementer

- The four structures and `CGRectEdge` are declared in the CoreGraphics C header and imported
  into the Swift overlay. The target imports the C `CGFloat` typedef as the Swift
  `CoreGraphics.CGFloat` in writable key paths and in Objective-C method arguments and results.
  The standalone Objective-C round-trip test records five successful checks.
  `make conform FILTER=CoreGraphics/Geometry` records 548/548 public probes passing.
- The C enum uses open C values and a frozen Swift declaration to support exhaustive switches.
  Its Swift initializer preserves the entire UInt32 representation, including unnamed values.
  The Swift extension explicitly declares the `RawRepresentable` conformance so generic
  initialization uses the same initializer.

- ADR-0248 as amended permitted the original Geometry item to leave non-finite probes failing
  for this follow-up, with each discrepancy recorded in `docs/known-gaps.md`.
  The existing non-finite operand implementation uses numerical edges for union, intersection and
  predicates, including the finite numerical bounds of `infinite`. The non-finite follow-up
  `CoreGraphics/GeometryNonFinite` added oracle coverage for 17 further probes. After implementing
  their division and NaN sign-bit observations, `make conform FILTER=CoreGraphics/Geometry`
  reported 565/565 PASS. The review follow-up applied the same invalid infinite
  arithmetic rule to all rectangle coordinate sums and differences, and the judge
  reported 578/578 PASS after the 13 additional interaction probes were recorded.

## Probe coverage

The public compile probes bind the available declarations listed in the API inventory. Value probes cover
component construction and mutation, layout and reflected names, equality and hash comparisons,
text and mirrors, JSON coding and malformed input, edge raw values, and the rectangle operations
with ordinary, reversed, empty, null, infinite and non-finite inputs. Component bits are recorded
as hexadecimal strings where the numerical representation matters. Text probes observe the process's standing locale, without changing shared settings. Holdout coverage for this area samples
construction, mutation, equality, text, mirrors, coding and rectangle operations with alternate
inputs. Oracle answers are summarized below.

Additional public probes cover memory layout for all five types and mirror structure and type
identity for the four structures, using the original reflected-name probe inputs. Holdout mirror
structure checks use alternate inputs. The public goldens confirm the observations below.

The first and second oracle compile results establish that `formattedDescription` is unavailable
in the tested geometry API imports. The existing text probes cover the available debug and
reflective string conversions. The second oracle run confirmed the corrected initializer and
bit-encoding probe sources.

## Oracle answers used in the implementation

- U1 and U2: the compile probes for stored properties, initializer overloads and Hashable
  establish the CGFloat declarations and usable conformance.
- U3 and U5: the five layout probes record the imported names under `__C`. Point,
  size and vector are 16-byte values with alignment 8, rectangle is 32 bytes and edge
  is 4 bytes with alignment 4.
- U4: `rect_edge_raw_cases` and `rect_edge_raw_invalid` record all four cases in
  order and successful reconstruction of 4, 5 and UInt32.max.
- U6: `rect_constant_3` and `rect_constant_4` confirm [CL]'s sentinel components.
- U7 and U8: `rect_classification_0` through `rect_classification_8` establish that
  either positive-infinite origin coordinate makes a rectangle null, even with nonzero
  size. Negative infinity and NaN do not do so. The infinite sentinel is recognized
  from its components, but not with a reduced width or reversed sizes.
- U9, U10 and U12: `rect_derived_1` through `rect_derived_9` show that negative extents
  are standardized, NaN width is preserved, negative zero is preserved, and
  negative nonzero and NaN extents alone do not make the rectangle empty. The center
  remains finite in the large-origin case.
- U11: `rect_integral_0` through `rect_integral_7` record outward rounding, including
  tiny excess, very large coordinates, and preservation of the two sentinels.
- U13: `rect_offsetBy_1` through `rect_offsetBy_5` show standardization before translation,
  preservation of the sentinels for the tested small distances, and an infinite translated origin. This differs from
  the documentation's description of keeping the stored size.
- U14: `rect_insetBy_1`, `rect_insetBy_2`, `rect_insetBy_4` through
  `rect_insetBy_6` show zero extent surviving, negative resulting extent producing null,
  source standardization, and the two sentinels surviving the tested small distances.
- U15: `rect_union_5` through `rect_union_11` establish that the ordinary empty rectangle
  contributes to the union, null is ignored and the other rectangle returned with its original sizes, and
  infinite is returned in the tested unions.
- U16: `rect_intersection_1`, `rect_intersection_2`, `rect_intersection_4`,
  `rect_intersection_12` establish zero-width and corner intersections, ordinary empty
  rectangles inside, and computation by subtracting edges.
- U17 and U18: `rect_point_contains_0` through `rect_point_contains_4` establish the
  half-open point bounds, reversed sizes, null, infinite, zero-width receivers and points
  with a NaN x coordinate.
  `rect_contains_4` through `rect_contains_13` establish containment of an inside
  empty rectangle, of null by a non-null rectangle, of null by null, of the same
  standardized area, and rejection of the tested NaN-width argument.
- U19: `rect_divide_0_minXEdge` and `rect_divide_0_maxXEdge` show clamping
  distances to the extent, zero for negative distance, and NaN propagating to the
  cut coordinate and extents. `rect_divide_4_minXEdge` shows the same rules for infinite.
- U20 and U21: `rect_equality_special`, `rect_hash_components` establish equal null-like
  values, equal signed zeros, and hashing of the standardized rather than stored
  rectangle components when the sizes are negative.
- U22: the text probes record [OV]'s component descriptions and dump output.
- U24: the mirror probes record [OV]'s child labels and struct display style, with
  the imported subject names. The children of the point, size and vector have the type
  `CoreGraphics.CGFloat`; those of the rectangle are `__C.CGPoint` and `__C.CGSize`.
- U25: the coding and coding-shapes probes record unkeyed arrays, nested arrays
  for rectangles, extra elements ignored, and typeMismatch for keyed objects.
  Missing elements and null give valueNotFound.

## Follow-up oracle answers

- U25: `cgpoint_custom_encode`, `cgpoint_custom_decode`, `cgsize_custom_encode`,
  `cgsize_custom_decode`, `cgvector_custom_encode` and `cgvector_custom_decode`
  confirm that each component is passed as a generic CGFloat to the unkeyed container.
  CGFloat in turn uses a single-value container with a primitive Double. The rectangle
  probes `cgrect_custom_encode` and `cgrect_custom_decode` confirm generic CGPoint
  followed by CGSize, with the same nested component calls. The existing coding
  implementation follows these sequences.
- U7, U9 and U11–U19: the `rect_null_like_x_derived` and
  `rect_null_like_y_derived` probes retain the nonzero dimensions and compute
  coordinates from the stored origin and sizes. The corresponding standardized,
  intersection and divide probes return canonical null. The integral, offset and
  inset probes preserve the original noncanonical null components. The union probes
  return the ordinary rectangle unchanged in either operand order; union with
  canonical null on the right returns canonical null. The containment probes
  reject points and ordinary rectangles in the null-like receiver, and accept
  null-like arguments in the tested rectangles; the intersects probes return
  false for the tested pairs.
- U19: `rect_divide_unrecognized_0`, `rect_divide_unrecognized_1` and
  `rect_divide_unrecognized_2` record division using raw edge values 4, 5 and
  UInt32.max. Each produces the same maximum-y slice and remainder as division
  from the maximum-y edge at the tested distance.
- U5: the five `*_memory_layout` probes confirm size, stride and alignment of
  (16, 16, 8) for CGPoint, CGSize and CGVector, (32, 32, 8) for CGRect,
  and (4, 4, 4) for CGRectEdge.
- U24: the `cgpoint_mirror_structure_0` through `_2`,
  `cgsize_mirror_structure_0` through `_2`, `cgvector_mirror_structure_0`
  through `_2`, and `rect_mirror_structure_0` through `_4` probes confirm
  the struct display style, child labels, and equality of each subject
  metatype with its declared type. Both component metatypes of points,
  sizes and vectors equal CGFloat.self. The rectangle's first child has
  metatype CGPoint.self and its second has metatype CGSize.self.
  All these independent layout and mirror structure probes pass on the target.

## Special rectangle operands and edge oracle answers

- U14: `rect_insetBy_nan_x` and `rect_insetBy_nan_y` record a NaN origin and extent on
  the inset axis. The other axis follows the ordinary inset calculation. The four
  `rect_insetBy_*infinity*` probes record canonical null for positive infinity and
  negative-infinite origin with positive-infinite extent for negative infinity.
- U15: the original `rect_union_infinite_*` and `rect_union_nan_infinite` probes return
  infinite with arguments within its numerical bounds or with a NaN width. `rect_union_nan_receiver` and
  `rect_union_nan_pair` show that a numeric far edge wins over a NaN far edge,
  while two NaN far edges produce a NaN width.
- U16: `rect_intersection_infinite_nan` and `rect_intersection_nan_infinite`
  record a finite width derived from the infinite rectangle's far edge. The
  `rect_intersection_nan_receiver` and `rect_intersection_nan_pair` probes show
  that the numerical far edge wins over NaN and two NaN far edges produce NaN
  width. All eight `rect_intersects_infinite_*` and `rect_intersects_nan_*`
  probes record true, including the empty argument with infinite receiver.
- U18 and U20: the `rect_contains_infinite_*` and `rect_contains_nan_*`
  probes record containment of ordinary, reversed, empty and infinite arguments by
  infinite, and false in the tested pairs involving a NaN width. The corresponding
  `rect_equalTo_infinite_*` and `rect_equalTo_nan_*` probes record true for both
  equality operations only for two infinite rectangles.
- U4, U22 and U24: `compile_CGRectEdge_exhaustive_switch` confirms that the four
  documented cases suffice for an exhaustive switch in the oracle. The six
  `rect_edge_mirror_*` probes record enum display style, no children and matching
  subject metatype for raw values 0 through 4 and UInt32.max. The six
  `rect_edge_text_*` probes record `CGRectEdge(rawValue: n)` for description and
  interpolation, `__C.CGRectEdge(rawValue: n)` for reflection, and a single
  `- __C.CGRectEdge` dump line. The displayed number for UInt32.max is -1.
  These are observations of the C enum import (ADR-0248).

### Intersection beyond the infinite rectangle's numerical bounds

- U16: `rect_intersection_infinite_outside_bounds` and
  `rect_intersection_outside_bounds_infinite` record all result component bits for
  intersection in both receiver orders with the finite rectangle x = 1.6e308,
  y = 0, width = 1e307 and height = 1. Both return canonical null. The
  simulator uses the sentinel's numerical bounds in this intersection,
  despite the documentation's description of infinite as without bounds.
  The existing numerical-edge intersection calculation gives this result.

- U16 and U18: `rect_intersects_infinite_outside_bounds`,
  `rect_intersects_outside_bounds_infinite`, `rect_contains_infinite_outside_bounds`
  and `rect_contains_outside_bounds_infinite` record the two predicates in both
  receiver orders with the same finite rectangle beyond the sentinel's numerical
  bounds. All four record false. Both predicates therefore compare numerical edges
  even for the infinite sentinel, consistent with the null intersection in this case.
- Holdout coverage in this area also samples the binary operations with alternate infinite and
  NaN-width receiver pairs, non-finite inset distance, edge text and edge mirror structure.

### NaN-width receiver oracle answers

- U17: `rect_point_contains_nan_width` tests a point inside the ordinary y bounds,
  on the minimum x edge, left of that edge, far to the right, and outside or on
  the maximum y edge of a NaN-width receiver. All seven return false.
- U11, U13 and U14: `rect_integral_nan_width`, `rect_offsetBy_nan_width` and
  `rect_insetBy_nan_width` record result component bits for a NaN-width receiver.
  All three preserve NaN width. The integral input rounds to (2, 3, NaN, 7),
  the offset produces (4, 0, NaN, 6), and the inset produces (3, 5, NaN, 2).
- U19: `rect_divide_nan_width_minXEdge` and `rect_divide_nan_width_maxXEdge`
  record all slice and remainder component bits at negative, ordinary and NaN
  distances. The slice widths are respectively zero, 2.25 and NaN for both
  edges; the remainder width stays NaN. At the minimum edge the slice keeps
  its original x and the remainder x advances by the slice width. At the
  maximum edge the slice x is NaN and the remainder retains its original x.
- Holdout coverage also samples point containment and maximum-x division with
  alternate NaN-width receiver inputs.

### Arithmetic on the infinite receiver

- U15: `rect_union_infinite_outside_bounds` and `rect_union_outside_bounds_infinite`
  both record the sentinel origin, positive-infinite width and the unchanged sentinel
  height. The numerical union overflows the width in both operand orders, consistent
  with the numerical-edge intersection and predicate results.
- U13: `rect_offsetBy_infinite_large_positive` and `rect_offsetBy_infinite_large_negative`
  record translated x origins for distances of ±1e307, with both extents and y unchanged.
  `rect_offsetBy_infinite_positive_infinity`, `rect_offsetBy_infinite_negative_infinity`
  and `rect_offsetBy_infinite_nan` record the corresponding signed infinity or NaN as x,
  also with unchanged extents and y.
- U14: `rect_insetBy_infinite_large_positive` records a translated x and decreased width;
  `rect_insetBy_infinite_large_negative` records a translated x and positive-infinite width.
  `rect_insetBy_infinite_negative_infinity` records negative-infinite x and positive-infinite
  width, and `rect_insetBy_infinite_nan` records NaN for both. All four retain y and height.
  `rect_insetBy_infinite_excess_extent` (1e308) and `rect_insetBy_infinite_positive_infinity`
  both record canonical null. Ordinary arithmetic gives these observations on the infinite
  sentinel, whose unchanged components for earlier small distances result from rounding.
- Holdout coverage includes alternate outside-bound union inputs and large-distance
  inset and offset inputs on the y axis.

### Finite rounding oracle answers

- U10: `rect_center_rounding` records midpoint bits `3fd3333333333334` and
  `3fdccccccccccccd` for origin (0.1, 0.2) and size (0.4, 0.5). These agree with
  the existing minimum-plus-half-extent calculation, distinguishing it from
  averaging the minimum and maximum edges on these inputs.
  Holdout coverage also samples midpoint rounding with alternate finite inputs.
- U18: `rect_contains_rounding` records true for self-containment of a rectangle with origin
  (0.1, 0.1) and size (0.2, 0.2). Subtracting the origin from the computed far edge
  rounds to a different width and height from the stored values. The oracle agrees
  with the existing numerical-edge containment test, differing from the documented
  equality with a union computed from those edges.

### Further finite rounding oracle answers

- U19: `rect_divide_rounding` records the slice and remainder component bits for
  all four edges with origin (0.1, 0.1), size (0.7, 0.7) and distance 0.3.
  At the maximum edges, subtracting the distance from the far edge and adding
  the remaining extent to the near edge give different cut coordinates.
  The oracle records a maximum-edge cut at 0.5 (bits `3fe0000000000000`)
  and a remaining extent of bits `3fd9999999999999` for all four edges.
  This agrees with subtracting the distance from the standardized extent
  and adding the remainder extent to the minimum edge for a maximum-edge cut.
  Holdout coverage samples
  division with alternate finite fractional inputs.
- U9, U15, U16 and U19: the reversed-rounding probes use origin (0.1, 0.1)
  and size (-0.7, -0.7). The original origin and the standardized origin plus
  its positive extent give distinct far edges. `rect_derived_reversed_rounding`
  records both axes' minimum, middle and maximum coordinates and standardized
  components. `rect_union_reversed_rounding` uses an ordinary rectangle at
  (-0.901, -0.901) with size (0.5, 0.5), so these alternative far edges give
  different union extent bits. `rect_intersection_reversed_rounding` uses an
  ordinary rectangle at (0, 0) with size (0.25, 0.25), preserving the differing
  far edges in the intersection extent. `rect_divide_reversed_rounding` records
  slice and remainder bits from both maximum edges at distance 0.05.
  The derived probe records maximum coordinates with bits `3fb9999999999998`,
  agreeing with adding the positive extent to the standardized origin.
  The union and intersection goldens agree with using these computed far edges,
  recording extent bits `3ff004189374bc6a` and `3fb9999999999998` respectively
  on both axes. The division probe records cut coordinate bits `3fa9999999999990`
  and remaining extent bits `3fe4cccccccccccc`, consistent with adding the
  remaining extent to the standardized origin.
- U14: `rect_inset_rounding` records the result component bits for origin
  (0.1, 0.1), size (0.7, 0.7) and inset distances (0.3, 0.3). Subtracting twice
  the inset from the size and subtracting the moved minimum edge from the
  moved maximum edge give different extents. The oracle records both extent bits
  as `3fb9999999999998`, agreeing with subtracting twice the inset from the
  standardized extent.

## Generic raw-value initializer oracle answer

- U4: `rect_edge_raw_generic` calls `T.init(rawValue:)` through `T: RawRepresentable`,
  with T equal to CGRectEdge and raw values 0, 4 and UInt32.max. It records nil status
  and the resulting raw value when initialization succeeds, to compare the protocol
  requirement's behavior with the direct initializer in `rect_edge_raw_invalid`.
  The oracle records all three nil statuses as false and raw values `0`, `4`, and
  `4294967295`, matching direct initialization.

## Additional non-finite operand oracle answers

- U19: `rect_divide_infinite_distances` records both slice and remainder component bits
  at negative and positive infinity from each of the four edges, for an ordinary rectangle,
  `infinite`, and a NaN-width rectangle. This distinguishes clamping to zero or the extent
  from arithmetic that propagates infinity or NaN.
- U7, U9, U11 and U13–U19: the `rect_nonfinite_*` public probes use a negative-infinite
  or NaN origin coordinate on each axis, with finite extents. They also test a finite
  fractional origin with positive or negative infinite extent on each axis. Classification,
  derived dimensions and coordinates, standardized components, integral, inset, offset,
  union, intersection, both containment predicates, intersection predicate and division
  are recorded independently. Binary rectangle operations test both operand orders with
  ordinary overlapping or displaced rectangles, null and infinite. These inputs distinguish
  propagation of the exceptional component from canonicalization and ordinary edge arithmetic.
- U20: `cgpoint_nonfinite_equality` and `cgsize_nonfinite_equality` record `==` and
  `equalTo(_:)` for matching and opposite-signed infinities on both axes, and matching
  second components that are both NaN or one NaN and one finite. Their corresponding `*_nonfinite_hash` probes compare
  hashes against hashes formed by combining the two components in order, in the same process.

- U19: `rect_divide_infinite_distances` confirms the existing distance comparisons for all
  four edges: negative infinity clamps to zero, positive infinity clamps to a numeric
  extent and survives unchanged when the selected extent is NaN.
- U7 and U9: `rect_nonfinite_classification` records false for all three classifications
  on each of the eight inputs. `rect_nonfinite_derived` records positive infinite dimensions
  for both signs of infinite extent. A negative infinite extent moves the minimum to
  negative infinity and produces positive quiet NaN for both center and maximum.
  `rect_nonfinite_standardized` records the corresponding standardized dimensions and origins.
- U11: `rect_nonfinite_integral` records positive quiet NaN extent when the rounded
  minimum and maximum are both negative infinity, or when the maximum is NaN from a
  negative infinite source extent. The unaffected axis rounds outward as usual.
- U13 to U18: `rect_nonfinite_offset`, `rect_nonfinite_inset`, `rect_nonfinite_union`,
  `rect_nonfinite_intersection`, `rect_nonfinite_contains_point`, `rect_nonfinite_contains_rect`
  and `rect_nonfinite_intersects_rect` agree with the existing standardized arithmetic,
  numerical-edge extrema and predicate comparisons on the tested inputs. For example,
  union of the negative-infinite-origin rectangle and the ordinary rectangle has infinite
  extent on the affected axis, while intersection is null in both orders. Point containment
  rejects all tested points with negative-infinite or NaN origin receivers and accepts
  the interior point for positive-infinite extents.
- U19: `rect_nonfinite_divide` returns two canonical nulls for either stored origin
  coordinate equal to negative infinity, even though `isNull` is false. NaN origins
  and infinite extents with finite stored origins follow the ordinary division arithmetic.
  The maximum-edge slice of a negative-infinite extent has a positive quiet NaN cut
  coordinate. The target uses positive quiet NaN for these invalid infinite sums and
  for integral's invalid infinite differences, preserving the oracle's recorded sign bit.
- U20 and U21: `cgpoint_nonfinite_equality`, `cgsize_nonfinite_equality`,
  `cgpoint_nonfinite_hash` and `cgsize_nonfinite_hash` confirm component equality
  (matching infinities compare equal, opposite infinities and NaNs compare unequal),
  and component hashing in stored order for both types.

### Non-finite rectangle interaction oracle answers

- U15, U16 and U18: `rect_nonfinite_paired_union`, `rect_nonfinite_paired_intersection`,
  `rect_nonfinite_paired_contains` and `rect_nonfinite_paired_intersects` test the ordered
  Cartesian product of eight rectangles with negative-infinite or NaN origins or either
  sign of infinite extent, including self-pairs and pairs differing in finite origin or
  size. The matrix is repeated with the axes exchanged. Union and intersection record
  component bits to distinguish NaN propagation, its sign, and canonical null results.
- U13, U14 and U19: `rect_nonfinite_distances_offsetBy`, `rect_nonfinite_distances_insetBy`
  and `rect_nonfinite_distances_divide` take the same non-finite receivers and exercise
  negative infinity, positive infinity, NaN and finite distances. Offset and inset move
  the exceptional axis, and division records both rectangles from all four edges.
  These include offsetting a negative-infinite origin by positive infinity and
  subtracting an infinite distance from an infinite extent.
- U9 and U11: `rect_combined_nonfinite_derived`, `rect_combined_nonfinite_standardized`
  and `rect_combined_nonfinite_integral` record the bit patterns when an axis has both
  a negative-infinite origin and positive-infinite extent. The paired and distance-taking
  probes also include these two-axis variants, and `rect_combined_nonfinite_contains_point`
  records their point containment. The paired operations test these receivers against
  ordinary rectangles, null and infinite in both orders.
- U20 and U21: `rect_nonfinite_paired_equality` records `==` and `equalTo(_:)` over
  the same ordered matrix. In particular, two negative-infinite extents with different
  finite origins can be distinguished by stored components but can have the same
  standardized components. `rect_nonfinite_standardized_hash` compares each hash with
  hashes of the stored components, the standardized components and the standardized
  rectangle, and compares the hashes of that negative-infinite extent pair.

- U15 and U16: the paired union and intersection goldens record positive quiet NaN
  when the chosen minimum and maximum on an axis are both negative infinity.
  Numerical extrema ignore a single NaN endpoint. The paired containment and
  intersection predicates agree with the existing inclusive containment and
  separation comparisons, including the false containment and true intersection
  of the combined negative-infinite-origin and positive-infinite-extent rectangle
  with itself.
- U13, U14 and U19: the distance-taking goldens record positive quiet NaN for invalid
  infinite sums and differences, including the origin when offsetting negative
  infinity by positive infinity, and the extent when insetting or dividing an
  infinite extent by positive infinity. The arithmetic helpers apply the same rule
  across both axes and operations, preserving input NaNs through ordinary arithmetic.
- U9 and U11: the combined derived and integral probes confirm positive quiet NaN
  for the affected center, maximum and integral extent. Standardization retains
  the negative-infinite origin and positive-infinite extent.
- U20 and U21: the paired equality goldens confirm equality of the standardized
  components, including the two negative-infinite extents with different finite
  origins and the corresponding combined rectangle. The standardized hash probe
  confirms hashes of the standardized components and matching hashes for that pair,
  with stored-component hashes differing for the tested negative-infinite extents.

### Additional finite operand oracle answers

- U11: `rect_integral_fractional_empty` records (-2, 2, 1, 1) for the
  rectangle at (-1.25, 2.75) with both extents zero. Rounding each edge
  outward produces nonzero extents even for this degenerate input.
- U13: `rect_offset_reversed_rounding` uses origin (0.1, 0.1), size (-0.7, -0.7)
  and offset (0.3, 0.3). Both origin components have bits `bfd3333333333333`
  and both extent components have bits `3fe6666666666666`, agreeing with
  standardizing before translation. Holdout coverage
  also samples this operation with alternate finite fractional inputs.
- U17 and U18: `rect_point_contains_reversed_rounding` and
  `rect_contains_reversed_rounding` compare points and rectangles at the
  computed standardized far edge and the original origin. These differ
  after rounding the standardized origin and adding the positive extent.
  The point results are true immediately below the computed edge, false at
  that edge and false at the original origin. The rectangle results are true
  when the far edges equal the computed edge and false when they equal the
  original origin. Both predicates agree with the standardized far edges.

### Finite degenerate rectangle pairs oracle answers

- U16 and U18: the probes distinguish whether intersection, intersection predicates and
  rectangle containment treat empty receivers and arguments symmetrically, and
  whether coincident empty rectangles or an empty rectangle on an ordinary
  rectangle's edge intersect. The documentation [Secs] defines the predicate
  in terms of a non-null intersection, while the earlier touching tests use
  nonempty operands. `rect_intersects_degenerate_edges`,
  `rect_intersection_degenerate_edges` and `rect_contains_degenerate_edges`
  record each operation independently in both orders. The pairs, in order,
  use an interior vertical segment, two zero rectangles, vertical segments
  on the minimum and maximum x edges, horizontal segments on the minimum
  and maximum y edges, a point at the minimum corner, and two overlapping
  collinear vertical segments. Intersection returns the shared rectangle in
  all eight pairs, in both orders. The intersection predicate returns false
  for the segments on the maximum x and y edges only. It returns true for
  coincident zero rectangles, the minimum corner and overlapping collinear
  segments. This agrees with treating equal minimum coordinates as overlapping
  on that axis even when the extent is zero, and otherwise excluding contact
  at a maximum edge. The predicate thus differs from [Secs] in the two
  maximum-edge cases. Containment is true in the forward order for the first
  seven pairs and in reverse order only for the coincident zero rectangles.
  The existing inclusive rectangle containment and intersection calculations
  agree with these results.
