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

## Oracle answers

Probe names are under `SwiftUI/SafeAreaInsets/`. Frames are on the 402 by 874 screen, whose safe area runs from 62 to 840.

### Placement and size of an inset

- U1. The content stands inside the safe area against its edge (a bottom bar ends at 840). A flexible color in it stays there; a background
  style in it reaches to the screen's edge (`inset_content_extends_into_margin`).
- U2. The content is offered the whole space in both dimensions, whatever its ideal size (`inset_flexible_content_proposal`), and what it
  takes along the edge's axis is taken from the modified view, down to zero.
- U3. The modified view shrinks by the content's size and the spacing, and reports that much more on that edge
  (`inset_vertical_flexible`).
- U4, U5. The result is as long as the view, the spacing and the content, and as wide as the wider of the two. The view is centered across it
  and the content is aligned to the view, not to the space offered, also when it is wider than the view (`inset_fixed_view_alignment`,
  `inset_alignment_narrow_and_wide`, `inset_leading_alignment`).
- U6. `nil` spacing is 8 beside a color (`inset_spacing_values`). A `Text` in the content above or below the view keeps, on either edge, the
  distance it has from a color above it in a `VStack` (U28).
  Spacing is part of what is added to the safe area, and a negative one reduces it. An `if` that is false keeps a written spacing and no
  other; a written `EmptyView` leaves the view no length at all (`inset_empty_content`). The target offers the content the space less the
  spacing, which is what makes the latter come out.
- U7. Of two insets on one edge the one applied first lies nearer the view. On adjacent edges the inset applied later takes the corner
  (`inset_two_on_one_edge`, `inset_opposite_and_adjacent_edges`).
- U8. Right to left, leading is the right side (`inset_horizontal_right_to_left`).
- U9. An inset on a child of a stack takes its length from that child alone, whether or not the child ends at a safe edge
  (`inset_on_child_of_stack`).
- U10. Content longer than the space leaves the view zero and the result longer than the space, centered in it. A view that so covers the
  safe length and more reports as its inset on such an edge its distance from the screen's edge, 1 point in the recording (`inset_oversized_content`).

### safeAreaPadding

- U11. Without a length it adds 16 (`padding_default_amount`).
- U12. The view is inset and sized as under `padding`, and reports the amount as safe area (`padding_forms_on_flexible_and_fixed`).
- U13. It adds to the device's inset, two add up, and a negative length adds nothing (`padding_accumulates_with_device`).
- U14. It insets a view in the middle of a stack too (`padding_on_middle_of_stack`).
- U15. The added strip is part of the `container` region: `ignoresSafeArea` of `.container` or `.all` reaches over it and on to the screen's
  edge, `.keyboard` does not, and a background style reaches over it (`padding_reached_by_background`).

### ignoresSafeArea over added areas

- U16. Inside an inset or padding modifier it leaves the frame of the modified view as it was; outside one it gives the modifier the whole
  screen, and the content then stands at the screen's edge (`ignores_inside_and_outside_inset`, `ignores_inside_and_outside_padding`,
  `ignores_edges_left_out`).
- U17. The frames of `ignores_region_of_added_area` are the same for both regions; which region an added area belongs to shows in U15.
- U18. On the inset content it leaves the frames as they were (`ignores_on_inset_content`).

### List

- U19. The list's frame shrinks, its scroll view stays the whole screen, and the added length is part of `adjustedContentInset`;
  `contentInset` stays zero (`list_vertical_inset`, `list_bottom_padding`).
- U20. At the sides the list's frame narrows and its rows with it, while the scroll view keeps the whole width and no side inset
  (`list_horizontal_added_area`).

### Keyboard

- U21. A bottom inset's content stands on the keyboard and the view's inset is 335 plus its height (`keyboard_bottom_inset`). Ignoring
  `.keyboard` outside the inset leaves the content at 840; ignoring it on the view inside leaves the view's frame as it was
  (`keyboard_ignores_over_inset`).
- U22. `safeAreaPadding(.bottom, 20)` gives 355 (`keyboard_bottom_padding`).
- U23. A list with a bottom inset has `adjustedContentInset.bottom` 385 (`keyboard_list_inset`).

### Text, containers and several views

- U28. A `Text` in a font other than the system's keeps, from a view that is not a text, its descender and a tenth of its size, the latter
  rounded up to a third of a point, above it; below it the same with the ascender less the capital height added. This holds at every whole size
  from 8 to 48 in BIZ UDGothic, and in insets at 12, 17 and 34 points on both edges (`inset_default_spacing_beside_text`). An earlier form of
  the probe named `LiberationSans` without registering it, and the Helvetica the oracle then gave held the same rule. The probe now registers
  the Liberation Sans test face for its second column. The system font keeps its own rule ([Text](Text.md), L9).
- U29. A `NavigationStack` or `TabView` inside an added area lays out from the screen's safe area: its content and bars stand where they
  would without the inset or padding, while its own frame is the narrowed one (`padding_accumulates_with_device`). The recordings are of
  the bottom edge; the target does the same on every edge.
- U30. Several views as inset content lie over each other as in a `ZStack`. A `Group` of two views under `safeAreaInset` or
  `safeAreaPadding` is stacked as its container stacks and inset as one view (`inset_on_child_of_stack`).

## Unspecified: confirm with a probe

### ScrollView (probes apart)

- U24. A bottom, a top and a leading inset on a `ScrollView`: the scroll view's frame, `contentInset`, `adjustedContentInset`, `contentOffset`
  and the first row's frame.
- U25. `safeAreaPadding` on a `ScrollView`, vertical and horizontal, against `padding` of its content: the same values.
- U26. `ignoresSafeArea` on a `ScrollView`: its frame and its adjusted inset; and on its content.
- U27. The keyboard up over a `ScrollView` with a bottom inset.

The goldens of the `scroll_` probes hold these; the target has no `ScrollView` yet.

## Not probed

- A `NavigationStack` or `TabView` inside a top or side inset.
- Several views of content with a leading, trailing, top or bottom alignment, and a `Group` inside an `HStack` or `ZStack`.
- Body evaluation counts when the inset content changes size.
- Other screen sizes and landscape.
- A spacing or a length that is not finite; the target traps.
- Baseline alignments on a side edge; the target traps.
