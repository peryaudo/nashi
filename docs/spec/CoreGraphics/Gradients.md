<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Gradients

Spec memo for `CGGradient` and the two methods of `CGContext` that paint one (PROMPT.md §7.6
step 2, a baseline area: nothing under `Sources/`). Documentation statements are own-words
summaries of the cited pages. No probe of this area has run on the oracle yet, so every point under
"Unspecified" is open.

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
(tolerance 2/255 per component). One drawing per context.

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

## Unspecified: confirm with a probe

Numbers given here are arithmetic on the inputs that tell candidate answers apart, not expectations.

### Creation

- U1. Too few colors. Whether each of these is `nil`: `count` 0 and 1 with components; an empty color
  array and an array of one color, each with nil locations and with given ones. If one color gives an
  object, what drawing it paints between the ends and, with both options, beyond them.
- U2. Negative `count`: `nil`, or the process ends. A probe of its own.
- U3. Locations outside 0...1, such as [-0.5, 1.5] and [0, 2]: `nil`, clamped, or kept so that only the
  part in 0...1 of the ramp shows. With black at the first and white at the second, location 0.25 is
  0.25 when [-0.5, 1.5] is clamped and 0.375 when it is kept.
- U4. Locations out of order: [1, 0] with two colors, and [0, 0.75, 0.25, 1] with four. Whether they
  are sorted with their colors, sorted alone, used as they stand, or refused. [1, 0] sorted with its
  colors gives the second color at the start.
- U5. Equal locations: [0, 0.5, 0.5, 1] with four colors. Whether the color jumps at 0.5 (sample 0.4
  and 0.6), or one of the middle two is dropped. Also [0, 0, 1] and [0, 1, 1] with the
  options: which of the two colors at an end is the one that extends.
- U6. Components outside 0...1 (-0.5 and 1.5), in device RGB, sRGB and extended sRGB. If they are
  clamped at creation, a ramp from 0 to 1.5 has 0.5 at its middle; if only the result is clamped, it has 0.75.
- U7. `colorsSpace: nil` (D4). Colors in device RGB, black to white, sampled at the middle: about 0.5
  if the ramp is in a space encoded like the context, about 0.57 if it is in a generic RGB of exponent 1.8
  (shown through the sRGB curve), 0.735 if it is linear. Colors in sRGB and in gray likewise.
- U8. Colors in other spaces than the given one: gray colors, and one gray and one RGB color,
  with the spaces device RGB and sRGB. Whether the result is an object, and the colors at and
  between the ends.
- U9. RGB colors with the space `CGColorSpaceCreateDeviceGray()`, and components in that space (two
  values per color): what is drawn in an RGB context, at the ends and the middle.
- U10. Equality and hash of gradients: one object with itself; two objects made from the same
  arguments; two that differ in one component. Whether `==` compares identity or content. Record only
  whether the hashes are equal, not the hashes.
- U11. `CGGradient.typeID` against `CFGetTypeID(_:)` of a gradient, and against that of a `CGColor`.
  Record the comparisons; the number itself is documented nowhere and may change between runs.

### Options

- U12. Raw values of `drawsBeforeStartLocation`, `drawsAfterEndLocation`, `[]` and their union.
  Whether `init(rawValue:)` keeps unknown bits (`UInt32.max`), and whether drawing with only an unknown
  bit set (raw value 4) paints as with `[]`.

### Headroom

- U13. `contentHeadroom` of a gradient made by each of the two older initializers, in device RGB, sRGB and
  extended sRGB.
- U14. The initializer with a headroom: for 0, 0.5, 1, 2 and -1, each in sRGB and in extended sRGB, whether it
  gives an object and which `contentHeadroom` it then has. What a headroom of 2 changes in an 8-bit
  device RGB context with components within 0...1, against the same gradient made without one.
  Both painting probes use extended sRGB: the oracle observations for `headroom_srgb_two`
  and `headroom_extended_two` establish that only the latter created a gradient.

### Colors along the ramp

- U15. The point of a pixel at which the ramp is evaluated. A black-to-white ramp over 16 points changes
  by 1/16 per pixel: center and corner differ by about 8/255.
- U16. Whether components are interpolated as they are encoded in the gradient's space, or in linear light: at the
  middle of black to white 0.5 against 0.735, in device RGB and in sRGB.
- U17. Whether interpolation is done before or after premultiplication. From (1, 0, 0, 1) to
  (0, 0, 1, 0), the stored middle is (0.25, 0, 0.25, 0.5) when the plain components are interpolated
  and (0.5, 0, 0, 0.5) when the premultiplied ones are. Both older initializers.
- U18. Locations [0.25, 0.75] without options: whether the two outer quarters of the axis are painted in the
  nearest color (D5) although nothing extends. Three colors at 0, 0.2 and 1 and three without
  locations (D6) check the piecewise ramp.

### Linear geometry

- U19. What is painted on both sides of each end, sampled just over the 1.5 pixels away, when the axis
  is horizontal, vertical and diagonal, with `[]`, with each option and with both. Diagonal: two points on one perpendicular, far
  apart, to confirm D9.
