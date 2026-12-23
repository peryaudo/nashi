<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Shading

Spec memo for `CGShading`, `CGFunction` with its callback table, and `CGContext.drawShading(_:)`
(implemented in `Sources/CoreGraphics/CGShading.swift`). Documentation statements are
own-words summaries of the cited pages. The oracle has recorded 207 public goldens. The numbered observations below describe their coverage.

## Sources

Fetched 2026-12-18 from developer.apple.com, at most one page per second (for the reference pages,
their DocC data under `https://developer.apple.com/tutorials/data/documentation/...`). `S` stands for
`https://developer.apple.com/documentation/coregraphics/cgshading`, `F` for
`https://developer.apple.com/documentation/coregraphics/cgfunction`, `K` for
`https://developer.apple.com/documentation/coregraphics/cgfunctioncallbacks`.

| Tag | Page |
|---|---|
| [S] | S |
| [ax] | S/init(axialspace:start:end:function:extendstart:extendend:) |
| [ra] | S/init(radialspace:start:startradius:end:endradius:function:extendstart:extendend:) |
| [hdr] | S/init(axialheadroom:space:start:end:function:extendstart:extendend:), S/init(radialheadroom:space:start:startradius:end:endradius:function:extendstart:extendend:), S/contentheadroom (declarations only, no text) |
| [tid] | S/typeid, F/typeid |
| [F] | F |
| [new] | F/init(info:domaindimension:domain:rangedimension:range:callbacks:) |
| [K] | K, K/init() and K/init(version:evaluate:releaseinfo:) (declarations only), K/version, K/evaluate, K/releaseinfo |
| [ev] | https://developer.apple.com/documentation/coregraphics/cgfunctionevaluatecallback |
| [rel] | https://developer.apple.com/documentation/coregraphics/cgfunctionreleaseinfocallback |
| [draw] | https://developer.apple.com/documentation/coregraphics/cgcontext/drawshading(_:) |
| [Qgr] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_shadings/dq_shadings.html (the archived Quartz 2D Programming Guide, chapter on gradients) |

What this memo says of `CGGradient` comes from [Gradients.md](Gradients.md) and its goldens, and of
bitmap contexts, clips, transforms and blending from [BitmapContext.md](BitmapContext.md). "The
gradient's rule" below always means an observation about `CGGradient`; that a shading follows it
too is a question here, not a fact.

## Scope

The entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/Shading"`: `CGShading`,
`CGFunction` and `CGFunctionCallbacks` with all the members their pages list, the two callback
type aliases, and `CGContext.drawShading(_:)`.

- The C functions to retain and release the two objects, which [ax], [ra] and [new] refer to for
  Objective-C, have no entry; Swift manages the objects.
- No page here lists a conformance beyond those entered: `Equatable` and `Hashable` for the classes,
  `BitwiseCopyable` and `Sendable` for the callback table.
- [hdr] states iOS 26.0, which the pinned iOS 26.2 runtime (`oracle/ORACLE_ENV.json`) has; a probe
  of these three needs an availability condition. Everything else is iOS 2.0 or has no version on
  its page, in which case the entry has none. tvOS is left out where its version is missing.

**Names.** The first label tells the two kinds apart: `axialSpace:` / `radialSpace:`, and with a
headroom `axialHeadroom:space:` / `radialHeadroom:space:`. The extension flags are two `Bool`s
without defaults. `domain` and `range` are optional pointers; `callbacks` is a pointer to a
`CGFunctionCallbacks`, so Swift code passes `&table`.

**The callback types.** The pages print both aliases as plain function types. The callbacks are C
function pointers [K], so a probe passes a closure literal that captures nothing, or a global
function, and hands over its state through `info`. Both aliases assign to explicit
`@convention(c)` function types in their public compile goldens.

**Compile probes.** Each entry names its probe in `compileProbe`; the conformances of a type share
the probe `compile_conformances_<Type>`.

## Documented behavior

The function
- D1. A `CGFunction` wraps a callback with any number of inputs and outputs. [F] For a shading there
  is one input, and as many outputs as the color space has components plus one for alpha. [Qgr]
- D2. `domain` holds a lower and an upper bound per input, lower first and not above the upper. Each
  input is clipped to its interval before the callback sees it. `nil` means no clipping. [new]
