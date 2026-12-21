<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/CGPath

- 2026-12-19 (spec) `CGPath.typeID` (https://developer.apple.com/documentation/coregraphics/cgpath/typeid) has an `api-docs` entry and a compile probe (`docs/spec/CoreGraphics/CGPathInventory.md`) but is not declared in Nashi yet; its type `CFTypeID` has its entry in `api-docs/ImageIO.json`. The number it returns is not probed.
- 2026-12-18 (spec) The C functions that build and query paths (`CGPathAddArc`, `CGPathContainsPoint`, `CGPathEqualToPath` and the like) have no `api-docs` entry: their pages show an Objective-C declaration only, and the members of `CGPath` and `CGMutablePath` cover what they do (`docs/spec/CoreGraphics/CGPath.md`, "Scope").

- The target conformance run reports ProbeKit Recorder crashes on direct geometry values. The
  following probes now record numeric components in the same array format as their existing oracle
  observations. Their repaired sources await a fresh oracle run and target conformance judgment:
  - `rounded_initializer_empty`, `rounded_initializer_excess_both`, `rounded_initializer_excess_width`,
    `rounded_initializer_half_both`, `rounded_initializer_half_width`, `rounded_initializer_negative`,
    `rounded_initializer_negative_height`, `rounded_initializer_normal`, `rounded_initializer_null`,
    `rounded_initializer_transformed`, `rounded_initializer_zero_both`, `rounded_initializer_zero_height`,
    `rounded_initializer_zero_width`.
  - `rounded_mutable_empty`, `rounded_mutable_excess_both`, `rounded_mutable_excess_width`,
    `rounded_mutable_half_both`, `rounded_mutable_half_width`, `rounded_mutable_negative`,
    `rounded_mutable_negative_height`, `rounded_mutable_normal`, `rounded_mutable_null`,
    `rounded_mutable_zero_both`, `rounded_mutable_zero_height`, `rounded_mutable_zero_width`,
    `rounded_transformed`.
  - `tangent_acute`, `tangent_already_tangent`, `tangent_collinear_forward`,
    `tangent_collinear_reverse`, `tangent_empty`, `tangent_first_coincident`,
    `tangent_large_radius`, `tangent_negative_radius`, `tangent_obtuse`, `tangent_right_angle`,
    `tangent_right_turn`, `tangent_second_coincident`, `tangent_transform_scale`,
    `tangent_transform_singular`, `tangent_transform_translation`, `tangent_zero_radius`.
  - `single_move`, `stored_precision`, `transform_rounding_copy`, `transform_rounding_move`.
- `arc_radius_nan`, `arc_radius_infinite`, `relative_radius_nan`, and
  `relative_radius_infinite`: non-finite radii retain the recorded NaN elements, but the control
  and path box sizes and origins still differ. These are permitted non-finite gaps in this item.
