<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Gradients

Spec memo for `CGGradient` and the two methods of `CGContext` that paint one (PROMPT.md §7.6).
The target implements them in `Sources/CoreGraphics/CGGradient.swift` and
`GradientDrawing.swift`; what differs is in
[the known gaps](../../known-gaps/CoreGraphics/Gradients.md). Documentation statements are
own-words summaries of the cited pages. Public oracle goldens are recorded for this area, and
the answers to U1–U34 below cite those observations.

## Sources

Fetched 2026-12-18 from developer.apple.com, at most one page per second (for the reference pages,
their DocC data under `https://developer.apple.com/tutorials/data/documentation/...`). `G` stands for
`https://developer.apple.com/documentation/coregraphics/cggradient`, `O` for
`https://developer.apple.com/documentation/coregraphics/cggradientdrawingoptions`, `C` for
`https://developer.apple.com/documentation/coregraphics/cgcontext`.

| Tag | Page |
|---|---|
| [G] | G |
| [comp] | G/init(colorspace:colorcomponents:locations:count:) |
| [cols] | G/init(colorsspace:colors:locations:) |
| [hdr] | G/init(headroom:colorspace:colorcomponents:locations:count:), G/contentheadroom (declarations only, no text) |
| [tid] | G/typeid |
| [O] | O, O/init(rawvalue:) (a declaration only) |
| [before] | O/drawsbeforestartlocation |
| [after] | O/drawsafterendlocation |
| [lin] | C/drawlineargradient(_:start:end:options:) |
| [rad] | C/drawradialgradient(_:startcenter:startradius:endcenter:endradius:options:) |
| [Qgr] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_shadings/dq_shadings.html (the archived Quartz 2D Programming Guide, chapter on gradients) |

What this memo says of bitmap contexts, clips, transforms and blending comes from
[BitmapContext.md](BitmapContext.md) and its goldens, and of colors and their conversion from
[CGColor.md](CGColor.md).

## Scope

The entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/Gradients"`: `CGGradient`
with all the members its page lists and `CGGradientDrawingOptions` with all of its members. The
behavior of `CGContext.drawLinearGradient(_:start:end:options:)` and
`CGContext.drawRadialGradient(_:startCenter:startRadius:endCenter:endRadius:options:)` is specified
here too; their entries are in `CoreGraphics/CGContext` ([CGContext.md](CGContext.md)) and name the
compile probes written here.

- `CGShading`, `CGFunction` and `drawShading(_:)` belong to `CoreGraphics/Shading`.
- The C functions `CGGradientRetain` and `CGGradientRelease`, which [G] refers to, have no Swift
  declaration there and no entry. `SendableMetatype`, listed by [O], has none either, as in the
  other areas.
- `rawValue` of the options has no page of its own (404 on 2026-12-18). Its entry cites the page of
  the `RawRepresentable` requirement, https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property,
  with the type that [O] gives for `init(rawValue:)`.
- [hdr] states iOS 26.0, which the pinned iOS 26.2 runtime (`oracle/ORACLE_ENV.json`) has. These are
  the only two entries newer than iOS 2.0; a probe may need an availability condition for them.
- Availability is what each page states. [G], [O] and the pages of the options give no versions, so
  their entries have none; tvOS is left out where its version is missing.

**Names.** The first label of the two older initializers differs: `colorSpace:` with components,
`colorsSpace:` with colors. The color array is a `CFArray` of `CGColor`, so Swift code passes
`[...] as CFArray`. Both locations parameters are optional pointers. Neither drawing method has a
default for `options`; `[]` asks for no extension.

**Compile probes.** Each entry names its probe in `compileProbe`; the conformances of a type share
the probe `compile_conformances_<Type>`.

## Documented behavior

Creation
- D1. A gradient has a color space, two or more colors and a location for each. Any color space
  serves but a pattern or an indexed one. [G] [comp] [cols]
- D2. Both older initializers are failable; the pages do not say when they give `nil`.
- D3. With components, the array holds `count` colors one after another, each with the components of
  the space followed by alpha. [comp] [Qgr] (The first page speaks of the number of components
  of the space, and its example counts alpha among them: 8 values for two RGBA colors.) Components
  are between 0 and 1. [G] [Qgr]
- D4. With colors, each color is converted to the given space if it is in another one, and the
  gradient is drawn in that space. Without a space they are converted to generic RGB. [cols] The
  guide says that iOS has no generic RGB space and names device RGB in its place. [Qgr]
- D5. Locations lie in 0...1, ends included, as many as there are colors. Where 0 or 1 is not among
  them, the color nearest to that end serves for it. [comp] [cols]
- D6. Without locations, the first color is at 0, the last at 1 and the others at equal steps
  between them. [comp] [cols]
