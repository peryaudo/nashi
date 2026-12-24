<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/CurveCoverage

The coverage of curved edges in a bitmap `CGContext`. The measurements are the goldens of
`CoreGraphics/EdgeCoverage`; probe names are relative to
`conformance/probes/CoreGraphics/EdgeCoverage/`, and the pages are those of its memo. The pages do
not say how a curve is cut or how its pixels are computed; `setFlatness(_:)`
(https://developer.apple.com/documentation/coregraphics/cgcontext/setflatness(_:)) only says
that a flatness sets how closely curves are followed.

## Rules

Each was chosen by comparing candidate models with every pixel of `b7_rounded_rect_opaque`,
`b9_circle_opaque`, `b17_rounded_clip_reference` and the two `u7_rounded_radii_*`, and then judged
on all the public probes. They are models that fit, not statements the oracle makes.

- R0 (cubics). The outlines are the cubics the path holds, with the quarter handle 0.5522847498 of
  `CoreGraphics/CGPath`. No other construction was needed.
- R1 (chords). In device space a cubic is halved at its midpoint parameter until neither
  component of P0 − 2·P1 + P2 and of P1 − 2·P2 + P3 exceeds 1/16 pixel. This gives 8 chords a
  quarter for radii 4 to 5.5 and, for radii 2 and 4, uneven chords. One sixteenth lies in the
  range (about 0.059 to 0.068) in which this test fits the five bitmaps equally.
- R2 (coverage). The byte of a pixel of a shape with a curve is the area of the chord polygon in
  it, in 256ths, rounded down, at most 255. Over the five bitmaps the model differs from the golden
  by 1 in 14 of their 1280 pixels and nowhere by more. Rounding 255 × area differs in 54 pixels.
  Rounding the chord ends to 1/64 pixel differs by up to 7.

Shapes with straight edges only keep the rules of the EdgeCoverage memo (U2–U6).

## Implementation

FreeType, the rasterizer of ADR-0253, renders a curved shape's chords at 64 times device
resolution in tiles of 32 pixels, and each sample counts as the middle of its step of 1/256 before
the average is rounded down. A tile that no chord enters is filled as wholly inside or outside.

## Left unexplained

`u13_circle_over_opaque_three_quarters` stays failing. At row 8, column 2 the circle's opaque
golden (`b9_circle_opaque`) has 120 where the chord area is 119.94 256ths, so R2 gives 119, and
the second translucent fill over it ends 2 bytes low in alpha. No rule of chord construction or
rounding tried gave every pixel of all five bitmaps.

## Probes that separate the candidates

These ask for what the rules above were not chosen from. The target passes all six without a
change to R0–R2. The counts below compare the model, with exact areas, with each golden.

| Probe | What its golden records against the candidates |
|---|---|
| `c1_circle_radius_60` | R1 and R2 differ by 1 in 23 pixels. A second-difference tolerance from 0.035 to 0.068 fits alike; 0.075 is off by up to 20, as is a test on the excess length of the control polygon |
| `c2_long_thin_ellipse` | By 1 in 26 pixels. A second-difference tolerance of 0.11 is off by up to 6, and tests on the control points' distance to the chord or on the excess length by 8 and 25 |
| `c3_circle_under_scale_four` | By 1 in 4 pixels: the cut is made in device space. Cutting in user space is off by up to 21 |
| `c4_quad_curve_fill` | By 1 in 1 pixel when the quadratic is cut as the cubic of the same shape. The same test on the quadratic's own second difference is off by up to 4 |
| `c5_inflected_cubic_fill` | By 1 in 3 pixels. A tolerance from 0.05 to 0.068 fits to 1; 0.045 and 0.075 are off by 2 and 5 |
| `c6_rounded_rect_fractional_edges` | By 1 in 2 pixels. The straight edges of a curved shape take R2: at the edge covering 0.3 of a pixel the byte is 76, where 255 × 0.3 rounds to 77 |

With `c5_inflected_cubic_fill` and the five bitmaps R1 was chosen from, the second-difference
tolerance lies between about 0.059 and 0.068. Other tests with a like threshold (on each
component's deviation of the control points from the chord's thirds, or the Euclidean second
difference) still fit `c1` and `c2`.

## Not probed

- A cubic with a cusp or a loop: would need one filled cubic of each.
- A circle of radius 1, the small end of the flatness test: would need one whole opaque bitmap.
- Flatness (`setFlatness(_:)`): would need B9 at flatness 0.1 and 5. It does not change the cut.
