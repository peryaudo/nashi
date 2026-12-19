<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Gradients

Spec memo for `CGGradient` and the two methods of `CGContext` that paint one (PROMPT.md §7.6
step 2, a baseline area: nothing under `Sources/`). Documentation statements are own-words
summaries of the cited pages. Public oracle goldens are recorded for this area, and the answers
to U1–U34 below cite those observations.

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
with all the members its page lists, `CGGradientDrawingOptions` with all of its members, and
`CGContext.drawLinearGradient(_:start:end:options:)` and
`CGContext.drawRadialGradient(_:startCenter:startRadius:endCenter:endRadius:options:)`.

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
strips of height 12 and width 24 plus the ramp length, so even the longest dense sample
set is bounded.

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
identify the JSON files in that directory (without the .json suffix). Numerical
interpretations use the sample tolerance above.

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
  The samples alone do not establish its exact transfer curve.
  (`implicit_space_device`, `implicit_space_srgb`, `implicit_space_gray`,
  `black_white_device`)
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
  (0.400, 0.459, 0.584), with alpha 1 in both. The tone mapping function is
  not established by these samples. (`headroom_srgb_*`, `headroom_extended_*`,
  `headroom_paint`, `headroom_paint_default`)

### Colors along the ramp

- U15. The black-to-white 16-point ramp gives approximately 0.518 at column 24,
  compared with the pixel-center parameter (24.5 - 16)/16 = 0.53125.
  The difference exceeds 2/255, and the samples at the same column on different
  rows differ by one byte. The pixel evaluation and quantization rules therefore
  remain open. (`pixel_position`)
  The new `quantization_linear_*` and `quantization_radial_*` probes sample
  black-to-white ramps of lengths 16, 32 and 1024 at identical pixel-center
  parameters, clear of the painted ends. Linear probes sample two rows to
  reveal row-dependent rounding or dithering. Their oracle observations
  are pending.
- U16. Device RGB and sRGB both interpolate the encoded components. Black-to-white
  samples at t = 11.5/32 are approximately 0.357 in both spaces.
  (`black_white_device`, `black_white_srgb`)
- U17. Both initializers interpolate the unpremultiplied components and alpha,
  then premultiply. For opaque red to transparent blue, the t = 11.5/32 sample
  is approximately (0.412, 0, 0.231, 0.643). (`alpha_interpolation_colors`,
  `alpha_interpolation_components`)
- U18. With stops [0.25, 0.75], the sampled ramp uses the first color in the
  first quarter of the axis and leaves the area beyond the axis ends clear.
  The last quarter inside the axis has no sample. The uneven three-stop
  and implicit three-stop ramps agree
  with piecewise interpolation at [0, 0.2, 1] and [0, 0.5, 1].
  Both initializers agree. (`missing_endpoints_*`, `uneven_stops_*`,
  `implicit_stops_*`)

### Linear geometry

- U19. Horizontal, vertical and diagonal ramps agree with D8, D9 and D12.
  Each option extends only its own end, in its endpoint color. The two interior
  samples on a diagonal perpendicular agree.
  (`horizontal_option_*`, `vertical_option_*`, `diagonal_option_*`)
- U20. For coincident points (16, 32), empty options paint nothing at the samples.
  Before-start alone paints the start color at the sampled columns left of x = 16,
  after-end alone paints the end color at the sampled columns right of x = 16,
  and both paint both sides. (`coincident_option_*`)

### Radial geometry

For a point p the candidate locations are the values t with |p - c(t)| = r(t)
and r(t) >= 0, where c and r are the linear center and radius of D10.
A location outside 0...1 needs the corresponding extension option and uses
that endpoint's color. The regular nondegenerate cases below support this
rule, with the larger allowed t winning when two circles cover a point.

- U21. With concentric radii 8 and 24, the annulus is painted with the ramp.
  Before-start fills the hole and after-end fills the exterior. Exchanging
  radii reverses the ramp and exchanges which option fills the hole and exterior.
  The sample at (48.5, 32.5) agrees with t near 0.532 for increasing radii.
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
- U27. With empty options and concentric radii -8 to 24, the samples agree
  with radii 8 to 24. Radii 8 to -8 leave all samples clear, which also agrees
  with the degenerate equal-radius case U26 if both radii are made positive.
  The rule for a negative end radius needs another observation.
  (`negative_start_radius`, `negative_end_radius`,
  `concentric_option_0`)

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

## Not probed

Each needs further oracle observation; the inputs named would settle it.

- U7. The precise conversion for the implicit gradient space: compare nil
  colorsSpace against explicit device RGB, sRGB and linear sRGB with neutral
  and chromatic endpoints over a longer ramp.
- U14. The headroom tone mapping curve: compare headrooms 1, 2 and 4 with
  neutral and chromatic ramps, including extended components above 1.
- U18. For both initializers with stops [0.25, 0.75] and no options, sample
  t = 0.875 to confirm the nearest-color behavior at the upper end of D5.
- U20. Coincident linear points: samples above and below the point on opposite
  sides of the boundary observe the degenerate behavior without sampling its edge.
- U27. Negative end radius: compare the concentric radii 24 to -8 with
  24 to 8 and 24 to 0, sampling inside the inner disc and the annulus.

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
creation, headroom, option bits and equality. The public probes observe the same behaviors.