- D7. The geometry is not part of the gradient, so one object can be drawn any number of times,
  linearly and radially. [Qgr]

Linear drawing
- D8. Location 0 falls on the start point, location 1 on the end point, and colors are interpolated
  linearly between neighboring locations. [lin] [Qgr]
- D9. All points of a line perpendicular to the axis have the same color. [Qgr] So without a clip the
  gradient is a band, unbounded across the axis.

Radial drawing
- D10. Location 0 is the start circle and location 1 the end circle. Between them lies a family of
  circles: the center at location t is on the line between the centers and the radius changes linearly
  with t, and a circle has one color. [rad] [Qgr]
- D11. A radius of 0 makes an end a point. One circle may lie in the other, partly outside it or
  wholly outside it; in the last two cases the painted surface is a cone for unequal radii and a
  cylinder for equal ones. [Qgr]

Extension
- D12. Nothing is painted beyond an end unless its option is given. With it, the fill goes on past
  that end in the solid color of location 0 [before] or of location 1 [after]. The options are
  independent, and apply to both ways of drawing. [lin] [rad] [Qgr]

The drawn area
- D13. Painting a gradient fills the context, not a path. To give it a shape, clip first. [Qgr]
- D14. Alpha may vary along a gradient, alone or with the color. [Qgr]

## How to record

The setup is that of BitmapContext.md, "How the probes record": 64×64 pixels, 8 bits per component,
device RGB, `premultipliedLast`, the stored premultiplied bytes divided by 255, kind `.sample`
(tolerance 2/255 per component). One drawing per context. The quantization probes use
strips of height 12 and width 24 plus the ramp length, or square contexts with side
32 plus the ramp length for the spatial comparisons (at most 160×160 pixels).

- The first row in memory is the top one (BitmapContext.md, U1). The points below are in user space
  with y up, and name the center of a pixel: the point (x + 0.5, y + 0.5) is column x, row 63 - y.
- Keep every sampled center at least 1.5 pixels from the painted area's edge, from a clip's edge,
  from a circle that bounds the gradient, and from a location where the color jumps.
- Sample at least three points inside the ramp at unequal distances, two points with the same
  location, and points outside on both sides.
- Give the two end colors three unequal components that change by different amounts. Unless a
  probe is about alpha, both are opaque.
- The goal asks for device and sRGB spaces: the basic linear and radial probes exist once for each,
  and once for each of the two older initializers.

## Oracle observations

The following answers refer to public goldens in
`conformance/goldens/CoreGraphics/Gradients/`. Names or name families in backticks
identify the JSON files in that directory (without the .json suffix).
The sample tolerance is the conformance threshold. The geometric and color
interpolation rules below describe the overall behavior, with additional
quantization and rounding observable beyond that threshold (U15, U17, U21).

### Creation

- U1. Both older initializers return nil for zero colors, with either nil or explicit
  locations. One color succeeds only with explicit locations, contrary to D1's
  two-color minimum. With both extension options the successful one-color gradient
  paints the same solid color throughout the sampled area.
  (`few_colors_*`, `few_components_*`)
- U2. A negative component count returns nil. (`negative_count`)
- U3. Both initializers return nil for locations [-0.5, 1.5] and [0, 2].
  (`outside_both_*`, `outside_end_*`)
- U4. Both accept unordered locations and sort the stops together with their colors.
  [1, 0] reverses the ramp, and [0, 0.75, 0.25, 1] moves the third color before the
  second. (`reversed_*`, `scrambled_*`)
- U5. Repeated interior locations give a discontinuity: the ramp approaches the first
  color at the repeated location and leaves it from the second. For [0, 0, 1] with red,
  green and blue, the ramp starts from green and the before-start extension is clear.
  For [0, 1, 1] with the same colors, the ramp approaches green and the after-end
  extension is green. These repeated endpoint cases qualify D12. Both
  initializers agree. (`duplicate_middle_*`,
  `duplicate_first_*`, `duplicate_last_*`)
  With antialiasing disabled, `repeated_interior_tie` gives red, red and
  blue before, at and after the repeated quarter location of a length-24
  constant-color ramp. That location is also the predicted interpolation-cell
  midpoint (U15). The result supports the incoming color at an exact tie.
  `repeated_start_tie` gives clear before and at the repeated zero, and
  green afterward. `repeated_end_tie` gives green before, at and after the
  repeated one. These endpoint samples observe coverage and color together.
- U6. For components [-0.5, 0, 0.2, 1] to [1.5, 1.5, 0.8, 1], device RGB and sRGB
  accept the gradient and produce samples consistent with clamping the endpoints
  before interpolation. Extended sRGB preserves the out-of-range components through
  interpolation, with the displayed values clipped to the bitmap's range.
  This qualifies D3's stated component range. (`out_of_range_device`,
  `out_of_range_srgb`, `out_of_range_extended`)
