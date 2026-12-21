<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/SolidColorViews

The latest target conformance run reported 460/476 PASS (16 FAIL), including
all sixteen ordinary-radius probes added for U25. Ordinary-size corner radii match the
oracle in the eight paired background and overflowing-child clipping geometries,
including fractional radii, with the existing renderer. U25 is resolved for the
sampled coverage. The remaining failures are confined to extreme positive finite radii.
`conformance/TARGET_AREAS.txt` already lists this area. All 398 baseline
probes pass, including the oversized-radius grids with ordinary view geometry.
The item leaves extreme and nonfinite radii outside its required range.

## Failing probes

The following table names the probes by their public golden basenames. Colors
are opaque red (1, 0, 0, 1), blue (0, 0, 1, 1) and white (1, 1, 1, 1).
Sample indices are zero-based. The target column reports differences printed
by the conformance judge, which limits the differences printed per probe.

| Probe | Oracle | Target |
|---|---|---|
| `radius_range_1e12_background`, `radius_range_1e16_background`, `radius_range_1e17_background`, `radius_range_1e18_background`, `radius_range_1e25_background`, `radius_range_1e37_background`, `radius_range_float_max_background`, `radius_range_float_midpoint_below_background` | All eight samples white | Red at samples 0 and 1, green component 0 at sample 2 |
| `radius_range_1e12_clip`, `radius_range_1e16_clip`, `radius_range_1e17_clip`, `radius_range_1e18_clip`, `radius_range_1e25_clip`, `radius_range_1e37_clip`, `radius_range_float_max_clip`, `radius_range_float_midpoint_below_clip` | Seven blue samples, then white | Red at sample 7 |

The positive cases expose loss of agreement with the unclamped rounded
contour model at extreme finite radii. All these probes and goldens are retained.

## Passing probes outside the required radius range

Each stem below names both its `_background` and `_clip` public probes.
The target judge reports agreement with their respective oracle goldens.

| Probe stems | Oracle and target sample pattern |
|---|---|
| `radius_nonfinite_nan`, `radius_nonfinite_positive_infinity` | Background all white, clip all four sampled child points blue |
| `radius_nonfinite_negative_infinity` | Background all white, clip three blue interior points and white exterior point |
| `radius_extreme_1000`, `radius_extreme_million`, `radius_range_1e8` | Background eight red points, clip seven blue then red |
| `radius_extreme_above_float_range`, `radius_extreme_greatest_finite`, `radius_range_float_midpoint`, `radius_range_float_midpoint_above` | Background eight white points, clip seven blue then white |
| `radius_range_negative_million`, `radius_range_negative_1e18`, `radius_range_negative_float_max`, `radius_range_negative_float_midpoint_below`, `radius_range_negative_float_midpoint`, `radius_range_negative_float_midpoint_above`, `radius_range_negative_greatest_finite` | Background three red then five white, clip three blue then five white |

See U21–U24 in the [spec memo](../../spec/UIKit/SolidColorViews.md) for the
observations. The earlier ordinary-radius item did not require further
extreme or nonfinite-radius probes. QuartzCore/CornerRadiusExtremes needs
additional probes to determine the transition and its dependence on geometry
(see the spec memo’s Not probed section).
