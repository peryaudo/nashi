<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/OverlaysAndBackgrounds

Spec memo for every form of `overlay` and `background`: a view, a content closure with alignment, a style, a style in a shape, the default background style, and the edges of the safe area that a style
ignores. General rules of size and place are in [Layout](Layout.md), the first observations of overlays and style backgrounds in [Appearance](Appearance.md), shapes and fills in [Shapes](Shapes.md).
What is left out is in [the gaps file](../../known-gaps/SwiftUI/OverlaysAndBackgrounds.md).

Answers cited by name below are public goldens; a bare probe name is one of `SwiftUI/OverlaysAndBackgrounds`.

## Scope

What must match is the global frame of the modified view, of the views layered on it and of their neighbors, the order of drawing and of preference values, and the color at sample points, for views at rest
and of ordinary sizes. At most 50 public probes for the forms, and at most 12 more for style layers inside scrolled content (S4).

## Sources

Fetched 2026-12-23, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [o.view] [o.content] | S/view/overlay(_:alignment:), S/view/overlay(alignment:content:) |
| [o.style] [o.shape] | S/view/overlay(_:ignoressafeareaedges:), S/view/overlay(_:in:fillstyle:) |
| [b.view] [b.content] | S/view/background(_:alignment:), S/view/background(alignment:content:) |
| [b.style] [b.default] | S/view/background(_:ignoressafeareaedges:), S/view/background(ignoressafeareaedges:) |
| [b.shape] [b.inset] | S/view/background(_:in:fillstyle:)-89n7j, S/view/background(_:in:fillstyle:)-20tq5 |
| [b.dshape] [b.dinset] | S/view/background(in:fillstyle:)-96bda, S/view/background(in:fillstyle:) |
| [bgstyle] [BackgroundStyle] | S/shapestyle/background, S/backgroundstyle |
| [bgstyle.mod] [bgstyle.env] | S/view/backgroundstyle(_:), S/environmentvalues/backgroundstyle |
| [article] | S/adding-a-background-to-your-view |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2). [o.view] and [b.view] are deprecated from 27.3; all other forms date from iOS 15.0. The pages print the closure's
builder as `ContentBuilder`; the declarations use `ViewBuilder`, the builder of the pinned SDK's time.

## Documented behavior

### All forms

- D1. An overlay is in front of the modified view, a background behind it. The modified view alone gives the layout of the result, unlike two children of a `ZStack` [o.view] [o.content] [b.content].
- D2. `alignment` places the layer in relation to the modified view; the default is the center [o.view] [b.view].

### A view and a content closure

- D3. The closure forms collect several views into an implicit `ZStack`, from back to front in the order listed: the last is frontmost [o.content] [b.content].
- D4. `alignment` of a closure form applies to that stack as one unit, not to each view: inside it the views stay centered on one another. A `ZStack` written inside with its own alignment places them
  within it, and several modifiers place several views each on its own [o.content] [b.content].
- D5. A background of the closure form is constrained to the size of the view it is attached to; a view that should extend into the safe area takes `ignoresSafeArea` itself [article].

### A style

- D6. The style is anchored to the bounds of the modified view, which include padding written before the modifier [o.style] [b.style].
- D7. It ignores the safe area insets at the edges of `ignoresSafeAreaEdges`, by default all; the empty set respects them at every edge [o.style] [b.style].
- D8. Its extent is limited to the view's container-relative shape, which `containerShape(_:)` sets [o.style] [b.style]. That modifier is not declared.
- D9. A style may be a color, a material, or a hierarchical style [o.style] [b.style]. The other declared styles, `LinearGradient`, `RadialGradient` and `AnyShapeStyle`, are those of
  [Gradients](Gradients.md) (its D12 to D15): a layer of the style form or of a shape form draws them as that memo and its oracle answers say.

### The default background style

- D10. `background(ignoresSafeAreaEdges:)` is the style form with the style `ShapeStyle.background` [b.default].
- D11. `ShapeStyle.background` is the style of backgrounds in the current context; its color depends on the platform and on dark appearance among other things [bgstyle] [BackgroundStyle].
- D12. `backgroundStyle(_:)` and `EnvironmentValues.backgroundStyle` (an optional `AnyShapeStyle`, iOS 16.0) replace that default within a view; `nil` restores it [bgstyle.mod] [bgstyle.env].
  Neither is declared (gaps file).

