<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/EdgeCoverage

`make conform FILTER=CoreGraphics/EdgeCoverage` judged the Nashi target at 36/56 PASS
(20 FAIL). All antialiasing controls and straight-edge probes pass. The remaining
public probes are the curved-edge gaps allowed by EdgeCoverageOnTarget. The same
failures and maxima were observed after the review changes to straight-edge rasterization
and bounded span accumulation. The table
reports the largest absolute difference in any recorded RGBA byte (divide by 255
for normalized samples), computed from the public result and golden for each probe.

| Probe | Maximum byte difference |
|---|---:|
| `b7_rounded_rect_opaque` | 13 |
| `b8_rounded_rect_half` | 6 |
| `b9_circle_opaque` | 22 |
| `b10_circle_half` | 11 |
| `b11_rounded_clip_opaque` | 16 |
| `b12_rounded_clip_half` | 8 |
| `b13_rounded_clip_shared_edge` | 6 |
| `b14_half_circle_over_rect` | 9 |
| `b15_half_over_same_circle` | 27 |
| `b16_half_circle_over_full` | 11 |
| `b17_rounded_clip_reference` | 16 |
| `u7_rounded_radii_2_4` | 11 |
| `u7_rounded_radii_4_2` | 11 |
| `u8_circle_explicit_path` | 22 |
| `u12_shared_edge_wide_clip` | 5 |
| `u12_shared_edge_wide_shape` | 9 |
| `u13_circle_over_opaque_three_quarters` | 29 |
| `u13_circle_over_opaque_three_tenths` | 25 |
| `u14_repeated_translucent_three_quarters` | 26 |
| `u14_repeated_translucent_three_tenths` | 12 |

These probes await the curve construction, subdivision and edge rasterization
rules left open by U7 and U8 in the EdgeCoverage memo. The coverage differences
also affect shared clips and compositing over earlier fills.

`small_filled_ellipse_block`, the alpha block of a 7 by 7 ellipse, awaits the same rules; it has no
golden yet.