- D3. `range` does the same for the outputs, which are clipped after the callback. [new]
- D4. The callback table is copied at creation. [new] Its version should be 0. [K]
- D5. `info` is passed unchanged to both callbacks, and may be `nil`. [ev] [rel] [Qgr] The caller keeps
  the storage alive as long as it is needed, possibly beyond the drawing call. [new]
- D6. `releaseInfo` may be `nil`; otherwise it runs when the function object is deallocated. [K] [rel]
- D7. `init` is failable; the page does not say when it gives `nil`. [new]

The shading
- D8. Kind, geometry, color space, function and flags are fixed at creation, unlike for a
  `CGGradient`, whose geometry is given when it is drawn. [Qgr] The points and radii are in the
  shading's target coordinate space. [ax] [ra] (The guide's example scales the CTM and gives
  geometry in the unit square, so this is user space at drawing time.) [Qgr]
- D9. The color space is the one the function's outputs are expressed in. [ax] [ra]
- D10. The shading keeps the space and the function alive. [ax] [ra]
- D11. An axial shading varies along the line from start to end and is unbounded across it. [ax]
- D12. A radial shading varies between two circles; each intermediate circle has one color, its
  center on the line between the centers and its radius linear between the two radii. [ra] [Qgr] If
  one circle is partly or wholly outside the other the surface is a cone, or a cylinder for equal
  radii. A radius may be 0. [Qgr]
- D13. Without a flag nothing is painted beyond that end. `extendStart` and `extendEnd` each go on
  past their end, with the color at the boundary. [ax] [ra] [Qgr]
- D14. All four initializers are failable; the pages do not say when they give `nil`.

Drawing
- D15. `drawShading(_:)` fills the current clip with the shading. [S] [draw] The current path plays no part;
  clip first to get a shape. [Qgr]
- D16. The callback runs repeatedly while the shading is drawn. [S] The guide says once for each point of
  the gradient. [Qgr]
- D17. The function need not be monotonic or smooth; the guide draws a sinusoidal one. [Qgr]

## How to record

As in [Gradients.md](Gradients.md), "How to record": 64×64 pixels, 8 bits per component, device RGB,
`premultipliedLast`, the stored premultiplied bytes divided by 255, kind `.sample` (tolerance
2/255 per component), one drawing per context. The first row in memory is the top one; the points below are in
user space with y up and name the pixel whose center is (x + 0.5, y + 0.5), column x, row 63 - y.

- Keep every sampled center at least 1.5 pixels from the painted area's edge, from a clip's edge,
  from a circle that bounds the shading, and from a parameter where the color jumps.
- Sample at least three points inside the ramp at unequal distances, two points with the same
  parameter, and points outside on both sides where the geometry permits this.
- U26's extended destination probes instead request 32-bit floating-point RGBA, record the
  unscaled component values, and sample only interior points of the drawn colors. They use the
  same row orientation as the 8-bit samples.
- The plain function is linear between (0.15, 0.35, 0.8, 1) and (0.85, 0.65, 0.2, 1) with domain
  [0, 1] and range [0, 1] four times: the colors of the gradient probes, so that the goldens
  of the two areas can be compared. Axis (16, 32) to (48, 32); concentric radii 8 and 24 about
  (32, 32); the points of the matching gradient probe.
- The callback writes every output on every call. It must be able to run on any thread and any
  number of times: an observation made inside it (U17–U20) goes into storage allocated for the
  probe, behind `info`, guarded by a lock. It records the fact asked for, never a list of calls.
- Keep the storage behind `info` alive to the end of the probe, also past the release of the function.

## Oracle observations (U1–U41)

Names in backticks below refer to public goldens in
`conformance/goldens/CoreGraphics/Shading/`, with the `.json` suffix omitted.
All 22 compile goldens record `compiles: true`, including the two
`compile_typealias_CGFunction*Callback` probes which assign the aliases to
explicit C-convention function types, and the three headroom member probes.

### Callback table and function creation

- U1. Version 0 and both callbacks nil (`callbacks_defaults`).
- U2. Version 7 and nil release callback survive initialization; the read-back
  evaluate callback returns 0.5. Assignment gives version 3, nil evaluate,
  nonnil release (`callbacks_members`).
