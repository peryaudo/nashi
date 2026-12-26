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
- A style layer on a view inside a scroll view that touches the safe area (the memo's S4). Seen in sessions of the target alone, on a 402 by 874 screen: in a `ScrollView`, a pinned header,
  an unpinned header, a row of a `LazyVStack` and a view of a `VStack` are cut at the safe area's edge they lie across (y 62 or y 840), and one starting at y 840 or below it is not painted. A row
  of a plain `List` across y 840 is painted whole. The case `.safe` of `Sources/SwiftUI/Modifiers.swift` takes the scroll view's frame, without insets, for the screen. What iOS paints is asked by
  the `scrolled_*` probes (memo, "Scrolled content"), not yet recorded. Beyond them, open and not verified against the oracle: a scroll by a drag or during an animation, a horizontal or nested
  scroll view, pinned footers, the dark scheme, other list styles, and `overlay`.

## Public probes left failing

- `closure_input_updates`, `shape_state_updates`: wait for `ObservedObject`, which the target does not declare. Their updates (memo C6, H9) are not verified on the target.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/OverlaysAndBackgrounds.swift`:76: View.overlay(alignment:content:) and View.background(alignment:content:): the order of onChange(of:) actions written on the modified view and on the layer when one update changes both values.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/OverlaysAndBackgrounds.swift`:147: View.overlay(_:in:fillStyle:), View.background(_:in:fillStyle:) and View.overlay(_:ignoresSafeAreaEdges:) with LinearGradient, RadialGradient or AnyShapeStyle: the colors drawn and the rectangle the gradient is mapped to.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/OverlaysAndBackgrounds.swift`:42: overlay and background with AnyShapeStyle(.primary) or AnyShapeStyle(.secondary) in a button's label, a list's header or a dark navigation bar: the color drawn.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/OverlaysAndBackgrounds.swift`:52: overlay and background with .primary or .secondary under foregroundStyle(.tertiary), (.quaternary) or (.quinary): the color drawn.
