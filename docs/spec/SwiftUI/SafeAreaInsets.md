<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/SafeAreaInsets

Spec memo for what adds to a view's safe area and what reaches back into it: `safeAreaInset(edge:alignment:spacing:content:)` on the four
edges, the three forms of `safeAreaPadding`, and `ignoresSafeArea(_:edges:)` with regions and edges. The rules of `ignoresSafeArea` that
earlier areas fixed are in [Layout](Layout.md) and [KeyboardSafeArea](KeyboardSafeArea.md) and are not repeated as open. What is left out is
in [the gaps file](../../known-gaps/SwiftUI/SafeAreaInsets.md).

## Scope

What must match is global frames, and the `safeAreaInsets` a `GeometryReader` reports, for views in a stack, a `List` and a `ScrollView`,
with the software keyboard up and down. The rules are to hold for any container. `ScrollView` is declared by
`SwiftUI/ScrollContainers`, not here, so its probes stand apart from the others. Single pixels are bounded by PROMPT.md §7.6, "Single pixels
in a line of an app". At most 40 public probes.

## Sources

Fetched 2026-12-24, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands
for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [inset.v] [inset.h] | S/view/safeareainset(edge:alignment:spacing:content:)-4s51l (vertical edges), S/view/safeareainset(edge:alignment:spacing:content:) (horizontal) |
| [pad] | S/view/safeareapadding(_:), S/view/safeareapadding(_:)-6nbmg, S/view/safeareapadding(_:_:) |
| [ignore] | S/view/ignoressafearea(_:edges:) |
| [SAR] | S/safearearegions |
| [HE] | S/horizontaledge, S/horizontaledge/set and pages of their members |
| [list] | S/view-layout |
| [bar] | S/view/safeareabar(edge:alignment:spacing:content:), S/view/ignoressafearea(_:edges:alignment:) (both later than what the area covers) |

The pages describe a later SDK than the pinned oracle (iOS 26.2); they write `ContentBuilder` for `ViewBuilder`. The declarations on the
target use `ViewBuilder`.

## Documented behavior

### safeAreaInset

- D1. With a `VerticalEdge` it shows the content above or below the modified view; with a `HorizontalEdge`, beside it [inset.v] [inset.h].
- D2. The modified view is inset from the edge by the content's height (vertical) or width (horizontal), and the result's safe area grows by the
  same amount [inset.v] [inset.h].
- D3. The content is anchored to that edge of the parent. `alignment` places it along the other axis: a `HorizontalAlignment` for the top and
  bottom, a `VerticalAlignment` for leading and trailing; the default is `.center` [inset.v] [inset.h].
- D4. `spacing` is extra distance between the two views; `nil`, the default, means a default spacing whose value is not given [inset.v] [inset.h].
- D5. The pages' examples use it on a scroll view, with a bar at the bottom and at the leading edge, and `spacing: 0` [inset.v] [inset.h].

### safeAreaPadding (iOS 17)

- P1. It adds fixed amounts to the safe area the view sees [pad].
- P2. The forms take `EdgeInsets`, one length for all edges, or an edge set (default all) with an optional length (default `nil`). No page says what
  `nil` stands for [pad].
- P3. The pages point to `safeAreaInset` for adding to the safe area by the size of a view [pad].

### ignoresSafeArea

- I1. It grows the view's safe area into the named regions at the named edges, both all by default, and proposes the larger size to the view. Edges
  not named stay [ignore].
- I2. Regions are `container`, `keyboard` and `all` [SAR].
- I3. A fixed-size view's alignment in the larger space follows the ignored edges, so says [ignore], which is a later SDK. The pinned oracle keeps a
  fixed view centered at its own size (below), and the oracle stands.

### HorizontalEdge

- H1. `leading` and `trailing`; which side each is depends on the user's locale. `HorizontalEdge.Set` has `leading`, `trailing`, `all` and
  `init(_:)`. The pages list `CaseIterable`, `Codable`, `Equatable`, `Hashable`, `RawRepresentable`, `Sendable` for the edge and `OptionSet` for the
  set [HE]. The raw type is not named; `Int8` follows `VerticalEdge` ([ListStyling](ListStyling.md)) and is for a compile probe.

## Already recorded by other areas

These are cited, not probed again.

- [Layout](Layout.md) (`SwiftUI/Layout/safe_area_edges`, `safe_area_fixed_edges`, `safe_area_stack_edge`, `safe_area_padding`,
  `safe_area_frame_inside`, `safe_area_frame_outside`, `safe_area_regions`): `ignoresSafeArea` extends a view only at safe edges it touches, and a
  fixed view stays centered at its size. `safe_area_geometry_comparison`: a reader outside the modifier is 402 by 778 and the extended child 402 by
  874. Here `safe_area_padding` is about ordinary `padding`, not `safeAreaPadding`.
- [KeyboardSafeArea](KeyboardSafeArea.md) (app recordings): on the 402 by 874 screen the keyboard takes 335 points from the bottom; `.keyboard` and
  `.container` are ignored separately (its K1–K8).

## Probing notes

- Read frames of the modified view and of the inset content, and `safeAreaInsets` from a `GeometryReader` behind each. A flexible color shows
  the size offered; a fixed 100 by 60 color shows the alignment.
