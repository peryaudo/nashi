<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/OverlaysAndBackgrounds

Spec memo for every form of `overlay` and `background`: a view, a content closure with alignment, a style, a style in a shape, the default background style, and the edges of the safe area that a style
ignores. General rules of size and place are in [Layout](Layout.md), the first observations of overlays and style backgrounds in [Appearance](Appearance.md), shapes and fills in [Shapes](Shapes.md).
What is left out is in [the gaps file](../../known-gaps/SwiftUI/OverlaysAndBackgrounds.md).

The oracle has not run for this area. Answers cited by name below are public goldens of earlier areas.

## Scope

What must match is the global frame of the modified view, of the views layered on it and of their neighbors, the order of drawing and of preference values, and the color at sample points, for views at rest
and of ordinary sizes. At most 50 public probes.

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
- D9. A style may be a color, a material, or a hierarchical style [o.style] [b.style].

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
  `background(in:fillStyle:)` twice. Each has an `api-docs` entry under `SwiftUI/View` with a compile probe `SwiftUI/OverlaysAndBackgrounds/compile_View_...`, still to be written.
- The availability and `nonisolated` of the entry of `overlay(_:ignoresSafeAreaEdges:)` were filled in from [o.style].

## How to observe

- Mount in a hosting controller in a window. Take global frames by a `GeometryReader` with a `PreferenceKey`. Since a background is under test, take the frame of a layered view from a reader that is that view or
  lies in it, and compare with a neighbor.
- A style or a shape layer is no view and has no frame: take samples of the drawn pixels, as the `pixels_*` probes of [Shapes](Shapes.md) do (`drawHierarchy` into an sRGB bitmap of one pixel per point,
  `.sample` at offsets from a measured cell, at least a point inside or outside an edge). One sample inside and one outside each expected edge tells the extent.
- Use opaque, distinct colors, so that a sample tells which layer is frontmost. Give the colors by `Color(UIColor)` or the constants already declared.
- A flexible `Color` or shape used as a view shows its proposal; a shape layer that does not fill its bounds (`Circle` is not declared) can be told apart with `RoundedRectangle` or a `Shape` of the probe's own.

## Unspecified: confirm with a probe

### A content closure

- C1. The frames of two views of different sizes in `overlay(alignment:content:)` over a smaller and over a larger view, at `.center`, `.bottomTrailing` and `.topLeading`: aligned as one stack whose size is
  the union of the two (D4), or each aligned on its own to the view.
- C2. The proposal such views get: the size of the modified view for each, or less for a flexible one beside a fixed one larger than the view.
- C3. An empty closure and one with an `if` that is false: size, frames and neighbors, against no modifier. Which view of two is frontmost, by a sample at their overlap (D3).
- C4. A closure with several views on a `Group` of two views in a stack: one layer for each member, or one for both. And `Spacer` or a fixed `HStack` in the closure: the stacked axis, or a `ZStack`'s.
- C5. The order in which `reduce` sees the values of two views of one closure, against the modified view's, for both modifiers; whether `onAppear` of the layer runs before or after the view's.
- C6. Evaluations of a view with its own `body` in the closure when only the modified view's input changes, and the reverse; whether state in the layer is kept when the modified view changes size.
- C7. `overlay(Text, alignment:)` against `overlay(alignment:) { Text }`: equal frames expected.

### A style

- S1. Extent by samples, on a view inside padding, before and after `padding` in the chain (D6); whether a style layer covers or is covered by the view's own content, for `overlay` and `background`.
- S2. A view touching the safe area's top or bottom edge, with the default edges, `[]`, `.top` alone and `.bottom` alone: samples in the unsafe strips at y < 62 and y > 840 tell which strips are colored.
  Also a view 1 point away from the edge: whether the style still extends.
- S3. A horizontal edge, in a portrait window with no side insets: nothing to extend. Whether `.leading` or `.trailing` alone reaches anything at the window's sides.
- S4. A style layer on a view inside a `ScrollView` or `List` cell that touches the safe area, if probed at all: whether it extends.
- S5. Which `.primary` and `.secondary` colors a style layer draws, in light and dark, and under `foregroundStyle` of a color (the hierarchy could follow the foreground or not).
- S6. A style layer on a `Group` in a stack: one for each member (two samples separated by the spacing) or one over the union (the gap is colored too).
- S7. Whether a tap or the structural snapshot changes: a UIKit view below the hosting view for a style layer, or none.
- S8. A translucent color over a colored view: the sample as the blend of both.

### The default background style

- B1. The sampled color of `background()` in light and in dark scheme (candidates: white and black, or a grouped or secondary system color).
- B2. The same inside a sheet or a `List` row: whether the color differs from the root's.
- B3. `background()` against `background(.white)` in frames and in the safe strips, to confirm D10's edges default.

### A style in a shape

- H1. The rectangle the shape is given: the bounds of the modified view, or another size. A shape of the probe's own that fills the rectangle it gets, or half of it, on a view of known size; samples inside
  and outside the view's edges.
- H2. Whether a shape layer extends into the safe area (there is no edges parameter): sample y < 62 behind a view touching the top, with `background(Color.red, in: Rectangle())` and `overlay`.
- H3. The path's rectangle in the shape's own coordinates: origin zero, and whether rounded to pixels for a fractional size (as `custom_shape_plain` of [Shapes](Shapes.md) records for a shape view).
- H4. A shape whose path reaches outside the rectangle: drawn outside the view's bounds or clipped. Also a stroked path's half width outside.
- H5. `FillStyle(eoFill: true)` against the default on a shape of two nested rectangles of the same direction: the sample in the middle. Whether `antialiased: false` changes an edge sample.
- H6. `background(in:)` against `background(.background, in:)` if probed with the same samples; the color of `background(in:)` in light and dark against `background()` (B1).
- H7. A layer on a `Group` in a stack: one shape for each member or one for both.
- H8. Frames of the modified view and neighbors with each shape form: equal to those without the modifier is expected (D1).
- H9. The evaluations of a shape's `path(in:)` owner when only the input of the modified view changes and its size does not; a change of the style or shape by state shows in the next sample.
- H10. A stroked shape as argument: `stroke(_:style:)` of [Shapes](Shapes.md) gives a view, not a `Shape`, so it cannot be passed. An inset shape (`Rectangle().inset(by: 10)`) can: samples 5 and 15 points inside the edge.

## Not probed

- Materials, gradients and container shapes: not declared. Animated changes of a layer.
- Taps on a layer: no probe can deliver a touch ([TouchEvents](../UIKit/TouchEvents.md)); see the table of [Appearance](Appearance.md#not-probed).