- U3. Nil evaluate returns nil (`nil_evaluator`).
- U4. Versions 1 and UInt32.max both create and draw the ordinary ramp
  (`callback_version_one`, `callback_version_max`, compare `horizontal_flags_0`).
  D4's version recommendation does not imply rejection.
- U5. Either dimension zero gives nil; either dimension -1 with nil bounds gives
  an object (`dimensions_0_4`, `dimensions_1_0`, `dimensions_negative1_4`,
  `dimensions_1_negative1`). This measures creation only.
- U6. Reversed domain and reversed range both create objects
  (`reversed_domain`, `reversed_range`), despite D2's ordered-bound requirement.
  With domain [1, 0], the callback runs and its input minimum and maximum
  are 0 and 1. Red and green both receive the input. The start extension
  samples are 1 in both channels, all interior samples and the end extension
  are 0 (`reversed_domain_drawing`). With range [1, 0] on red alone, the
  callback again sees minimum 0 and maximum 1. Red is 1 at the start
  extension and all interior samples and 0 at the end extension, while green
  follows the ordinary ramp (`reversed_range_drawing`).
- U7. Two inputs and three outputs create an object (`dimensions_2_3`).
- U8. Self equality and repeated self hash equality are true; separately created
  objects with the same arguments compare unequal (`function_identity`,
  `axial_identity`, `radial_identity`).
- U9. Both class type IDs equal their respective instance CF type IDs and differ
  from each other (`type_identifiers`).
- U10. Replacing the caller table's evaluator leaves the original ramp
  (`copied_table`, compare `horizontal_flags_0`).

### Release of info

- U11. Release count changes from 0 to 1 on dropping the function and the
  callback receives the original pointer (`release_function`).
- U12. Count remains 0 when the function reference is dropped and becomes 1
  when the shading is dropped, with matching pointer, both after drawing and
  without drawing (`release_retained_drawn`, `release_retained_undrawn`).
- U13. Zero dimension gives nil with no release callback; reversed bounds
  create an object whose release calls back once with the original pointer
  (`release_refused_zero_dimension`, `release_refused_reversed_bounds`).

### Shading creation

- U14. Device RGB with three outputs creates an object. Five outputs in device
  RGB and four in device gray give nil (`shading_dimensions_1_3_device`,
  `shading_dimensions_1_5_device`, `shading_dimensions_1_4_gray`).
- U15. Two input dimensions with four outputs create a shading
  (`shading_dimensions_2_4_device`). U14 and U15 show that the guide's
  dimension requirements in D1 are not strictly enforced at creation.
- U16. Negative start or end radii, equal axial points and identical radial
  circles all create objects (`negative_start`, `negative_end`,
  `coincident_flags_0`, `same_circle_flags_0`).

### Callback inputs and lifetime of evaluated colors

- U17. With neither extension and with both, the callback runs and its minimum
  and maximum inputs are exactly 0 and 1 (`input_extrema_false`,
  `input_extrema_true`).
- U18. Domain [0.25, 0.75] spans the entire axial ramp. The extended ends
  correspond to those bounds and the interior is varying
  (`clipped_domain`). This shows rescaling to the domain in addition to
  the clipping described in D2.
- U19. Domains [-1, 2] and [2, 5] with callbacks linear over those intervals
  reproduce the ordinary ramp exactly (`wide_domain`, `shifted_domain`,
  `horizontal_flags_3`). With a nil domain the interior samples also match,
  but the extended ends go slightly beyond the colors at 0 and 1:
  the first red byte is 37 instead of 39 and the first end red byte is 219
  instead of 217 (`absent_domain`, `horizontal_flags_3`). D13's boundary
  color statement is therefore approximate for this nil-domain case.