### A style in a shape

- D13. The shape is filled with the style and drawn in front (`overlay`) or behind (`background`) [o.shape] [b.shape] [b.inset].
- D14. `fillStyle` defaults to the nonzero winding rule with antialiasing [o.shape] [b.shape].
- D15. `background(in:fillStyle:)` is the same with the default background style [b.dshape] [b.dinset].
- D16. `background` has one overload for a `Shape` and one for an `InsettableShape`, with and without a style; `overlay` has one, for a `Shape` [o.shape] [b.shape] [b.inset] [b.dshape] [b.dinset].
  No page says the two overloads of `background` differ in behavior.
- D17. A shape made from another, as `Rectangle().inset(by: 10).stroke(lineWidth: 5)`, may be given; an inset and stroked rectangle then shows as an inset border [o.shape].
  `stroke(lineWidth:)` is not declared.

## Recorded by earlier areas

The window of these probes is 402 x 874 points with a safe area from y 62 to y 840.

- `SwiftUI/Appearance/overlay_flexible`, `overlay_small_alignments`, `overlay_large_alignments`: an overlay is proposed the size of the modified view, and the alignment places it without changing
  that view's frame. `overlay_padding_order`: the bounds at the modifier's place in the chain are used.
- `SwiftUI/Appearance/overlay_group_base`, `overlay_group_content`: an overlay on a `Group` leaves its members separate children of the stack; a `Group` as overlay is aligned as overlapping children.
- `SwiftUI/Appearance/overlay_preference_order`: the modified view's preference is reduced before the overlay's.
  `SwiftUI/Layout/background_preference_order`: the background's before the view's.
- `SwiftUI/Layout/background_large_alignment`, `background_small_alignment`, `background_multiple_children`, `background_padding_order`, `background_reader_child`: the frames of a view as background.
- `SwiftUI/Layout/overlay_group_modifiers`: a background on a `Group` in a stack is one for each member.
- `SwiftUI/Layout/background_overload`: `background(Color)` is the style form. `SwiftUI/Appearance/overlay_overload`: `overlay(Color)` and `overlay(Color, alignment: .center)` have different types.
- `SwiftUI/Layout/background_style_safe_area`, `safe_area_background`, `SwiftUI/Appearance/background_safe_area_edges`: a style behind a view does not change the frames of the view in front.

## Declarations

- Declared before: `overlay(_:alignment:)`, `overlay(_:ignoresSafeAreaEdges:)`, `background(_:alignment:)`, `background(alignment:content:)` and `background(_:ignoresSafeAreaEdges:)`.
- Added, trapping, in `Sources/SwiftUI/OverlaysAndBackgrounds.swift`: `overlay(alignment:content:)`, `overlay(_:in:fillStyle:)`, `background(ignoresSafeAreaEdges:)`, `background(_:in:fillStyle:)` twice and
  `background(in:fillStyle:)` twice. Each has an `api-docs` entry under `SwiftUI/View` with a compile probe `SwiftUI/OverlaysAndBackgrounds/compile_View_...`.
- The availability and `nonisolated` of the entry of `overlay(_:ignoresSafeAreaEdges:)` were filled in from [o.style].

## How to observe

- Mount in a hosting controller in a window. Take global frames by a `GeometryReader` with a `PreferenceKey`. Since a background is under test, take the frame of a layered view from a reader that is that view or
  lies in it, and compare with a neighbor.
- A style or a shape layer is no view and has no frame: take samples of the drawn pixels, as the `pixels_*` probes of [Shapes](Shapes.md) do (`drawHierarchy` into an sRGB bitmap of one pixel per point,
  `.sample` at offsets from a measured cell, at least a point inside or outside an edge). One sample inside and one outside each expected edge tells the extent.
- Use opaque, distinct colors, so that a sample tells which layer is frontmost. Give the colors by `Color(UIColor)` or the constants already declared.
- A flexible `Color` or shape used as a view shows its proposal; a shape layer that does not fill its bounds (`Circle` is not declared) can be told apart with `RoundedRectangle` or a `Shape` of the probe's own.

