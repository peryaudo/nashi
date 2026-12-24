<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Gradients

The behavior this area covers is in [the memo](../../spec/SwiftUI/Gradients.md). The following has no declaration on the target. Pages read 2026-12-23: those in the memo's table.

## Differences from the simulator

- The ramp of a filled rectangle is not the Oklab mix near dark values or near a zero channel ([U5](../../spec/SwiftUI/Gradients.md)). Public probes that sample
  such places are expected to fail beyond the tolerance, among them `ramp_interpolation_space`, `matches_core_graphics`, `custom_path_bounds`,
  `diagonal_axis_wide`, `radial_on_wide_frame`, `points_outside_bounds` and `irregular_stops_painting`. This was not measured: `make conform` refused to run
  (the table of `tools/gen-registry` was over 16 MiB).

## Without a page

- `ShapeStyle.linearGradient(_:startPoint:endPoint:)` and `radialGradient(_:center:startRadius:endRadius:)` taking a `Gradient`. The pages of these names declare the
  `AnyGradient` forms. An example in https://developer.apple.com/documentation/swiftui/shapestyle passes a `Gradient` to the radial one, but no page declares that form.
  `LinearGradient(gradient:…)` and `RadialGradient(gradient:…)` take a `Gradient`.

## Beside the goal

- `Gradient` as a `ShapeStyle` itself, and its conformance to `ScaleRange` of Charts.
- `Gradient.colorSpace(_:)`, `Gradient.ColorSpace`, `AnyGradient`, `Color.gradient`, and the `linearGradient` and `radialGradient` forms that take an `AnyGradient`.
- `AngularGradient`, `EllipticalGradient`, `MeshGradient`, the conic and elliptical members of `ShapeStyle`, materials, `ImagePaint`.
- `ShapeStyle.in(_:)`, `opacity(_:)`, `blendMode(_:)`, `shadow(_:)`, `resolve(in:)` and custom styles that implement it, and `body` of a `ShapeStyle` other than the two gradients.
- `UnitPoint`'s conformances to `Animatable`, `Encodable` and `Decodable`. Nothing of a gradient is animated.
- Hierarchical levels below the first of a gradient (`.secondary` over a gradient foreground).
- `foregroundColor(_:)` takes colors only.

## Traps on the target

- `Color.red` has no resolution, and `blue`, `green`, `orange` and the other system color names are declared and trap, also as stops of a gradient
  ([Shapes](Shapes.md)).
