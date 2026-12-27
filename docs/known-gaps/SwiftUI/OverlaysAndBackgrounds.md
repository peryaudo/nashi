<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/OverlaysAndBackgrounds

The behavior this area covers is in [the memo](../../spec/SwiftUI/OverlaysAndBackgrounds.md). The following is not covered. None of these names has a declaration on the target, unless marked "declared".
Pages read 2026-12-23: those in the memo's table, and their "see also" lists under https://developer.apple.com/documentation/swiftui.

## Members beside the goal

- The default background style and what replaces it: `ShapeStyle.background`, `BackgroundStyle`, `backgroundStyle(_:)`, `EnvironmentValues.backgroundStyle`.
  The forms of `background` without a style are declared and use that style without naming it.
- `containerBackground(_:for:)`, `containerBackground(for:alignment:content:)`, `ContainerBackgroundPlacement`, `EnvironmentValues.backgroundMaterial`.
- `presentationBackground(_:)` and `presentationBackground(alignment:content:)`; `containerShape(_:)`, so a style layer is limited only by the view's bounds; `zIndex(_:)`.
- The preference forms `overlayPreferenceValue` and `backgroundPreferenceValue` (see [ViewCore](ViewCore.md)); backgrounds of lists, rows, toolbars and scroll contents.

## Styles and shapes

- Materials, image paints and the other styles that are not declared. Gradients and `AnyShapeStyle` are declared and covered by [Gradients](Gradients.md), with its gaps.
- `.primary` and `.secondary` in the places the memo lists under "Not probed", and `.tertiary`, `.quaternary` and `.quinary` as the style of a layer: they trap.
- `Circle`, `Capsule`, `Ellipse` and `stroke(lineWidth:)`, which the pages use in examples (see [Shapes](Shapes.md)).

## Not observed

- A layer under an animation, and a tap on a layer.
- What `FillStyle(antialiased: false)` changes at an edge: probes sample no anti-aliased edge (R24).
- The oracle's one-pixel-per-point bitmap of `drawHierarchy` holds filtered values near a painted edge, and the target's holds the flat colors. Probes sample at least four points from an edge.
- Style layers in scrolled content (the memo's S4), beyond what the `scrolled_*` probes ask, not verified against the oracle: a `List` row with a clear row after it, a scroll by a drag or during
  an animation, a horizontal or nested scroll view, pinned footers, the dark scheme, other list styles, `overlay`, gradients, and `ignoresSafeArea` on a view (not a style layer) in scrolled
  content, which the target still cuts at the scroll view's edges.

## Public probes left failing

- `closure_input_updates`, `shape_state_updates`: wait for `ObservedObject`, which the target does not declare. Their updates (memo C6, H9) are not verified on the target.
- `pushed_scroll_image_backdrop_plain` and `pushed_scroll_image_backdrop_clipped_ignoring`: both recordings walk 31 views, including one image view. The target walks 16 and 17 views respectively, including two image views in each case. The walk combines private containers with public views and gives no role for either image. The target uses its existing navigation edge material representation. A comparison that records the children of the scroll viewport separately from the rest of the window would distinguish the edge material from unrelated image views.
- `scrolled_bottom_edge_after_scroll_to`, `scrolled_list_rows_after_scroll_to`, `scrolled_pinned_header_stuck_and_pushed`: scroll position and built rows, not painting; the colors agree wherever the
  frames do. No rule found gives these recordings.
  - `scrollTo` with `.bottom` to an unbuilt row of a lazy stack after a row 900 high (`lazy900`, `pinned900`, `unpinned900`): iOS records the first row at y 16; the target scrolls to the row, which
    puts the first one at y -80. The offset at several heights of the first row would settle it.
  - The same probe's `lazy830`, `pinned830`, `unpinned830`: the target keeps the frame of a row built while the jump was laid out unseen, which iOS does not report. The `onAppear` and
    `onDisappear` calls of each row during a jump would settle it.
  - A `List` of rows 130 high after `scrollTo` with `.center`: iOS shows `row12` to `row18`, the target `row9` to `row16`. The offset for several targets and row heights would settle it.
  - `scrollTo("row7", anchor: .top)` under a pinned header 40 high: iOS puts the row at y 80, the target at y 62; with a header 60 high, or to `row3`, both put it at y 62. More targets and header
    heights would settle it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/OverlaysAndBackgrounds.swift`:76: View.overlay(alignment:content:) and View.background(alignment:content:): the order of onChange(of:) actions written on the modified view and on the layer when one update changes both values.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/OverlaysAndBackgrounds.swift`:147: View.overlay(_:in:fillStyle:), View.background(_:in:fillStyle:) and View.overlay(_:ignoresSafeAreaEdges:) with LinearGradient, RadialGradient or AnyShapeStyle: the colors drawn and the rectangle the gradient is mapped to.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/OverlaysAndBackgrounds.swift`:42: overlay and background with AnyShapeStyle(.primary) or AnyShapeStyle(.secondary) in a button's label, a list's header or a dark navigation bar: the color drawn.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/OverlaysAndBackgrounds.swift`:52: overlay and background with .primary or .secondary under foregroundStyle(.tertiary), (.quaternary) or (.quinary): the color drawn.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Modifiers.swift`:257: background(_:ignoresSafeAreaEdges:) on a view in a ScrollView or List that lies at or across the safe area's edge under a navigation bar, a tab bar, a bottom toolbar or the keyboard: whether the color is painted only in the view's frame, as the target does.