## Oracle answers

The items keep the names they had as open questions. Sample values within a few points of a painted edge are filtered in the oracle's one-pixel-per-point bitmap (values between the two colors, or a few
steps past one of them); the statements below rest on samples away from an edge and on frames.

### A content closure

- C1. The views are aligned as one stack of the size of their union, at `.center`, `.bottomTrailing` and `.topLeading`, over a smaller and a larger view (`closure_overlay_over_smaller`,
  `closure_overlay_over_larger`, `closure_background_over_smaller`, `closure_background_over_larger`).
- C2. A flexible view beside a fixed one takes, in each axis, the larger of the modified view's size and the fixed view's (`closure_flexible_proposal`).
- C3. An empty closure changes no frame (`closure_empty_content`). The view listed later is in front, in both modifiers (`closure_drawing_order`).
- C4. A closure on a `Group` of two views makes a layer for each member (`closure_on_group_members`). A `Spacer` in the closure is centered as in a `ZStack`; a written `HStack` lays its own children
  (`closure_spacer_and_stack`).
- C5. `reduce` sees the view's value before the overlay's two, and the background's two before the view's (`closure_preference_order`). `onAppear` of the layer runs before the view's, for both modifiers
  (`closure_appear_order`).
- C6. `closure_input_updates` records an evaluation of the layer for a change of the modified view's size in step 1 and none in step 2, one for each change of the layer's own input, and state in the layer
  kept throughout. The probe uses `ObservedObject`, which the target does not declare.
- C7. The view form and the closure form of a `Text` give equal frames (`closure_text_against_view_form`).

### A style

- S1. The layer has the bounds at the modifier's place in the chain (`style_overlay_extent_padding`, `style_background_extent_padding`), over the content for `overlay` and under it for `background`
  (`style_against_content`).
- S2. A view touching the top or bottom of the safe area is extended into the unsafe strip by the default edges and by the set naming that edge, not by `[]` or the opposite edge
  (`style_overlay_top_edges`, `style_overlay_bottom_edges`, `style_background_top_edges`, `style_background_bottom_edges`). A view 1 point away is not extended (`style_one_point_from_top`).
- S3. In the portrait window, under `.leading`, `.trailing` and all, a full-width view is colored to both ends and a view inset by 20 points from each side is not extended (`style_side_edges`).
- S5. `.primary` and `.secondary` draw as `UIColor.label` and `.secondaryLabel` in both schemes (`style_hierarchical_schemes`). The rest is from `style_hierarchical_under_foreground`, in both
  schemes. Under `foregroundStyle` of a color, a translucent one and `Color.red` (as `UIColor.systemRed`) included, they draw as that color and as that color at half its opacity. Under
  `foregroundStyle(.secondary)` they stay `label` and `secondaryLabel`. In a button's label they are the tint, `systemBlue`, and its half. In a list's header they are `secondaryLabel` and
  `tertiaryLabel`.
- S6. A style layer on a `Group` is one for each member (`style_on_group_members`).
- S7. A style layer adds no view to the snapshot (`style_snapshot_without_views`).
- S8. A translucent color blends with what is behind it (`style_translucent_blend`).

### The default background style

- B1. White in the light scheme and black in the dark one, as `UIColor.systemBackground` (`default_background_schemes`).
- B2. The same in a `List` row, whose own color differs in the dark scheme (`default_background_in_list_row`).
- B3. It extends into the safe area as `.white` does (`default_background_safe_edges`).

### A style in a shape

- H1. The shape is given the bounds of the modified view, padding written before included (`shape_given_bounds`).
- H2. A shape layer does not extend into the safe area (`shape_safe_area_top`).
- H3. `path(in:)` gets a zero origin and a size rounded to pixels (`shape_path_rectangle`).
- H4. A path reaching outside the rectangle is drawn there (`shape_reaching_outside`).
- H5. `eoFill` leaves the middle of two nested rectangles unfilled; the default fills it (`shape_fill_rules`).
- H6. `background(in:)` draws white in the light scheme and black in the dark one (`shape_default_style_schemes`).
- H7. A shape layer on a `Group` is one for each member (`shape_on_group_members`).
- H8. No shape form changes a frame (`shape_forms_keep_frames`).
- H9. `shape_state_updates` records `path(in:)` in the first step and when the background's color changes, not when only the host is evaluated again. The probe uses `ObservedObject`.
- H10. An inset shape paints inside the inset (`shape_inset_argument`).