- U20/U22. The first draw evaluates, creation does not, and a second draw
  into the same destination space while the first context is alive reuses the
  first colors even if callback state changes. Reading pixels does not evaluate. This holds for context-owned
  storage (`callback_owned_unread_unchanged`, `callback_owned_read_unchanged`,
  `callback_owned_read_changed`), caller-owned storage
  (`callback_supplied_unread_unchanged`, `callback_supplied_read_unchanged`,
  `callback_supplied_read_changed`), and reading through the data accessor
  (`callback_supplied_accessor_unchanged`, `callback_supplied_accessor_changed`).
  It also holds when reusing one context (`callback_supplied_reused_unchanged`,
  `callback_supplied_reused_changed`). When the first context is released
  before making the next one, the second draw evaluates again with or without
  a change in state (`callback_supplied_sequential_unchanged`,
  `callback_supplied_sequential_changed`), and changed red is 204/255 instead
  of 51/255. This accounts for `callback_stages` and `changed_callback_state`.
  With both contexts alive and changed callback state, scaling or translating
  the second context preserves the first red value of 51/255 at the new
  geometry and does not call the callback (`callback_live_scaled`,
  `callback_live_translated`). Changing the second destination from device RGB
  to sRGB also reuses the first colors without a call (`callback_live_srgb`).
  Changing it to Display P3 calls the callback again and shows the changed
  color after conversion, for example the first interior red becomes 188/255
  (`callback_live_display_p3`). None of the four probes records evaluation
  during pixel reads. D16 does not describe caching. The destination space
  variants use the named RGB spaces (see
  https://developer.apple.com/documentation/coregraphics/cgcolorspace/displayp3
  and https://developer.apple.com/documentation/coregraphics/cgcolorspace/srgb).
- U21. The callback ran on the calling thread in `calling_thread`.

### Colors

- U23. Device RGB and sRGB samples for the plain axial and concentric radial
  ramps exactly equal the corresponding CGGradient component samples:
  `horizontal_flags_0` / Gradients/`linear_device_components`,
  `axial_srgb` / Gradients/`linear_srgb_components`,
  `concentric_flags_0` / Gradients/`radial_device_components`,
  `radial_srgb` / Gradients/`radial_srgb_components`.
  No difference exceeding 2/255 triggers the conditional strip probes.
  Exact parameter quantization is still unmeasured for shadings.
- U24. The step has the two flat colors away from the discontinuity and the
  narrow band is visible at both sampled middle pixels (`step`, `narrow_band`).
  These samples do not resolve the evaluation grid.
- U25. Quadratic and sinusoidal samples follow the nonlinear functions
  (`quadratic`, `sine`); they do not settle exact evaluation frequencies.
- U26. All six samples arrays are identical for nil and [0, 1] ranges in device
  RGB, sRGB and extended sRGB (`outside_device_false`, `outside_device_true`,
  `outside_srgb_false`, `outside_srgb_true`, `outside_extended_false`,
  `outside_extended_true`). The first interior gray is black, the next
  55/255 and the last two 244/255. The `extended_float_range_nil` and
  `extended_float_range_unit` probes use an extended sRGB shading and a
  destination of the same space, requesting 32-bit floating-point components
  with premultiplied-last alpha. Red and blue vary beyond both unit bounds,
  while green and alpha are fixed. The only difference is the function's
  range pointer. `extended_float_fill_control` draws a solid extended sRGB
  color outside the unit interval into the same format to check whether the
  destination can store those components. All three record context creation
  and actual component and pixel bit depths. The raw components are recorded
  as values because ProbeKit's sample kind accepts only the interval [0, 1].
  See BitmapContext.md [Qctx] for bitmap pixel formats, CGColor.md [Names] for
  extended sRGB, and the public bitmap flags
  https://developer.apple.com/documentation/coregraphics/cgbitmapinfo/floatcomponents
  and https://developer.apple.com/documentation/coregraphics/cgbitmapinfo/byteorder32little.
  All three contexts succeed with 32-bit components and 128 bits per pixel.
  The fill control stores (-0.25, 0.5, 1.25, 1) at every sample
  (`extended_float_fill_control`). With a nil range, shading samples retain
  values outside the unit interval, for example (-0.217391, 0.25, 1.217391, 1)
  at the first sample (`extended_float_range_nil`). With [0, 1] range that
  sample is (0, 0.25, 1, 1), and all other out-of-range components are clipped
  to the respective bounds while in-range values agree (`extended_float_range_unit`).
  Thus the equal 8-bit samples reflect the destination limits, whereas the
  explicit function range clips independently of those limits.
- U27. Color output limits and alpha limit apply: the first interior red
  is 32/255, consistent with 0.25 times 0.5, and alpha is 127 or 128/255
  throughout the sampled interior (`restricted_range`).
- U28. Color outputs are unpremultiplied then premultiplied, with samples
  identical to Gradients/`alpha_interpolation_components`
  (`alpha_interpolation`).
- U29. The gray ramp samples exactly equal Gradients/`gray_components`
  (`gray_ramp`).

### Geometry and flags

The numeric suffix of the shading flag probes is 1 for extendEnd and 2 for
extendStart, the reverse of the single-bit suffixes in Gradients.

- U30. Each flag paints only its own end, with the endpoint color to within
  one byte. The four goldens each for `horizontal_flags_0` through
  `horizontal_flags_3`, `vertical_flags_0` through `vertical_flags_3`,
  and `diagonal_flags_0` through `diagonal_flags_3` match the corresponding
  Gradients horizontal, vertical and diagonal option goldens within 1/255.
- U31. Coincident axial points paint nothing with neither flag; the end flag
  paints the right side and the start flag the left, both flags paint both
  (`coincident_flags_0` through `coincident_flags_3`).
- U32. Concentric, contracting, cylinder and cone samples for all four flag
  combinations match the corresponding Gradients option samples within
  1/255 (`concentric_flags_0` through `concentric_flags_3`,
  `contracting_flags_0` through `contracting_flags_3`,
  `cylinder_flags_0` through `cylinder_flags_3`,
  `cone_flags_0` through `cone_flags_3`). In particular the cone and
  cylinder overlap samples favor the larger allowed parameter as in
  Gradients.md U23–U25, with end extension winning where it covers the
  ramp. The eccentric point case with neither flag exactly matches
  Gradients/`eccentric_point`; the start flag leaves those samples
  unchanged and the end flag paints the outer samples
  (`eccentric_flags_0` through `eccentric_flags_3`).
- U33. Identical circles give clear samples without extensions, start color
  inside with start extension, end color outside with end extension, both
  with both (`same_circle_flags_0` through `same_circle_flags_3`).
  Identical zero-radius points paint the end color throughout with end
  extension, otherwise clear (`same_point_flags_0` through
  `same_point_flags_3`). Distinct zero-radius points are clear with every
  combination (`distinct_points_flags_0` through `distinct_points_flags_3`).
  Negative radii create and paint a partial ramp rather than refusing
  creation (`negative_start`, `negative_end`).

### Context state

- U34. The ramp moves with the drawing transform for both kinds
  (`axial_scale`, `axial_rotation`, `axial_mirror`, `axial_shear`,
  `radial_scale`, `radial_rotation`, `radial_mirror`, `radial_shear`).
  Reusing the shading with a scaled context changes the sampled green
  parameter and the painted extent (`reuse_transform`).
- U35. Rectangular and elliptical clips leave the ramp inside, disjoint
  clips leave two painted regions, and empty clips leave every sample clear
  (`axial_clip_rect`, `axial_clip_ellipse`, `axial_clip_disjoint`,
  `axial_clip_empty`, `radial_clip_rect`, `radial_clip_ellipse`,
  `radial_clip_disjoint`, `radial_clip_empty`).
- U36. Global alpha 0.5 scales premultiplied components and alpha by half,
  within byte rounding (`global_alpha_opaque`, `global_alpha_varying`).
- U37. Normal composites over the background and copy replaces the painted
  pixels, including transparent end color. With flags off the background
  remains outside the ramp. With flags on the start is opaque red; the end
  leaves the background in normal and clears it in copy
  (`blend_normal_0_false`, `blend_normal_0_true`,
  `blend_normal_0p5_false`, `blend_normal_0p5_true`,
  `blend_normal_1_false`, `blend_normal_1_true`,
  `blend_copy_0_false`, `blend_copy_0_true`,
  `blend_copy_0p5_false`, `blend_copy_0p5_true`,
  `blend_copy_1_false`, `blend_copy_1_true`).
- U38. Path remains nonempty after drawing; samples before fill show the
  ramp both within and outside the path, and filling it subsequently
  paints the original green fill color (`preserved_path_and_fill`).

### Headroom

- U39. Both older initializers report 1 in device RGB and sRGB and 0 in
  extended sRGB (`axial_headroom_device_none`, `axial_headroom_srgb_none`,
  `axial_headroom_extended_none`, `radial_headroom_device_none`,
  `radial_headroom_srgb_none`, `radial_headroom_extended_none`).
- U40. In sRGB both initializers give nil for -1, 0, 0.5, 1 and 2
  (the five `axial_headroom_srgb_*` and five `radial_headroom_srgb_*`
  goldens excluding the older initializer's `none`). In extended sRGB
  all five create, reporting 0, 0, 1, 1 and 2 respectively (the five
  `axial_headroom_extended_*` and five `radial_headroom_extended_*`
  goldens excluding `none`).
- U41. In extended sRGB headroom 1 exactly reproduces the older initializer's
  ramp for both kinds. Headroom 2 darkens it; for example the second
  interior axial red goes from 102/255 to 93/255 and radial red from
  130/255 to 119/255 (`axial_extended_paint_none`,
  `axial_extended_paint_1`, `axial_extended_paint_2`,
  `radial_extended_paint_none`, `radial_extended_paint_1`,
  `radial_extended_paint_2`). The axial headroom 2 and older initializer
  samples exactly match Gradients/`headroom_paint` and
  Gradients/`headroom_paint_default`, respectively. The mapping is that of
  Gradients.md U35, applied to the function's colors.

## What Nashi does

From the observations above; each choice the goldens do not decide is listed under "Not probed".

- A ramp is cut into the cells of Gradients.md U15, counted from its device length. The colors are
  the function's outputs at the cell centers, at the centers of one cell beyond each end (the color
  of that extension) and at parameter 0. The domain maps and clips the parameter, so a domain gives
  its bounds at the ends and no domain goes slightly beyond them (U17–U19). Where the function has
  no finite color at the cell beyond an end, that extension takes the color at the boundary (D13).
- The colors are kept while the context that evaluated them lives, for destinations of the same
  space, with device RGB and sRGB counted as one (U20/U22).
- Negative radii act as their absolute values (`negative_start`, `negative_end`), as in Gradients.md U27.
- A 32-bit floating-point bitmap is made only in extended sRGB, premultiplied last, little endian
  (U26). Fills and shadings draw into it under normal and copy.

### Ended the process

Nashi's own traps for what is not determined; no oracle run ended a process here.

- `drawShading(_:)`: what Gradients.md lists under "Ended the process" for a content headroom above 1,
  and such a headroom in a 32-bit destination; other than one input; other than one output per
  color component and one for alpha; a domain that is reversed or not finite; an output that is not
  finite for a color a pixel takes; a ramp of more than 1048576 cells; a half-float destination; in a 32-bit destination, a
  blend mode other than normal and copy.
- `CGShading.init`: a space whose model is not RGB or monochrome, or whose component range is unknown.
- `CGContext.makeImage()` of a 32-bit floating-point bitmap.
- `CGContext.setShadow(offset:blur:color:)`: a shading drawn while a shadow is set, and a fill into a
  32-bit floating-point bitmap under a shadow.

## Not probed

- A reversed domain: `reversed_domain_drawing` shows the domain's first bound in the start extension
  and the second everywhere else, which no one clipping rule that the other goldens allow gives.
  Whole bitmaps of drawings whose callback returns its input, for domains [1, 0] and [0.75, 0.25],
  would settle it.
- How long evaluated colors are kept when a second context has drawn with them and the first is
  released; and what a destination of another length samples while they are kept (Nashi uses the
  kept cells).
- NaN or infinite geometry paints nothing and a non-finite headroom gives `nil`, as for a gradient.
- Drawing a shading whose function has too few
  outputs or another number of inputs, if U14 or U15 makes one: each may read memory nobody wrote or end the
  process. One drawing per case would settle it.
- Arrays shorter than the dimension asks for: they read memory the caller does not own.
- NaN and infinite points, radii, bounds, headroom and outputs: one probe per argument.
- The exact inputs the callback gets and how many there are: a sorted list of distinct inputs for axes of 16, 32 and 64 pixels would show a sampling grid. Black-to-white interior strips at those lengths could compare quantization directly with Gradients.md U15.
- Pixels on the edge of an end that does not extend, on the rim of a circle and at the point of a cone, as
  in Gradients.md: whole bitmaps would settle it.
- Pattern, indexed, CMYK and Lab shading spaces and additional wide-gamut
  shading spaces and bitmap formats: the plain axial ramp in each, after
  `CoreGraphics/ColorSpaces`.
