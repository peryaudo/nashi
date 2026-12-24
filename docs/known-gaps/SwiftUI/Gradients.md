<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Gradients

The behavior this area covers is in [the memo](../../spec/SwiftUI/Gradients.md). The following has no declaration on the target. Pages read 2026-12-23: those in the memo's table.

## Differences from the simulator

The ramp of a filled rectangle is the Oklab mix at its ends and in its middle and leaves it near dark values and near a zero channel
([the memo](../../spec/SwiftUI/Gradients.md), U28–U34). No rule for the difference was found from the dense recordings, so the target draws the Oklab mix
(PROMPT.md §7.6). Stroked shapes agree. Recordings of the filled ramps of more pairs of colors, of single-channel ramps between two levels above zero, or an
official source for the interpolation could settle it.

These public probes differ only by the ramp's colors. The sample with the largest difference, in levels of 255:

| Probe | Cell, sample, channel | Recorded | Target | Difference |
|---|---|---|---|---|
| `background_of_padded_view` | outer, 3, red | 26 | 44 | 18 |
| `button_label_foreground` | enabledInside, 2, red | 3 | 20 | 17 |
| `custom_path_bounds` | reaching, 2, red | 47 | 34 | 13 |
| `degenerate_linear_axis` | ramp, 0, green | 3 | 0 | 3 |
| `degenerate_radial_radii` | disc1, 2, red | 40 | 57 | 17 |
| `diagonal_axis_wide` | ramp, 5, red | 50 | 38 | 12 |
| `dynamic_stop_colors` | changing, 2, red | 1 | 16 | 15 |
| `erased_primary_inherits` | fore, 2, red | 1 | 16 | 15 |
| `erased_style_pixels` | directBack, 3, red | 6 | 26 | 20 |
| `erased_style_updates` | step 2 fill, 0, red | 11 | 29 | 18 |
| `gradient_state_updates` | linear, 2, red | 75 | 85 | 10 |
| `gradient_view_sizes` | fixed, 0, red | 31 | 17 | 14 |
| `inner_foreground_styles` | primary, 2, red | 1 | 16 | 15 |
| `irregular_stops_painting` | cell1, 3, red | 1 | 18 | 17 |
| `matches_core_graphics` | linear, 7, red | 19 | 7 | 12 |
| `mirrored_layout_direction` | naturalFill, 4, red | 1 | 14 | 13 |
| `points_outside_bounds` | linear, 0, blue | 66 | 56 | 10 |
| `radial_on_wide_frame` | disc, 4, red | 45 | 32 | 13 |
| `ramp_interpolation_space` | ramp0, 1, red | 47 | 34 | 13 |
| `safe_area_painting` | root, 5, red | 1 | 17 | 16 |
| `stack_foreground_mapping` | first_1, 0, red | 11 | 1 | 10 |
| `text_foreground_mapping` | linesAcross, 2, red | 36 | 58 | 22 |

The six dense probes record every pixel, the first and last included, where the recording is a blend with the white around the ramp that the target's capture
does not make. Each fails by that and by the ramp:

| Probe | Largest at the first or last column | Recorded, target | Largest elsewhere |
|---|---|---|---|
| `ramp_dense_black_white` | 70 | 70, 0 | 14 |
| `ramp_dense_white_black` | 70 | 70, 0 | 14 |
| `ramp_dense_black_red` | 70 | 70, 0 | 15 |
| `ramp_dense_other_width` | 47 | 47, 0 | 16 |
| `ramp_dense_three_stops` | 62 | 88, 26 | 8 |
| `ramp_dense_two_colors` | 74 | 78, 4 | 7 (only at x = 1 and 318) |

`fractional_frame_mapping` also fails at a hard edge inside a frame 81.5 wide: in cell `first`, sample 3, the recording has 52 and the target 85, and the next
sample 251 and 255. Its `ramp` cell differs by the ramp's colors. A capture of the same edge in two plain colors could settle whether the recorded blend
comes from the capture or from the gradient.

Review finding open, not verified against the oracle: whether the end columns and the hard edge above are coverage of the gradient fill. The blend at x = 0 is 69 for
black at width 320 (`ramp_dense_black_white`) and 47 at width 200 (`ramp_dense_other_width`), so two widths do not give a rule, and no golden records the end
column of a fill in a plain color. Shapes' goldens show the capture changing samples near painted edges
([Shapes](../../spec/SwiftUI/Shapes.md)). Recordings of the first and last columns of rectangles 320 and 200 wide filled with one color, and with a gradient at
further widths, would settle it. The target draws the edges as it draws those of any fill.

Of stops that coincide at 0 or 1, that the outer color continues past that end is not recorded; it follows D7 and U14's last color. A gradient of the stops
[red 0, green 1, blue 1] and one of [red 0, blue 0, green 1], sampled past both ends, would settle it.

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