- U7. A nil colorsSpace succeeds for black-to-white colors in device RGB, sRGB and
  device gray. All three produce identical gray samples, approximately 0.157, 0.435
  and 0.776 at t = 3.5/32, 11.5/32 and 23.5/32. This is brighter than the explicit
  device RGB ramp and is consistent with D4's different interpolation space.
  The 52 interior samples of the longer neutral ramps are identical for
  device RGB, sRGB and gray inputs. The device RGB and sRGB chromatic ramps
  from (0.08, 0.75, 0.3) to (0.92, 0.12, 0.65) also have identical samples.
  Mixed gray/RGB colors succeed, with a neutral gray 0.2 transitioning
  toward RGB (0.9, 0.3, 0.65).
  These observations support conversion to a common interpolation space.
  Using effective ramp parameters estimated by averaging the three RGB
  channel positions in the bounded headroom ramp (U15), an exponent of
  1.8 followed by sRGB encoding approximates
  the neutral curve within 2/255. Independent channel conversion using that
  exponent and the sRGB transfer curve can deviate by about 10/255 in the
  chromatic ramp. The exact chromatic conversion remains undetermined.
  (`implicit_space_device`, `implicit_space_srgb`, `implicit_space_gray`,
  `black_white_device`, `implicit_space_*_curve`,
  `headroom_curve_default_bounded`)
- U8. Both gray-only and mixed gray/RGB arrays create gradients in device RGB and
  sRGB. The gray ramp from 0.2 to 0.8 agrees with interpolating equal RGB channels.
  The mixed ramp from gray 0.2 to RGB (0.9, 0.3, 0.1) agrees with interpolation
  between the converted RGB endpoints. (`conversion_device_same`,
  `conversion_srgb_same`, `conversion_device_mixed`, `conversion_srgb_mixed`)
- U9. Device gray accepts RGB colors and converts them to neutral gray. For RGB
  (0.2, 0.4, 0.8) to (0.9, 0.3, 0.1), the respective gray samples at t = 3.5/32,
  11.5/32 and 23.5/32 are 0.420, 0.447 and 0.486. The component initializer
  with gray 0.2 and 0.8 paints the same ramp as the gray-to-device-RGB conversion
  in U8. (`conversion_gray_same`, `gray_components`)
- U10. Equality is consistent with object identity: self is equal, separately created
  objects with the same arguments compare unequal, and different arguments compare
  unequal. The two distinct-object comparisons also had unequal hashes in this run.
  (`equality_hash`)
- U11. CGGradient.typeID equals CFGetTypeID of a gradient and differs from that
  of a CGColor. (`type_identity`)

### Options

- U12. Before is 1, after is 2, empty is 0 and their union is 3. Raw value
  UInt32.max is preserved. Drawing a linear gradient with only bit 4 set
  gives the same samples as empty options. (`option_bits`, `unknown_bit`,
  `horizontal_option_0`)

### Headroom

- U13. Both older initializers return contentHeadroom 1 in device RGB and sRGB,
  and 0 in extended sRGB. (`headroom_default_device_*`,
  `headroom_default_srgb_*`, `headroom_default_extended_*`)
- U14. The headroom initializer returns nil in sRGB for all five tested headrooms.
  In extended sRGB all five succeed, with requested values -1, 0, 0.5, 1 and 2
  giving contentHeadroom 0, 0, 1, 1 and 2 respectively.
  For an extended sRGB gradient with components in 0...1, headroom 2 makes the
  ramp darker in the 8-bit device RGB context than the older initializer does.
  At t = 11.5/32, RGB is approximately (0.365, 0.416, 0.533) instead of
  (0.400, 0.459, 0.584), with alpha 1 in both. On the longer ramps,
  headroom 1 gives exactly the same samples as the older initializer, both
  for bounded components and for components (0.2, 0.55, 1.2) to (2, 1.4, 0.4).
  Headrooms 2 and 4 darken the ramps progressively. For example, at pixel
  (32, 32) the bounded ramp gives RGB approximately (0.506, 0.502, 0.494)
  by default and at headroom 1, (0.463, 0.459, 0.451) at 2 and
  (0.404, 0.404, 0.396) at 4. Above-range components can remain clipped to
  1 or become visible below 1 as headroom increases. The samples establish
  these tone-mapping changes, which U35 describes. (`headroom_srgb_*`,
  `headroom_extended_*`, `headroom_paint`, `headroom_paint_default`,
  `headroom_curve_default_*`, `headroom_curve_1_*`,
  `headroom_curve_2_*`, `headroom_curve_4_*`)

