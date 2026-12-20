<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Layout

The behavior this area covers is in [the memo](../../spec/SwiftUI/Layout.md). The following is not covered. Unless marked "declared", the name has no
declaration on the target. "Declared" here means that it traps when used.

## Left out by the item's goal

- Grids: `Grid`, `GridRow`, `LazyVGrid`, `LazyHGrid`, `GridItem`, and the grid modifiers. Also the lazy stacks.
- Custom layouts: `Layout`, `AnyLayout`, `VStackLayout`, `HStackLayout`, `ZStackLayout`, `ViewThatFits`, `ProposedViewSize`, `ViewSpacing`, `LayoutSubview`,
  `LayoutValueKey`.
- Alignment guides: `View.alignmentGuide(_:computeValue:)`, `AlignmentID`, `ViewDimensions`, `HorizontalAlignment.init(_:)`, `VerticalAlignment.init(_:)` and
  `combineExplicit(_:)`. How an explicit guide passes through nested stacks is therefore open too.
- Layout priority: `View.layoutPriority(_:)`.
- Text baselines: `VerticalAlignment.firstTextBaseline` and `lastTextBaseline` and the six `Alignment` members for them. They need text.

## Not named by the goal

- `Divider` (declared). Its entry is in this area because the area owns the type.
- `View.overlay(_:alignment:)` and `View.offset(x:y:)` (declared), which the first app uses; `View.overlay(alignment:content:)`.
- `View.fixedSize()` and `fixedSize(horizontal:vertical:)`, `position`, `scaledToFit()`, `scaledToFill()`, `aspectRatio(_:contentMode:)` for a `CGSize`,
  `safeAreaInset`, `safeAreaPadding`, `edgesIgnoringSafeArea(_:)`, `containerRelativeFrame`, `background(_:in:fillStyle:)`.
- The safe area of the keyboard while a keyboard is on screen.
- The drawn pixels of `Rectangle` and of a background: the area judges frames.

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: a size written to state that changes the same size.
- Non-finite and degenerate input: NaN or infinity as padding, spacing, width or ratio; a ratio of zero or below; a minimum above the maximum; a negative width or height.

## Members of this area's types without an entry

Read against the types' pages on 2026-12-20. The entries of these types are under `SwiftUI/<Type>`, which is not a target area, with `membersTranscribed` false on the type. What is
missing stays so until the type's own area is queued:

- `Alignment`: the six members for text baselines.
- `HorizontalAlignment`: `listRowSeparatorLeading`, `listRowSeparatorTrailing`, `init(_:)`, `combineExplicit(_:)`.
- `VerticalAlignment`: `firstTextBaseline`, `lastTextBaseline`, `init(_:)`, `combineExplicit(_:)`.
- `Edge`: `init(_:)` from an `Edge3D`, and `Edge.Corner`. `Edge.Set` has all its members.
- `EdgeInsets`: `init(_:)` from UIKit's directional insets, and `inset(by:edges:)`.
- `Rectangle`: the conformance to `RoundedRectangularShape` (iOS 26.0) and what it requires.

`ZStack.init(alignment:spacing:content:)` and `ZStackContent3D` are for visionOS alone, so the target does not need them.

`Rectangle.body` gives `EmptyView` on the target in place of `_ShapeView`, which has no page
([WitnessInventory](WitnessInventory.md)).

## Public probes awaiting compilation repairs

The final local layout judge printed 81/154 PASS and 73 FAIL. Every failure
was a Linux compile error; there is an oracle golden for each of the layout
probes below. These are pending probe-author repairs, rather than permitted
behavioral gaps.

The mixed literal expressions in `aspect_fill_tall`, `aspect_fill_wide`,
`aspect_fit_tall` and `aspect_fit_wide` infer an Any element on the target
compiler. The oracle recorded frames for three CGFloat ratios. An explicitly
typed array can express these ratios on both compilers.

The other probes use color constants that lack entries and declarations in
the target's Color inventory. The oracle recorded the layout frames and body
counts, or the overload comparison for `background_overload`. The target
compiler rejects the color members. The existing Color initializer from UIColor
can supply distinct colors for the same layout observations.

- aspect_fixed_child, aspect_nil_fixed
- background_large_alignment, background_multiple_children, background_overload,
  background_padding_order, background_preference_order, background_small_alignment,
  background_style_safe_area
- frame_maximum_siblings, frame_overflow_alignments, frame_padding_order, frame_width_fixed
- geometry_stack, grouped_children, hidden_siblings
- hstack_alignments, hstack_default_spacing, hstack_empty_children, hstack_explicit_spacing,
  hstack_flexibility_order, hstack_flexible_shares, hstack_fractional_children,
  hstack_mixed_shares, hstack_neighbor_preferences, hstack_overflow,
  hstack_spacing_after_color, hstack_spacing_after_framed, hstack_spacing_after_hidden,
  hstack_spacing_after_layered, hstack_spacing_after_nested, hstack_spacing_after_padded,
  hstack_spacing_after_reader, hstack_spacing_after_rectangle, hstack_spacing_after_spacer
- nested_stacks, optional_children, padding_composition, padding_sibling_spacing,
  rectangle_in_stack, right_to_left, safe_area_stack_edge
- spacer_cross_axis, spacer_default_sides, spacer_grouped, spacer_squeezed, spacer_unbounded
- update_hidden_state, update_insert_remove
- vstack_alignments, vstack_default_spacing, vstack_empty_children, vstack_explicit_spacing,
  vstack_flexible_shares, vstack_fractional_children, vstack_mixed_shares,
  vstack_neighbor_preferences, vstack_overflow, vstack_spacing_after_color,
  vstack_spacing_after_framed, vstack_spacing_after_hidden, vstack_spacing_after_layered,
  vstack_spacing_after_nested, vstack_spacing_after_padded, vstack_spacing_after_reader,
  vstack_spacing_after_rectangle, vstack_spacing_after_spacer
- window_resize, zstack_alignments