## Scrolled content (S4)

What a style layer paints on a view in a `ScrollView` or `List` that lies in, on or near the safe area's edges. The `scrolled_*` probes take the frames of the marked views and sample columns of the
window at least four points from every expected and measured edge. The view under test and the views before and after it each have a style background of their own color.

- K1. A view across y 840, or wholly beyond it, is painted past that edge in its own color, in a plain `VStack`, as a lazy row, as a pinned and an unpinned header
  (`scrolled_stack_bottom_at_rest`, `scrolled_lazy_row_bottom_at_rest`, `scrolled_unpinned_header_bottom_at_rest`, `scrolled_pinned_header_bottom_at_rest`, `scrolled_text_header_across_bottom`).
- K2. At the top, a view starting at y 62 leaves the strip above it white, and a view across y 62 or above it is painted there without covering the view before it (`scrolled_top_edge_at_rest`,
  `scrolled_top_edge_after_scroll_to`, `scrolled_pinned_header_stuck_and_pushed`). So S2 does not hold inside scrolled content.
- K3. A `List` row's layer ends with its frame, at the top and across y 840 (`scrolled_list_row_bottom_at_rest`).
- K4. The sets `[]`, `.top` and `.bottom` change nothing, and a view 100 wide across y 840 is not widened (`scrolled_edge_sets_and_limits`).

- K5. Nothing is painted below the frame. With clear views after it, a view ending at 830 or at 840, across 840 or beyond it leaves the window white under its own lower edge down to y 873, at
  rest and after `scrollTo`, in a plain `VStack`, as a lazy row, and as a pinned and an unpinned header; so does the header of text (the `clear*` cases of the four
  `scrolled_*_bottom_at_rest` probes of those containers and of `scrolled_text_header_across_bottom`).

So a style layer of scrolled content is painted in the frame of its view and nowhere else, and the target does that.

The `pushed_scroll_image_backdrop_plain` and `pushed_scroll_image_backdrop_clipped_ignoring` probes give a vertical `ScrollView` in a pushed destination with an inline title a resizable image background. Both record an upper region 170.8 points high and one `UIImageView` outside the navigation bar, at (−120, −166) in window coordinates, 642 by 332 points, with alpha 0.01. The same region and image geometry appear in the `List` navigation edge material. Applying `clipped` and `ignoresSafeArea` changes alpha values within the recorded subtree while leaving that image's frame and alpha the same. The walk counts private containers as well as public views.

## Not probed

- Materials and container shapes: not declared. Animated changes of a layer.
- The order of `onChange(of:)` actions written on the modified view and on a layer of the closure forms when one update changes both values: a probe with one input driving both, each action appending to one
  journal, for `overlay` and for `background`, tells the two orders apart.
- Taps on a layer: no probe can deliver a touch ([TouchEvents](../UIKit/TouchEvents.md)); see the table of [Appearance](Appearance.md#not-probed).
- A hierarchical style layer in a dark navigation bar: the target traps. The only toolbar placement declared is `.automatic`, and no probe of this area has established a measured cell in a toolbar item
  to sample from.
- A hierarchical style layer in the label of a disabled button, of a button under `tint` or under `foregroundStyle`, or in a list's header under `foregroundStyle`: the target traps. A sample of each
  level in each place would settle them.
- `.tertiary`, `.quaternary` and `.quinary` as the style of a layer, and `.primary` or `.secondary` under a gradient or under a level of a color: the target traps. A sample of each would settle them.
- The default background in a sheet, where `systemBackground` may be elevated.
- Style layers in scrolled content (S4): a `List` row with a clear row after it. Beyond the `scrolled_*` probes: a scroll by a drag or during an animation, a horizontal or nested scroll view, pinned footers, the dark scheme, other list
  styles, and `overlay`.