- U35. Solid gradients (two equal stops) in extended sRGB, drawn into device
  RGB, are described by the following form, fitted to all recordings at
  headroom 8 and below, which it reproduces within 0.45 of a byte in the mean
  of 16 adjacent pixels. Take the color as linear sRGB, with negative values
  mirrored, and let M be its largest channel in linear BT.2020 primaries.
  All three channels are scaled by f(M)/M, encoded and clipped. With
  w = min(1, log2(headroom)/3) and a = 1 - 0.65 w:
  f(M) = a M^(1 - 0.1 w) up to M = 1;
  f(M) = a + (1 - a) ln(1 + 6.5 (M - 1)/(headroom - 1)) / ln 7.5 between 1
  and the headroom; f(M) = 1 from the headroom on. A headroom of 1 changes
  nothing. Constant-function shadings at headroom 2 give the same values as
  gradients. Above headroom 8 the form holds up to M = 1 and from the
  headroom on, but not between: at headroom 16 and 100 the recorded grays
  above 1 follow no curve found. (`headroom_solid_gray`,
  `headroom_solid_channels`, `headroom_solid_mixed`, `headroom_solid_curve`)

### Colors along the ramp

- U15. The black-to-white 16-point ramp gives 132/255 and 131/255 at
  column 24 on two rows, compared with the pixel-center parameter
  (24.5 - 16)/16 = 0.53125. The deviations are about 3.5/255 and 4.5/255.
  (`pixel_position`)
  The matched linear and concentric radial black-to-white ramps of lengths
  16, 32 and 1024 show that the deviation depends on the ramp length. On
  their common sample row the largest deviations from ideal pixel-center
  interpolation are respectively about 4.47, 2.83 and 1.00 bytes for
  linear drawing, and 3.47, 3.11 and 0.98 bytes for radial drawing.
  Linear versus radial samples differ by at most one byte at each matched
  parameter, and the two sampled linear rows also differ by at most one byte.
  (`quantization_linear_*`, `quantization_radial_*`)
  The strips support quantizing the interpolation parameter before computing
  the color. For interior t away from a cell boundary, replace it by
  (ceil(N*t) - 0.5)/N, the midpoint of the cell ending at or immediately
  above t. The exact choice of cell at a boundary is given further below.
  The tested strip lengths and corresponding N are:

  | Length | 8 | 16 | 24 | 32 | 48 | 64 | 128 | 239 | 240 | 255 | 256 | 257 | 1024 |
  |---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
  | N | 14 | 30 | 30 | 46 | 62 | 78 | 142 | 254 | 254 | 270 | 270 | 270 | 1038 |

  The rule N = 16*(floor((length + 1)/16) + 1) - 2 fits the recorded strips.
  The added lengths show that the step occurs by length 239 and again by
  length 255. At 239, N = 254 fits within 0.92 byte in both geometries
  while N = 238 deviates by up to 1.54 bytes. At lengths 256 and 257,
  N = 270 fits within 0.92 byte and N = 255 deviates by up to 1.5 bytes.
  The length-1024 samples fit N = 1038 within about one byte (maximum
  deviation 1.034 bytes on the second linear row). Although N = 255 also
  approximates the raw length-255 and length-1024 samples within half a byte,
  it fails their common spatial rounding pattern described below. The
  observations support the uncapped rule through length 1024. The precise
  transition between whole lengths, such as between 238 and 239, remains
  unobserved.
  (`quantization_linear_*`, `quantization_radial_*`)
  The 56-point bounded headroom ramp has uneven successive increments,
  for example red bytes 46, 48, 52, 57, 60, and fits within one byte per
  channel using N = 62. (`headroom_curve_default_bounded`)

  The byte values also have periodic spatial rounding. For example, the
  length-1024 linear strip gives gray bytes 31, 32, 31, 32 at columns
  135 through 138, despite increasing geometric t. For each recorded strip
  row, if v is the midpoint gray value, an initial model in bitmap columns
  byte = floor(255*v + d[x mod 16]) reproduces the recorded bytes using
  fixed offsets d for all the tested lengths. To check this, a recorded
  byte b constrains d to [b - 255*v, b + 1 - 255*v). Intersecting these
  intervals separately for each column residue and row gives nonempty
  intersections for all 2539 samples of the main linear row and radial
  row, and for 2538 of the 2539 samples of the second linear row. For
  example, at residue 0 the intersections are approximately
  [0.3309, 0.3484), [0.6389, 0.6546) and [0.7711, 0.7934) for the main
  linear, second linear and radial rows respectively. The radial intervals
  also admit the same offsets as the main linear row, with radial column
  x using the linear residue (x - 4) mod 16. Using N = 255 for lengths
  255 or 1024 makes the common
  intervals inconsistent.
  The sole exception to the interval fit is column 999 on the second
  length-1024 linear row, where N*t is 1001.0009765625. Its byte 245 is
  inconsistent with the upper midpoint (246.033 before spatial rounding)
  but agrees with selecting the lower cell, as the cell rule below does. These intervals identify a recurring rounding
  pattern in the measured rows.
  (`quantization_linear_*`, `quantization_radial_*`)

  The consecutive-row probes translate the gradient vertically by integer
  pixels, preserving the sampled parameters on user-space pixel rows
  y = 16 through 31 (increasing upwards). The memory row is size - 1 - y,
  so these are memory rows 47 through 32 for length 24 (size 64) and
  63 through 48 for length 48 (size 80). Both linear lengths give 16
  distinct byte strips. The length-24 radial strips are identical across
  all 16 rows. For length 48, radial y = 16 through 23 (memory rows 63
  through 56) are identical and each of y = 24 through 31 (memory rows 55
  through 48) gives a distinct strip. For each of the four probes, the
  range of bytes at any one column across the rows is at most one.
  (`quantization_rows_linear_24`, `quantization_rows_linear_48`,
  `quantization_rows_radial_24`, `quantization_rows_radial_48`)
  Using N = 30 and N = 62 and the midpoint formula above, intersecting
  the rounding intervals for each pixel-coordinate pair (x mod 16, y)
  gives a common offset for both linear lengths at all 256 pairs. For the radial strips,
  the intervals for the two lengths have empty intersections at 57 of
  the 256 pairs. The conflict concerns offsets keyed by bitmap coordinates.

  The phase probes use a common 96 by 64 bitmap and explicitly index
  memory rows 16 through 47 (increasing downwards). They record the
  interior strips at horizontal shifts of 0, 1, 8 and 16 pixels, moving
  the geometry and sample columns together. Both linear lengths give 16
  distinct strips that repeat after 16 rows, with identical strips at
  all four shifts. Thus the linear column phase follows the gradient
  start across these translations. Radial strips agree at shifts 0 and
  16 but differ at shifts 1 and 8. Length 48 repeats after 16 rows;
  length 24 gives 16 distinct strips on memory rows 16 through 31 and
  a constant strip equal to row 16's on memory rows 32 through 47.
  (`quantization_phase_linear_24`, `quantization_phase_linear_48`,
  `quantization_phase_radial_24`, `quantization_phase_radial_48`)

  A shared rounding table fits all 19,008 strip samples of the four
  consecutive-row and four phase probes. With the same midpoint value v,
  use byte = floor(255*v + d[((x - left) mod 16), ((row - top) mod 16)]),
  where row is the memory row and (left, top) is the upper-left pixel of
  the painted area's bounding box clipped to the bitmap. For these
  linear draws, left is the start column and top is 0. For these radial
  draws, left is 0 and top is max(0, center memory row - end radius).
  Intersecting the byte constraints for the two geometries and both
  lengths together leaves a nonempty interval for each of the 256 table
  entries. This phase correction also resolves the 57 conflicts obtained
  with bitmap-coordinate offsets above. The table and its bounding-box
  origin are a fit to these eight probes.

  The length used for N is consistent with device-space geometry. The
  diagonal linear ramp of user-space length about 45.3 becomes about 71.6
  under the (2, 1) scale and about 55.1 under shear. Their samples fit N = 78
  and 62, respectively, within one byte per component, using inverse-CTM
  projection for t. The scaled concentric radial ramp with radius difference
  16 has a maximum device-space radius difference of 32 and fits N = 46
  within one byte. In these tests, the user-space lengths alone give
  deviations of about 2.08, 2.79 and 4.12 bytes respectively.
  (`linear_scale`, `linear_shear`, `radial_scale`)

  The spatial probes record seven parallel offsets in horizontal, vertical
  and diagonal directions, alongside precise pixel positions (at least
  1.5 pixels from both ends). The horizontal and vertical samples establish
  the integer boundary convention: when N*t is an integer, every sampled
  row selects the lower cell, ceil(N*t) - 1. For example, at t = 0.5 the
  length-8 ramps give gray bytes 118 or 119 (lower-cell midpoint about
  118.4), and length-24 ramps give 123 or 124 (midpoint 123.25). Choosing
  the upper cell would shift the result by about 18 or 9 bytes respectively.
  All horizontal and vertical spatial samples fit the stated model within
  one byte, and parallel rows at the same t differ by at most one byte.
  (`quantization_spatial_horizontal_*`, `quantization_spatial_vertical_*`)

  The diagonal linear and concentric radial spatial samples generally
  follow the same model and choose the lower cell at sampled exact radial
  ties. There are also samples extremely close to a boundary from above
  that select the lower cell. For example, in the length-48 radial ramp
  the pixel offsets (21, 15) and (15, 21) from its center have geometric
  N*t about 23.000677 but give gray bytes 93 and 92 instead of the upper
  midpoint about 96.65. The length-64 radial offsets (43, 39) and (39, 43)
  have N*t about 61.000511 and give byte 198 instead of about 201.06.
  At length 128, the diagonal linear and radial samples with offset
  (49, 49) have N*t about 68.000765 and likewise use the lower cell.
  (`quantization_spatial_radial_*`, `quantization_spatial_diagonal_*`)
  The fractional probes position the start or center so N*t equals an
  integer plus a small offset, sampling four adjacent positions with
  integer translations of the gradient to preserve t. In both geometries
  and all four directions (horizontal, vertical and both diagonals), all
  recorded offsets from -0.01 through +0.001 select the lower cell, and
  +0.01 selects the upper cell. At +0.002, lengths 24, 48 and 128 select
  the upper cell while length 64 still selects the lower cell. The recorded
  gray bytes, across positions and orientations, distinguish these choices:

  | Length | Lower cell bytes | Upper cell bytes |
  |---|---|---|
  | 24 | 123–124 | 131–132 |
  | 48 | 92–93 | 96–97 |
  | 64 | 198 | 201–202 |
  | 128 | 121–122 | 123 |

  The boundary probes (`quantization_boundary_linear_short`,
  `quantization_boundary_linear_middle`, `quantization_boundary_linear_columns`,
  `quantization_boundary_radial_concentric`) draw stops black, black, white,
  white at 0, (b - 0.5)/N, (b + 0.5)/N and 1, so the lower cell at boundary b
  draws black and the upper one white. They record N*t = b - 0.01 and b + 0
  to 0.01 in steps of 0.00025, for lengths 24, 48, 64, 128 and 256. Every byte
  is 0 or 255, so these stops give the same N. The offset at which the upper
  cell starts grows with b/N: it lies between 0 and 0.00025 at b = 1, and
  between 0.00375 and 0.004 at b = N - 1 for lengths 48, 64, 128 and 256
  (0.0035 and 0.00375 at length 24). It is the same at columns 8 and 200 and
  in the linear and radial ramps.
  One form explains these and the public fractional and strip goldens: cut t
  to a multiple of 2^-24, then take the cell floor(t*(N - 1/258)) + 1, counted
  from 1. An exact boundary thus takes the lower cell. The two constants are a
  fit to the recordings, not a documented rule.
  (`quantization_boundary_*`, `quantization_fractional_*`)