- The device's portrait insets are 62 and 34 and none at the sides, so horizontal edges show only what the modifiers add.
- The keyboard is raised by a focused text field (`becomeFirstResponder` or `@FocusState`). Whether it appears in the probe host is not known;
  where it does not, the probe cannot tell the answers apart and the point stays for an app recording.
- A probe that names `ScrollView` is kept in its own probe, named `scroll_...`, so that the rest builds without it.

## Unspecified: confirm with a probe

### Placement and size of an inset

- U1. A bottom and a top inset of a fixed height on a flexible root: whether the content lies inside the safe area against its edge (bottom at 840) or
  reaches the screen's edge (874); and whether a flexible color or a background style in the content extends into the 34 or 62 points beyond.
- U2. The proposal to the content: its size when it is flexible in the inset's dimension (all of the space, half of it, or its ideal size), and in the
  other dimension the modified view's width, the safe area's width or nothing.
- U3. The modified view: whether its frame shrinks by the content's size, or keeps its frame and only reports a larger `safeAreaInsets`. Compare a
  flexible color, a reader, and a fixed view's center.
- U4. A fixed 100 by 60 modified view in the full screen: whether the content stands at the screen's safe edge or next to the view, what the result's
  frame is, and whether `alignment` is measured against the view or against the space offered.
- U5. `alignment` `.leading`, `.center`, `.trailing` with content narrower than the view, and content wider than the view; for the side edges `.top`,
  `.center`, `.bottom`.
- U6. `spacing`: what `nil` gives, beside a color and beside a `Text`, against `0` and `8`; whether it is added to the safe area together with the
  content; a negative value; and whether it remains when the content is an `EmptyView` or an `if` that is false.
- U7. Two insets on the same edge: whether the one nearer the view in the chain lies nearer the view or nearer the screen's edge. Insets on two
  opposite or two adjacent edges: which content gets the corner.
- U8. Leading and trailing with `layoutDirection` right to left.
- U9. An inset on a child in a `VStack` or `HStack` that does not touch the safe area's edge: whether the content takes space from that child alone,
  and whether the siblings move. On a child that touches it.
- U10. Content larger than the space: whether the modified view gets zero, and where the content overflows.

### safeAreaPadding

- U11. The amount of `safeAreaPadding()` and of `safeAreaPadding(.horizontal)` with no length: 16 as `padding`, or another value.
- U12. On a flexible root: whether the frame shrinks as under `padding` while a reader's insets grow, or the frame stays. Compare a flexible color, a
  fixed view and a reader, with one length, with `EdgeInsets` and with one edge.
- U13. Whether it adds to the device's inset (bottom 34 + 20) or takes the larger; two of them in a chain; a negative length.
- U14. On a child in the middle of a stack that touches no safe edge: whether it still insets by the amount.
- U15. Whether a background style or a flexible color with `ignoresSafeArea` inside it reaches over the padded strip, and with which of `.container`
  and `.keyboard`.

### ignoresSafeArea over added areas

- U16. `ignoresSafeArea` on the modified view inside an inset: whether it extends under the content to the screen's edge, stops at the content, or
  changes nothing; the same outside the inset modifier. The same two over `safeAreaPadding`.
- U17. Which region an added area belongs to: `.container`, `.keyboard` or neither, each compared with the other after an inset and after padding.
- U18. `ignoresSafeArea` on the inset content: whether a flexible content then reaches the screen's edge, and whether the modified view's inset changes.

### List

- U19. A bottom and a top inset on a `List`: whether its frame stays the whole screen with a larger `adjustedContentInset` (and the rows and offset
  that follow from it), or its frame shrinks. Values of `contentInset` and `adjustedContentInset` with and without the inset.
- U20. A leading inset and `safeAreaPadding(.horizontal, 20)` on a `List`: rows narrowed, list frame narrowed, or neither. `safeAreaPadding(.bottom)`
  against the bottom inset of the same height.

### Keyboard

- U21. With the keyboard up and a bottom inset: whether the content's bottom goes to the keyboard's top (539) and the view's inset is 335 plus the
  content's height; whether a content that ignores `.keyboard` stays at 840.
- U22. With the keyboard up and `safeAreaPadding(.bottom, 20)`: an inset of 355, of 335, or of 54.
- U23. With the keyboard up over a `List` with a bottom inset: its frame and `adjustedContentInset.bottom`.

### ScrollView (probes apart)

- U24. A bottom, a top and a leading inset on a `ScrollView`: the scroll view's frame, `contentInset`, `adjustedContentInset`, `contentOffset` and the
  first row's frame.
- U25. `safeAreaPadding` on a `ScrollView`, vertical and horizontal, against `padding` of its content: the same values.
- U26. `ignoresSafeArea` on a `ScrollView`: its frame and its adjusted inset; and on its content.
- U27. The keyboard up over a `ScrollView` with a bottom inset.

## Not probed

- A `NavigationStack` or `TabView` with an inset inside or outside it: the bars' places. Inset outside and inside a navigation stack, read by the
  content's and the bar's frames, would settle it.
- Body evaluation counts when the inset content changes size.
- Other screen sizes and landscape.