- U20. Start equal to end, with `[]`, each option alone and both. Candidates: nothing is painted; or all is painted
  in the color of location 0 or of location 1.

### Radial geometry

For a point p the candidates are the values t with |p - c(t)| = r(t) and r(t) >= 0, where c and r are
the linear center and radius of D10. "Nothing" means that no such t is allowed by the options.

- U21. Concentric circles, center (32, 32), radii 8 and 24, with `[]`, each option and both. The hole
  inside the start circle (32.5, 32.5) and the outside (60.5, 32.5) are painted only with their option;
  (48.5, 32.5) has t = 0.532. The same with the radii exchanged: whether [after] then fills the inner disc
  and [before] the outside.
- U22. A point as the start, off the center of the end circle: start (26, 32) radius 0, end (32, 32)
  radius 24. t is 0.528 at (16.5, 32.5), 0.617 at (44.5, 32.5) and 0.538 at (32.5, 44.5).
- U23. Which circle shows where two of the family cover a point. Equal circles apart: (16, 32) and
  (48, 32), radii 8. (32.5, 32.5) has t = 0.266 and 0.765. The larger t, the smaller t and a mixture
  of both are the candidates.
- U24. Extension of that cylinder. (4.5, 32.5) has only negative t and (60.5, 32.5) only t above 1.
  (16.5, 32.5) has -0.234 and 0.265, and (48.5, 32.5) has 0.766 and 1.265: with `[]` each
  has one value that is allowed, with the options a choice. (32.5, 50.5) is never covered.
- U25. A cone and its extension: start (24, 32) radius 8, end (40, 32) radius 16; the radius is 0 at
  t = -1, at (8, 32). (3.5, 32.5) is past the apex and (30.5, 60.5) beside the cone: no t covers
  either, whether they stay unpainted with both options is the question. (12.5, 32.5) has only negative t,
  (60.5, 32.5) only t above 1. (40.5, 32.5) has 0.355 and 3.062: with the option for the end, a rule of the
  larger t paints the end color there, and a rule that prefers the ramp paints 0.355. (32.5, 32.5)
  has 0.021 and 2.062. Once with `[]`, once with each option, once with both, and once with the
  two circles exchanged.
- U26. Degenerate circles, with `[]` and with both options: the same center and radius for both; both radii 0 at
  one center; both radii 0 at two centers.
- U27. Negative radii, one probe each for the start and the end (-8 in place of 8 in U21): nothing, the
  absolute value, 0, or a family that starts where the radius passes 0.

### Context state

- U28. Transforms. A scale that differs by axis (2, 1), a rotation and a mirrored y axis, for the diagonal linear
  gradient and for U21. For radial rotation and mirroring, use distinct centers away from
  the fixed point of the transform so that ignoring the transform changes the samples. Whether lines of equal color are perpendicular to the axis in user space or in
  the bitmap: with the scale (2, 1), a diagonal axis and two bitmap points on one such line the two
  readings differ. Whether circles become ellipses. Also a shear through `concatenate(_:)`, and a
  CTM with a zero scale on one axis (`singular_scale` of BitmapContext paints nothing).
- U29. Clips. A rectangle, an ellipse path, two disjoint rectangles and an empty clip, with both
  options: the samples outside stay as they were. The colors inside are those of the same gradient
  without a clip. A clip set before a later change of the CTM stays where it was.
- U30. `setAlpha(_:)`: whether the global alpha multiplies the gradient's own. Opaque colors with 0.5,
  and a gradient of alpha 1 to 0 with 0.5.
- U31. Blending over an opaque, a translucent and an empty background in `normal` mode, with a ramp of alpha.
  In `copy` mode: whether the ramp replaces the background, and whether the pixels beyond an
  end that does not extend keep it or are cleared.
- U32. The current path. Whether a path added before the drawing is still there afterwards (`isPathEmpty`, and a
  `fillPath()` that follows), and whether it bounds the painted area (D13 says no).
- U33. The fill color set before the drawing has no effect on the gradient, and is still the fill color after it.
- U34. One gradient object drawn twice, linearly and then radially in separate contexts, gives what two
  objects give (D7).

## Not probed

Each is "Unspecified: confirm with a probe"; the inputs named would settle it.

- Pattern and indexed color spaces (D1: refused, but whether as `nil` is not told): their initializers
  have no entry yet. One call of each older initializer with each such space would settle it.
- A color array that holds something other than a `CGColor`, and a locations or component array shorter than
  the count: the first may end the process, the second reads memory the caller does not own.
- Pixels on the edge of an end that does not extend, on the rim of a circle and at the point of a cone:
  whether they are antialiased. Whole bitmaps as in `CoreGraphics/EdgeCoverage` would settle it.
- Exact bytes along a ramp: whether colors come from a table of limited size, how they are rounded,
  and whether they are dithered. A ramp over 4096 pixels with every byte recorded would settle it; the tolerance of 2/255
  hides it here.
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