- U16. Device RGB and sRGB both interpolate the encoded components. Black-to-white
  samples at t = 11.5/32 are approximately 0.357 in both spaces.
  (`black_white_device`, `black_white_srgb`)
  The basic probes draw one opaque ramp, from (0.15, 0.35, 0.8) to
  (0.85, 0.65, 0.2), once for each pair of space (device RGB, sRGB) and older
  initializer. In a device RGB context the four gradients give identical
  sample arrays, both for the linear axis of U19 and for the concentric circles
  of U21. (`linear_device_*`, `linear_srgb_*`, `radial_device_*`,
  `radial_srgb_*`)
- U17. Both initializers' samples support interpolation of the unpremultiplied
  components and alpha, followed by premultiplication. For opaque red to
  transparent blue, the t = 3.5/32 sample is approximately
  (0.773, 0, 0.106, 0.878), whereas ideal interpolation then premultiplication
  gives (0.793, 0, 0.097, 0.891). The red deviation is about 5/255 and the
  alpha deviation about 3/255. The sample supports the quantized-parameter
  behavior in U15. The t = 11.5/32 sample is approximately
  (0.412, 0, 0.231, 0.643). (`alpha_interpolation_colors`,
  `alpha_interpolation_components`)
- U18. With stops [0.25, 0.75], the sampled ramp uses the first color in the
  first quarter of the axis and the last color in the last quarter (pixel
  (44, 32), approximately (0.847, 0.647, 0.2, 1)). The area beyond the
  axis ends remains clear. The uneven three-stop
  and implicit three-stop ramps agree
  with piecewise interpolation at [0, 0.2, 1] and [0, 0.5, 1].
  Both initializers agree. (`missing_endpoints_*`, `uneven_stops_*`,
  `implicit_stops_*`)

### Linear geometry

- U19. Horizontal, vertical and diagonal ramps agree with D8, D9 and D12.
  Each option extends only its own end, in its endpoint color. The two interior
  samples on a diagonal perpendicular agree.
  (`horizontal_option_*`, `vertical_option_*`, `diagonal_option_*`)
- U20. For coincident points (16, 32), empty options leave all ten current
  samples clear, including pixels (8, 24) and (24, 40).
  Before-start alone paints the start color at the sampled columns left of x = 16,
  after-end alone paints the end color at the sampled columns right of x = 16,
  and both paint both sides. The two additional samples above and below the
  point agree with the corresponding left and right regions.
  (`coincident_option_*`) With antialiasing disabled and coincident points
  at (32.5, 32.5), the samples on the vertical line through the point are
  the start color, including above and below it, with all four options.
  (`coincident_linear_boundary`)

### Radial geometry

For a point p the candidate locations are the values t with |p - c(t)| = r(t)
and r(t) >= 0, where c and r are the linear center and radius of D10.
A location outside 0...1 needs the corresponding extension option and uses
that endpoint's color. The regular nondegenerate cases below support this
rule, with the larger allowed t winning when two circles cover a point.
Squaring the circle equation gives a quadratic in t whose leading
coefficient is the squared center displacement minus the squared radius
difference. When the center distance equals the magnitude of the radius
difference, it reduces to a linear equation. At the common tangent point
all coefficients vanish, and U26 supplies the start-color choice. Otherwise,
when the radii differ, the zero-radius member of the family has parameter
-r0/(r1 - r0). At its center this is the double root of the quadratic;
when outside 0...1 it needs the corresponding extension option.

- U21. With concentric radii 8 and 24, the annulus is painted with the ramp.
  Before-start fills the hole and after-end fills the exterior. Exchanging
  radii reverses the ramp and exchanges which option fills the hole and exterior.
  For increasing radii the geometric t at (48.5, 32.5) is near 0.532.
  The measured red 0.510 differs from the ideal ramp value 0.522 by about
  3/255, consistent with the additional parameter quantization in U15.
  (`concentric_option_*`, `contracting_option_*`)
- U22. With start (26, 32) radius 0 and end (32, 32) radius 24, samples at
  (16.5, 32.5), (44.5, 32.5) and (32.5, 44.5) agree with t approximately
  0.528, 0.617 and 0.538. Samples outside the end circle are clear.
  (`eccentric_point`)
- U23. For radius-8 circles centered at (16, 32) and (48, 32), the sample at
  (32.5, 32.5) agrees with the larger of the two possible t values,
  approximately 0.765. (`cylinder_option_0`)
- U24. The cylinder extends along its axis when the corresponding option is
  given, and the sample beside the cylinder at (32.5, 50.5) stays clear.
  At (16.5, 32.5) the ramp wins even with before-start enabled. At
  (48.5, 32.5) the ramp wins without after-end, and the end color wins with it.
  This agrees with choosing the largest allowed t.
  (`cylinder_option_*`)
- U25. For start (24, 32) radius 8 and end (40, 32) radius 16, the apex
  bounds the before-start extension. Samples past the apex and beside the
  cone stay clear even with both options. Before-start covers (12.5, 32.5)
  and after-end covers (60.5, 32.5). At (40.5, 32.5) and (44.5, 32.5),
  after-end takes precedence over the ramp when enabled. Exchanging the
  circles also agrees with choosing the larger allowed t.
  (`cone_option_*`, `cone_reversed`)
- U26. Empty options give clear samples for identical nonzero circles,
  identical zero-radius circles, and distinct zero-radius circles. With both
  options, identical nonzero circles paint the start color inside and end
  color outside, identical zero-radius circles paint the end color at all
  sampled points, and distinct zero-radius circles still leave samples clear.
  (`same_circle_option_*`, `same_point_option_*`, `distinct_points_option_*`)
  With antialiasing disabled, the four cardinal points on the rim of the
  identical nonzero circles have the start color with every option.
  (`identical_radial_boundary`) For internally tangent circles with radii
  8 and 16 and centers 8 points apart, the common leftmost point has the
  start color with every option. The nearby interior and exterior samples
  differ, with the before option filling the interior of the start circle.
  (`internally_tangent_boundary`)
- U27. With empty options and concentric radii -8 to 24, the samples agree
  with radii 8 to 24. Radii 8 to -8 leave all samples clear, which also agrees
  with the degenerate equal-radius case U26 if both radii are made positive.
  For radii 24 to -8 every sample is identical to 24 to 8 and differs
  from 24 to 0. Thus the observed negative start and end radii act as their
  absolute values. (`negative_start_radius`, `negative_end_radius`,
  `concentric_option_0`, `contracting_end_negative`,
  `contracting_end_positive`, `contracting_end_zero`)

### Context state

- U28. Rotation, mirroring, nonuniform scale and shear transform the ramp
  geometry in both drawing methods. Linear samples agree with projecting the
  inverse-transformed pixel center onto the user-space axis, so equal-color
  lines need not be perpendicular to the transformed axis in bitmap space.
  Radial samples agree with transformed circles (ellipses under nonuniform
  scale). A zero scale on one axis leaves every sample clear.
  (`linear_scale`, `linear_rotation`, `linear_mirror`, `linear_shear`,
  `linear_singular`, `radial_scale`, `radial_rotation`, `radial_mirror`,
  `radial_shear`, `radial_singular`)
- U29. Rectangle, ellipse and disjoint-rectangle clips restrict both gradient
  methods to the clipped region. The sample colors within it agree with the
  unclipped ramp, outside samples are clear, and an empty clip leaves all
  samples clear. A clip set before a CTM change retains its device-space
  position. (`linear_clip_*`, `radial_clip_*`)
- U30. Global alpha 0.5 multiplies both the opaque and varying-alpha gradient's
  own alpha and premultiplied color. (`global_alpha_opaque`,
  `global_alpha_varying`, `alpha_interpolation_components`)
- U31. Normal blending agrees with premultiplied source-over over opaque,
  translucent and clear destinations. Copy blending replaces the drawn region
  with the ramp even when its alpha is less than the background's, and
  preserves the background beyond unextended ends.
  (`blend_normal_*`, `blend_copy_*`)
- U32. The current path does not restrict the gradient and remains available
  afterwards: isPathEmpty is false and the subsequent fill follows the
  original path. (`current_path`, `path_fill_after`)
- U33. A preexisting fill color does not affect the gradient, and subsequent
  filling uses that color. (`fill_color_preserved`)
- U34. A gradient reused for linear and radial drawing in separate contexts
  gives the same sample arrays as separately created gradients.
  (`reuse_across_contexts`)

## Ended the process

Nashi's own traps for what is not determined, in gradients and shadings with a
content headroom above 1; no oracle run ended a process here.

- A color space other than extended sRGB, or a bitmap in a space other than device RGB and sRGB.
- A headroom above 8 and a color whose largest linear BT.2020 channel is above 1 and below the
  headroom (U35).

## Not probed

Each needs further oracle observation; the inputs named would settle it.

Choices Nashi makes where nothing above decides:

- U15. Within what the boundary recordings allow, the cell rule cuts `t` to 24 fractional bits
  and uses a shortfall of 1/258 of a cell (from about 1/258.04 to 1/257.89 fits, and a cut to
  23 bits as well). Offsets finer than 0.00025 of a cell at large `b/N`, and lengths above 1024,
  would narrow it.
- U15. The length of a radial gradient is the device-space distance between the centers plus the
  radius difference times the largest stretch of the transform. Eccentric circles of several
  lengths, under a shear, would settle it.
- U14. A headroom initializer gives `nil` for every space without extended range, and an indexed
  space gives `nil` from each initializer.
- Pixels are sampled at their centers and are covered whole, so only the clip is antialiased.

- U35. The highlights of a headroom above 8: solid grays at many values between 1 and the headroom,
  for several headrooms from 9 to 100.
- U35. A headroom above 1 in other extended spaces, in other bitmap spaces, and with alpha below 1
  (Nashi maps the color and keeps the alpha): solid ramps of each.
- U15. The exact grid transition for fractional device-space lengths:
  black-to-white linear and radial strips at lengths between 238 and 239
  and between 254 and 255, with all interior samples recorded.
- U15. Whether the bounding-box-relative rounding table also fits other
  directions, clips and transforms: record equivalent interior strips
  for vertical, reversed and diagonal linear ramps, and for linear and
  radial ramps with rectangular clips and scaled or sheared CTMs that
  change the painted bounding box.
- Pattern and indexed color spaces (D1: refused, but whether as `nil` is not told): their initializers
  have no entry yet. One call of each older initializer with each such space would settle it.
- A color array that holds something other than a `CGColor`, and a locations or component array shorter than
  the count: the first may end the process, the second reads memory the caller does not own.
- Pixels on the edge of an end that does not extend, on the rim of a circle and at the point of a cone:
  whether they are antialiased. Whole bitmaps as in `CoreGraphics/EdgeCoverage` would settle it.
- NaN and infinite locations, components, points, radii and headroom: one probe per argument.
- Contexts in gray, in sRGB, with `noneSkipLast` or with more than 8 bits per component, and
  headroom in a context that can show it: the basic linear probe in each.
- Wide-gamut, linear, CMYK and Lab gradient spaces: the middle of a ramp in each, after
  `CoreGraphics/ColorSpaces`.

## Holdout coverage

The holdout draws ramps with alternate component values and samples for linear horizontal,
vertical and diagonal axes, concentric radial circles, cylinders and cones with all four
extension combinations. It also varies interior locations, repeated locations, out-of-range
locations and alpha interpolation, clips, scaling, global alpha, copy blending, single-color
creation, headroom, option bits, equality and spatial rounding across consecutive
bitmap rows, including translated radial geometry for spatial phase comparisons.
The public probes observe the same behaviors.
