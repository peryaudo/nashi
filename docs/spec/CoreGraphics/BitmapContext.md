<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BitmapContext

Spec memo for drawing solid shapes into a bitmap `CGContext` (PROMPT.md §7.6 step 2, a baseline
area: nothing under `Sources/`). Documentation summaries are supplemented by the oracle answers
below. Public probes live under `conformance/probes/CoreGraphics/BitmapContext/`; each oracle
citation names the corresponding JSON golden under `conformance/goldens/CoreGraphics/BitmapContext/`.

## Sources

Fetched 2026-12-18 from developer.apple.com (the JSON form of each reference page under
`https://developer.apple.com/tutorials/data/documentation/...`), at most one page per second.
`C` stands for `https://developer.apple.com/documentation/coregraphics/cgcontext`, `P` for
`https://developer.apple.com/documentation/coregraphics/cgpath`, `M` for
`https://developer.apple.com/documentation/coregraphics/cgmutablepath`, `Q` for
`https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d`
(the archived Quartz 2D Programming Guide).

| Tag | Page |
|---|---|
| [C] | C |
| [new] | C/init(data:width:height:bitspercomponent:bytesperrow:space:bitmapinfo:)-10b3i (`bitmapInfo: CGBitmapInfo`) |
| [old] | C/init(data:width:height:bitspercomponent:bytesperrow:space:bitmapinfo:)-4fkaf (`bitmapInfo: UInt32`) |
| [geo] | C/data, C/width, C/height, C/bitspercomponent, C/bitsperpixel, C/bytesperrow, C/colorspace, C/bitmapinfo, C/alphainfo |
| [color] | C/setfillcolor(_:)-8lhn8, C/setfillcolor(gray:alpha:), C/setfillcolor(red:green:blue:alpha:) |
| [alpha] | C/setalpha(_:) |
| [mode] | C/setblendmode(_:) |
| [fill] | C/fill(_:)-7a0rk, C/fill(_:)-6jc4y, C/fillellipse(in:) |
| [clear] | C/clear(_:) |
| [gs] | C/savegstate(), C/restoregstate() |
| [ctm] | C/ctm, C/translateby(x:y:), C/scaleby(x:y:), C/rotate(by:), C/concatenate(_:) |
| [clip] | C/clip(to:)-7cbwq, C/clip(to:)-2eg0, C/clip(using:), C/boundingboxofclippath |
| [reset] | C/resetclip() |
| [path] | C/beginpath(), C/move(to:), C/addline(to:), C/addrect(_:), C/addellipse(in:), C/addpath(_:), C/closepath(), C/ispathempty |
| [fp] | C/fillpath(using:) |
| [P] | P, P/init(rect:transform:), P/init(ellipsein:transform:), P/init(roundedrect:cornerwidth:cornerheight:transform:) |
| [M] | M, M/init(), M/addrect(_:transform:), M/addellipse(in:transform:), M/addroundedrect(in:cornerwidth:cornerheight:transform:) |
| [rule] | https://developer.apple.com/documentation/coregraphics/cgpathfillrule, with its two case pages |
| [ai] | https://developer.apple.com/documentation/coregraphics/cgimagealphainfo, with the pages of `init(rawValue:)`, `premultipliedLast`, `premultipliedFirst`, `noneSkipLast`, `last` |
| [bi] | https://developer.apple.com/documentation/coregraphics/cgbitmapinfo, with the pages of `init(rawValue:)` and `byteOrder32Big` |
| [bm] | https://developer.apple.com/documentation/coregraphics/cgblendmode, with the pages of `normal` and `copy` |
| [Qov] | Q/dq_overview/dq_overview.html |
| [Qctx] | Q/dq_context/dq_context.html |
| [Qcol] | Q/dq_color/dq_color.html |
| [Qaff] | Q/dq_affine/dq_affine.html |
| [Qpath] | Q/dq_paths/dq_paths.html |

## Scope

The behavior of the types `CGContext`, `CGPath`, `CGMutablePath`, `CGPathFillRule`, `CGBlendMode`,
`CGImageAlphaInfo` and `CGBitmapInfo` as far as the tags above name their members. Of their entries
in `api-docs/CoreGraphics.json` only those of `CGPathFillRule` have this area.

- The entries of `CGContext` and its members are in `CoreGraphics/CGContext`
  ([CGContext.md](CGContext.md)), those of the two path types in `CoreGraphics/CGPath`, those of
  `CGBlendMode` in `CoreGraphics/BlendModes`, and those of `CGImageAlphaInfo` and `CGBitmapInfo` in
  `CoreGraphics/CGImage` (ADR-0186, amendment of 2026-12-19), which also lists the remaining
  cases of `CGImageAlphaInfo`. Their compile probes written here stay here, and the entries name them.
- The other blend modes and transparency layers are specified in `CoreGraphics/BlendModes`.
  Stroking, curves and arcs, gradients, shadows, images, text, PDF, masks and the path queries
  belong to other areas.
- `CGColor`, `CGColorSpace` and `CGColorSpaceCreateDeviceRGB()` belong to `CoreGraphics/CGColor`;
  `CGAffineTransform` to `CoreGraphics/CGAffineTransform`; `CGRect` and `CGPoint` to
  `CoreGraphics/Geometry`. The probes use them without this area listing them.
- Pixels on the antialiased edge of a shape belong to `CoreGraphics/EdgeCoverage`.
- `Copyable`, `Escapable` and `SendableMetatype`, which some pages list, have no entries.

**The initializer to call.** The documentation shows two. [old] takes the bitmap information as a
`UInt32` and a non-optional color space, and is deprecated from iOS 27.3. [new] takes a
`CGBitmapInfo` and an optional color space; its page states iOS 2.0. The pinned Xcode 26.3
(`oracle/ORACLE_ENV.json`) declares [new], as confirmed by `compiles: true` in the oracle golden
`conformance/goldens/CoreGraphics/CGContext/compile_CGContext_init_data_bitmapInfo.json`.
Every probe here calls [old], passing `CGImageAlphaInfo.premultipliedLast.rawValue`. Both
initializers have entries in `CoreGraphics/CGContext` ([CGContext.md](CGContext.md), U1).

**Compile probes.** Each entry transcribed for this memo names its probe in `compileProbe`. The conformances to
`CaseIterable`, `CustomDebugStringConvertible` and `CustomReflectable` have a probe each, apart from
the grouped `compile_conformances_<Type>`, because the pages do not say since when they hold and the
pinned SDK might have lacked them. The oracle recorded `compiles: true` for all four separate
probes: `compile_conforms_CGImageAlphaInfo_CaseIterable`,
`compile_conforms_CGImageAlphaInfo_CustomDebugStringConvertible`,
`compile_conforms_CGBitmapInfo_CustomDebugStringConvertible` and
`compile_conforms_CGBitmapInfo_CustomReflectable`.

Availability is what each page states. A platform for which a page gives no version is left out of
the entry; [C], [P], [M], [bm], [ai] and [reset] give none at all.

## Documented behavior

Creation [old] [new] [Qctx]
- The parameters and result below are described on [new]; [old] has a declaration only.
- `data` is the memory to draw in, at least `bytesPerRow * height` bytes; `nil` makes the context
  allocate its own. With `nil`, a `bytesPerRow` of 0 means that the context computes the value.
- `width` and `height` count pixels. Indexed color spaces are not supported.
- The result is `nil` when the context cannot be created.
- Bits per component, color space and alpha option together fix the pixel format. [Qctx] lists the
  supported ones; 32 bits per pixel with 8 per component in RGB appears with the alpha options
  `noneSkipFirst`, `noneSkipLast`, `premultipliedFirst` and `premultipliedLast`, and not with
  `last` or `first`.
- `premultipliedLast` stores alpha in the last byte of each pixel and the color components already
  multiplied by alpha [ai] [Qctx]. `noneSkipLast` has no alpha channel [ai]. The raw values of the
  cases are not on the pages.

Reading back [geo]
- `data` returns the pointer given at creation, or the memory the context allocated (safe to read
  from iOS 4.0). The other properties return the parameters of the bitmap.

Coordinates [Qov] [Qctx] [Qaff]
- The origin of a bitmap context made this way is the lower-left corner, x to the right, y up;
  UIKit's flipped system applies only to contexts UIKit makes.
- The CTM of a new context is the identity.

Fill color and alpha [color] [alpha] [Qcol]
- `setFillColor(red:green:blue:alpha:)` sets the fill color space to DeviceRGB and the color;
  `setFillColor(gray:alpha:)` does the same in DeviceGray; `setFillColor(_:)` takes a `CGColor`.
- A gray or alpha outside 0...1 is clamped. The page of the RGB setter gives the range of red, green
  and blue without saying what happens outside it.
- Color arguments are not premultiplied by the caller [ai].
- `setAlpha(_:)` sets a second, global alpha (clamped to 0...1), by default 1 [Qcol]; it
  multiplies the alpha of the color.

Filling and clearing [fill] [fp] [clear]
- `fill(_:)` for one rectangle or an array, and `fillEllipse(in:)`, paint with the current fill
  color, take user-space coordinates, and discard the current path.
- `fillPath(using:)` fills the current path under the rule (nonzero winding by default), treats an
  open subpath as closed, and then empties the path.
- `clear(_:)` makes the rectangle (user space) transparent in a bitmap context.

Normal blend [bm] [Qcol] [Qpath]
- `normal` is the default mode and paints the source over the background, per component
  `alpha * source + (1 - alpha) * background`. In the premultiplied terms [bm] uses, that is
  `R = S + D * (1 - Sa)` with S and D premultiplied; the alpha channel follows the same rule. (The
  second form is derived here from the first.)
- `copy` replaces the destination: `R = S`.

Graphics state [gs] [Qov]
- `saveGState()` pushes a copy of the state; `restoreGState()` makes the state on top of the stack
  current and removes it from the stack. Of what this area touches, the state holds the CTM, the
  clip, the fill color and its space, the alpha value and the blend mode.
- The current path is not in the state: saving and restoring leave it alone. Pixels are not either.

Transformations [ctm] [Qaff]
- `translateBy`, `scaleBy`, `rotate(by:)` and `concatenate(_:)` change the user coordinate system.
  `concatenate(t)` gives `new CTM = t * old CTM`, so the newest transformation acts on a point first.
- `rotate(by:)` takes radians; positive turns counterclockwise in the unflipped system, and appears
  clockwise when the CTM already flips the y-axis. A negative scale factor mirrors.

Clipping [clip]
- `clip(to:)` and `clip(using:)` intersect the clip with a rectangle, with the union of an array
  of rectangles, or with the interior of the current path (open subpaths taken as closed). All
  three then empty the current path. An empty array or path leaves the clip as it was on the
  oracle instead of emptying it (U22). Clipping to a zero-width rectangle empties the clip
  (`clip_empty_rect`, U22). [reset] carries a declaration and no text; the oracle
  shows that it enlarges the clip to the entire bitmap (U22).
- `boundingBoxOfClipPath` is the smallest rectangle that holds the clip path, control points
  included.

Paths [path] [P] [M] [rule]
- A context has one current path. `beginPath()` discards it. Points pass through the CTM when they
  are added, `addPath(_:)` included, so a later change of the CTM does not move them.
- `closePath()` adds a line to the start of the subpath, and does nothing on an empty path or a
  closed subpath. A segment added after it starts a new subpath at that same point.
- The documentation describes `addRect` as counterclockwise from the bottom-left corner and
  ellipses (Bézier approximations inscribed in their rectangle) and rounded rectangles as clockwise.
  On the oracle, rectangles, ellipses and rounded rectangles all wind counterclockwise in
  the untransformed y-up coordinate system, for the context methods, mutable path methods
  and path initializers tested in U25. This contradicts the documented direction for
  ellipses and rounded rectangles.
- A rounded rectangle's corners are quarters of an ellipse with axes `cornerWidth` and
  `cornerHeight` [P] [M]. The oracle shows that these are radii (U23), clamped independently
  to half the corresponding side, with negative radii giving square corners in the tested
  case (U24).
- A `transform` argument is applied to the shape before it joins the path; the `CGPath`
  initializers take an optional pointer, the `CGMutablePath` methods a value, by default the identity.
- Nonzero winding: the interior is where signed crossings do not sum to 0. Even-odd: where the
  number of crossings is odd.

## How the probes record

- A sample reads the four bytes of a pixel through `data` at
  `row * bytesPerRow + column * 4` (the context's own `bytesPerRow`), divides each by 255 and records
  it with the kind `.sample` (tolerance 2/255 per component, PROMPT.md §7.3). The values are the
  stored, premultiplied ones; they are not divided by alpha.
- The context is RGBA, 8 bits per component, device RGB, `premultipliedLast`, from 20 to 64 pixels
  on a side (up to 168 for the unequal-corner and clamping probes, to separate the curves by
  enough pixels), except
  where the probe is about the size or the format; it is kept alive while `data` is read.
- The center of a sampled pixel keeps at least 1.5 points from every edge, and each probe
  takes some inside and some outside. Corner points of rounded shapes need the same distance from the curve.
- Counts, booleans, `ctm` and `boundingBoxOfClipPath` are recorded as values.
- Inputs are chosen so that the candidate answers differ by more than the tolerance: unequal red,
  green and blue, and shapes that are not symmetric about the middle of the bitmap.

## Oracle answers to unspecified behavior

Creation and memory
- U1. The first row in memory is the top (highest user-space y), as `row_order` shows.
- U2. All sampled pixels in newly allocated memory are zero (`initial_memory`).
- U3. Caller memory retains its contents and pointer, and fill blends over it. The supplied
  stride is 96 and the original pixel is [0.12549, 0.25098, 0.376471, 1]; after blending it is
  [0.564706, 0.12549, 0.188235, 1] inside the fill (`caller_memory`).
- U4. Automatic strides at widths 1, 10, 16, 17 and 100 are 32, 64, 64, 96 and 416 bytes,
  consistent with rounding up to a multiple of 32. Each has 32 bits per pixel, 8 per
  component, `alphaInfo.rawValue` and `bitmapInfo.rawValue` both 1, non-nil data and a
  color space equal to DeviceRGB (`automatic_stride`).
- U5. The gray space with `premultipliedLast` succeeds (`create_gray_space`). The other
  seven requests return nil (`create_zero_width`, `create_zero_height`, `create_negative_width`,
  `create_short_stride`, `create_odd_stride`, `create_straight_alpha`, `create_five_bits`).
- U6. Raw alpha values for `premultipliedLast`, `premultipliedFirst`, `noneSkipLast` and `last`
  are 1, 2, 5 and 3. `CGImageAlphaInfo(rawValue: UInt32.max)` is non-nil. `byteOrder32Big`
  is 16384, `normal` and `copy` are 0 and 17, and `winding` and `evenOdd` are 0 and 1
  (`enum_values`).
  `CGBlendMode.RawValue` is `Swift.Int32` (`blend_raw_type`); initialization with
  2147483647 succeeds and preserves that raw value (`blend_maximum`).
  `CGImageAlphaInfo.allCases` has type `[CGImageAlphaInfo]` (`isArray: true`)
  and ordered raw values 0 through 7 (`alpha_case_collection`).
- U7. `noneSkipLast` stores fourth bytes 255, 128 and 0 for the opaque fill, translucent fill
  and untouched pixel, respectively (`format_skip_last`). The translucent sample is
  [0.501961, 0.12549, 0.25098, 0.501961], as in `format_big_endian` (RGBA with
  `premultipliedLast` and `byteOrder32Big`). `format_first` stores ARGB, with the same
  translucent sample reordered to [0.501961, 0.501961, 0.12549, 0.25098].

Color and alpha
- U8. Default fill is opaque black (`default_fill`).
- U9. RGB components -0.5 and 1.5 clamp to 0 and 1 before premultiplication, including with
  alpha 0.5 (`rgb_clamp`).
- U10. Gray values 0.25, 0.5 and 0.75 arrive as equal RGB components quantized to
  0.25098, 0.501961 and 0.74902 (`gray_fill`). `gray_alpha_clamp` also confirms
  clamping of the tested gray and alpha inputs.
- U11. The tested sRGB and generic gray colors arrive unchanged apart from quantization in
  DeviceRGB (`color_spaces`): [0.2, 0.501961, 0.8, 1] and [0.501961, 0.501961, 0.501961, 1].
  The tested DeviceRGB color in sRGB is likewise consistent with premultiplication and
  quantization alone ([0.141176, 0.34902, 0.560784, 0.701961], `color_device_to_srgb`).
- U12. A second global alpha replaces the first (0.5 twice produces 0.501961 stored alpha,
  `alpha_replacement`). Color alpha and global alpha multiply (`alpha_product`, stored alpha 0.25098).

Filling, clearing, blending
- U13. The tested negative rectangles behave as standardized rectangles for fill, clear,
  clip and ellipse fill (`negative_rect`, `clear_negative_rect`, `clip_negative_rect`, `ellipse_negative`).
- U14. A rectangle of width 0 and height 24, a rectangle of width 24 and height 0,
  `.null` and an empty rectangle array paint nothing at the samples (`empty_rect`,
  `empty_rect_height`, `null_rect`, `empty_rect_array`). An ellipse with width 0 and
  height 24 also leaves every sample transparent (`empty_ellipse`). `.infinite` paints
  the entire sampled bitmap (`infinite_rect`).
- U15. The overlapping rectangles are painted once: both overlap and single-rectangle pixels
  have alpha 0.501961 (`overlapping_rects`).
- U16. Clear respects the clip and CTM, clears fully even at global alpha 0.25 in `.copy` mode,
  and discards the current path (`clear_state`, `pathEmpty: true`). It also clears fully at global
  alpha 0.25 in `.normal` mode (`clear_normal_alpha`): the global alpha does not weaken it.
- U17. Normal blends match the documented formula within tolerance. The samples over opaque,
  translucent and transparent destinations have alpha 1, 0.752941 and 0.501961 respectively
  (`normal_blend`). Copy replaces the opaque destination with the translucent source
  ([0, 0.12549, 0.501961, 0.501961], `copy_blend`).
- U18. Empty `fillPath` returns, keeps the path empty and paints nothing (`empty_fill_path`).

State, transformation, clip
- U19. Unmatched restore returns and keeps the CTM (translation 20, 20), clip ([0, 0, 24, 24])
  and fill color (`unmatched_restore`).
- U20. Two nested saves restore the alpha, fill color, CTM, clip and blend mode, as shown by
  the distinct blended regions [0.811765, 0.313725, 0.188235, 1] and
  [0.188235, 0.439216, 0.811765, 1] and unchanged background (`nested_state`).
- U21. A zero scale on one axis prevents painting newly specified rectangles, and restoring recovers drawing (`singular_scale`).
- U22. Disjoint rectangles clip to their union, leaving the gap unpainted even though the
  bounds are [0, 0, 64, 64] (`clip_rect_union`). Clipping to an empty array or an empty path
  changes nothing. On a new context the whole bitmap stays paintable with bounds [0, 0, 64, 64]
  (`clip_empty_array`, `clip_empty_path`); after a clip to [20, 20, 24, 24] the bounds stay
  [20, 20, 24, 24], the center is painted and the corners are not
  (`clip_empty_array_restricted`, `clip_empty_path_restricted`).
  Clipping to [32, 20, 0, 24] after clipping to [20, 20, 24, 24] empties the clip:
  the subsequent full-bitmap fill leaves every sample transparent, including the two
  samples inside the earlier clip (`clip_empty_rect`).
  Bounds are in user space: initial [0, 0, 64, 64], scaled [0, 0, 32, 32], rotated
  [0, -32, 32, 32] (`clip_bounds_transformed`). Reset enlarges the clip to the whole bitmap
  despite a saved smaller clip, and restore brings back [20, 20, 24, 24] (`reset_clip`).

Paths
- U23. Corner dimensions are radii: the corner sample five points in from both sides of a
  60-point square with radius 24 is outside (`rounded_radii`).
- U24. Half-side radii give samples consistent with the inscribed circle (`rounded_half`); zero
  gives square corners (`rounded_zero`). Unequal radii 60 by 24 give an unpainted sample at
  (27, 6) and a painted one at (6, 27) (`rounded_unequal`), so `cornerWidth` is the horizontal
  radius. Negative radii -24 return normally with the sampled square corners painted
  (`rounded_negative`).
  Radii that exceed half the side are clamped to half the side: with 48 in a 60-point square the
  call returns normally, (7, 7) and (7, 56) are unpainted and (13, 13) is painted
  [1, 0.25098, 0, 1] (`rounded_above_half`). The center of (13, 13) lies 11.5 points in from both
  sides. An arc of the requested radius 48 would leave it outside (51.6 points from the arc's
  center); the arc of radius 30 holds it (26.2 points). By themselves the three samples bound a
  circular corner's radius to between about 18.8 and 39.3 points; half the side, 30, is the
  clamp in that range.
  Each radius is clamped independently to half its own side. In the 120-point square
  with requested radii (96, 24), the samples (10, 14) and (31, 9) are respectively
  transparent and painted, consistent with (60, 24) and ruling out proportional
  reduction to (60, 15) (`rounded_one_dimension_above_half`). In the 160 by 80 rectangle
  with requested radii (120, 80), samples (35, 10) and (24, 27) are respectively
  transparent and painted, consistent with (80, 40) and ruling out proportional
  reduction to (60, 40) (`rounded_both_dimensions_above_half`). With requested radii
  (70, 70) in that rectangle, samples (30, 9) and (15, 28) are respectively transparent
  and painted, consistent with (70, 40) and ruling out clamping both to 40
  (`rounded_equal_radii_oblong`). In all three probes the center is painted and the last
  sample outside the rectangle is transparent.
  `CGMutablePath.addRoundedRect` with radius 24 gives the same samples as the `CGPath`
  initializer (`rounded_mutable`, `rounded_radii`).
- U25. Both nested rectangles and a rectangle with an inner ellipse have a hole only under
  even-odd: the center (32, 32) is painted [1, 0.25098, 0, 1] in `nested_rect_winding` and
  `nested_ellipse_winding`, and transparent in `nested_rect_evenOdd` and `nested_ellipse_evenOdd`.
  Inside a polygon whose points are given counterclockwise (y up), the center of a
  `CGMutablePath.addRect` and that of a `CGMutablePath.addEllipse` are both painted under nonzero
  winding (`mutable_rect_absolute_winding`, `mutable_ellipse_absolute_winding`); a clockwise shape
  would have left a hole. The same enclosing polygon and fill rule give a painted center
  [1, 0.25098, 0, 1] for `CGContext.addRect` and `addEllipse(in:)`
  (`context_rect_absolute_winding`, `context_ellipse_absolute_winding`), for all three
  `CGPath` shape initializers (`rect_initializer_absolute_winding`,
  `ellipse_initializer_absolute_winding`, `rounded_initializer_absolute_winding`), and
  for `CGMutablePath.addRoundedRect` (`mutable_rounded_absolute_winding`). All eight
  tested constructions therefore wind counterclockwise, which agrees with the documented
  rectangle direction and contradicts the documented ellipse and rounded rectangle directions.
- U26. Path transform precedes the context CTM (the translation is scaled too), as the painted
  sample at (36, 27) and unpainted sample at (20, 43) show (`path_transform_order`).
- U27. Three `addLine(to:)` calls without an initial current point return normally and the
  subsequent fill paints nothing at the sampled triangle points (`line_without_point`).

## Documented behavior the goldens confirm

- Color and alpha: `rgb_fill`; `alpha_clamp` (global alpha -0.5 paints nothing, 1.5 paints opaque).
- Filling and clearing: `fill_ellipse`, `clear_rect`; `fill_discards_path` and
  `ellipse_discards_path` (`pathEmpty: true`, and the earlier rectangle stays unpainted).
- Transformations: `translate`, `scale`, `mirror`; `rotate` (positive is counterclockwise);
  `concatenate` (translation 20, 20 and then scale 2 give the CTM [2, 0, 0, 2, 20, 20]).
- Clipping: `clip_rect`, `clip_path`, `clip_even_odd`; `clip_intersection` (bounds
  [20, 20, 24, 24]); `clip_discards_path`, and `clip_path` too (`pathEmpty: true`).
- Paths: `begin_path`, `ellipse_path`, `rect_path_init`, `rect_path_transform`;
  `open_triangle` and `closed_triangle` (equal samples); `path_fixed_at_add` (a later translation
  does not move the path); `path_survives_state` (the path is kept by a restore, and emptied by
  the fill).

## Not probed

Each is "Unspecified: confirm with a probe"; the inputs named would settle it.

- A bitmap too large to allocate.
- Drawing from more than one thread.
- Creation with component widths other than the recorded 5- and 8-bit requests, floating-point
  components, and additional destination color-space models. Vary the width and component
  representation independently, recording success and the resulting pixel format and bytes.
- Other caller-memory pointer alignments. Vary the pointer alignment independently of the
  stride, recording creation and pointer equality.
- The effect of raw bitmap information bits outside the tested alpha cases and byte-order options.
  Request other raw flags separately, recording success and the resulting format if accepted.
- Color objects in color spaces outside the tested generic, device, sRGB, and extended RGB/gray
  families, or fills into destination spaces beyond DeviceRGB, DeviceGray and sRGB. Draw colors
  whose components differ from their converted components and record the stored integer bytes.
- The conversion of nonfinite path segments into raster edges. For the shifted finite-axis
  and scaled cases of `clip_infinite_extent_sizes`, the dimension and origin controls below
  establish dependence on both the current clip extent and the absolute device coordinates.
  The extreme controls give distinct parallel far vertices. Compare instead with a finite
  triangle sharing one extreme vertex, at signed magnitudes 2^16 through 2^24 on the same
  bounded bitmap. Both nonfinite far vertices in the stored rectangle have the same coordinates.
  This would test conversion to a common finite saturation point.
- The finite linear-edge arithmetic. In the extreme controls, absolute and
  relative paths with almost identical slopes begin giving identical maps at
  exponents around 19–21. Compare finite paths with small coordinates and
  explicit slopes `1 ± 2^-k` for k = 12 through 20 against the corresponding
  extreme absolute paths. Record complete alpha maps to distinguish edge slope
  quantization from loss of precision while clipping extreme vertices.
- The projection extent with a fractional or nonrectangular prior clip. The
  origin and boundary controls use integral rectangles. Repeat the infinite-width
  and infinite-height cases with a prior rectangle translated by (0.25, 0.5)
  and with a prior nonfinite path whose reported bounds exclude covered pixels.
  Record bounds and complete alpha maps to distinguish the reported clip rectangle
  from the extent of its raster mask.
- The endpoint displacement and coverage rule for the drifting rays. The boundary
  golden comparisons below establish eighth-grid displacements for most cases.
  Four controls project a ray beyond the side through which that ray first exits
  the prior clip. Compare those cases with a finite ray through its first boundary
  intersection, perturbing that intersection's other coordinate by ±1/16 and ±1/8
  device points and extending the adjusted ray beyond the clip so its other corner
  remains inside the finite path when appropriate. Record complete alpha
  maps. The rule selecting additional one-eighth displacements at points already
  on the eighth grid remains unresolved.
- The path copied by `CGContext.path` at a singular or nonfinite CTM. The current target
  returns nil when the inverse user-space transform is unavailable. Record path presence
  and elements after adding a finite rectangle before applying zero scale or a NaN translation.

## Probe coverage

The compile probes cover the declarations listed by the memo. The public observations below
address the items above (names relative to the public area):

- U1–U4: `row_order`, `initial_memory`, `caller_memory`, `automatic_stride`.
  The row samples are near the first and last rows, at interior positions.
- U5: the eight `create_*` probes isolate the parameter combinations.
- U6–U7: `enum_values` and the three `format_*` probes.
  `blend_raw_type` records the concrete `CGBlendMode.RawValue` type and
  `blend_maximum` records whether initialization with the maximum raw value succeeds
  and what raw value it returns. `alpha_case_collection` records whether
  `CGImageAlphaInfo.allCases` has type `[CGImageAlphaInfo]` and the raw values in
  iteration order. The oracle answers are recorded in U6.
- U8–U12: `default_fill`, `rgb_clamp`, `gray_fill`, `color_spaces`,
  `color_device_to_srgb`, `alpha_replacement`, and `alpha_product`.
- U13–U15: `negative_rect`, `clear_negative_rect`, `clip_negative_rect`,
  `ellipse_negative`, `empty_rect`, `empty_rect_height`, `empty_ellipse`, `null_rect`, `infinite_rect`,
  `empty_rect_array`, and `overlapping_rects`.
- U16–U18: `clear_state`, `clear_normal_alpha`, `normal_blend`, `copy_blend`, and `empty_fill_path`.
- U19–U21: `unmatched_restore`, `nested_state`, and `singular_scale`.
- U22: `clip_rect_union`, `clip_empty_array`, `clip_empty_path`,
  `clip_empty_array_restricted`, `clip_empty_path_restricted`, `clip_empty_rect`, `clip_bounds_transformed`,
  and `reset_clip`. The restricted pair starts from a central clip, to distinguish keeping the
  existing clip from emptying it and from resetting it.
- U23–U24: `rounded_radii`, `rounded_half`, `rounded_zero`, `rounded_unequal`,
  `rounded_above_half`, `rounded_one_dimension_above_half`, `rounded_both_dimensions_above_half`,
  `rounded_equal_radii_oblong`, `rounded_negative`, and `rounded_mutable`. The unequal-corner
  probe uses a 120-point square with corners 60 by 24 and transposed off-diagonal samples to distinguish the axes.
  The negative case uses -24 to distinguish square corners from the absolute radius.
  The above-half case uses 48 with an intermediate corner sample to distinguish a clamp
  at 30 from the requested radius.
- U25–U27: the four nested rectangle/ellipse winding and even-odd probes,
  `mutable_rect_absolute_winding`, `mutable_ellipse_absolute_winding`,
  `context_rect_absolute_winding`, `context_ellipse_absolute_winding`,
  `rect_initializer_absolute_winding`, `ellipse_initializer_absolute_winding`,
  `rounded_initializer_absolute_winding`, `mutable_rounded_absolute_winding`,
  `path_transform_order`, and `line_without_point`.

The holdout covers RGB filling, combined alpha, normal and copy blend modes, rectangle clearing,
translation, scaling, mirroring, rotation, concatenation, rectangle and ellipse-path clipping,
rounded rectangle and ellipse paths, even-odd nested rectangles, the CTM at path addition,
open triangular paths, and nested graphics state. It also covers one-dimension corner clamping,
clipping to an empty rectangle after a restricted clip, and context ellipse winding. It uses
different component values, shape inputs or sample positions from the corresponding public observations.
The new observations also cover DeviceGray storage and conversion, exact normal-blend
quantization, nonfinite global alpha, extended linear gray color objects, and caller-memory
strides with different color, size, stride or destination inputs.

## Rectangle implementation scope

BitmapContextFills uses the U1–U17 rectangle observations and U19–U21
for state and transformations.
BitmapContextPaths uses PathCore geometry and the FreeType grayscale outline
rasterizer selected in ADR-0252, with pixman compositing. The current path is
stored in device coordinates and the saved graphics state carries the clip mask.
The U22 intersection observations are satisfied by multiplying the masks; U23–U27
use the existing counterclockwise shapes, independent rounded radius clamps and
implicit subpath closure. The fill and clip calls consume the current path.
For the shape constructors, path equality and agreeing hashes follow the
same-construction comparisons in the CGPath memo, U54. Large finite outlines
are flattened near each raster tile and clipped as oriented contours before
fixed-point conversion when they exceed FreeType’s outline range. This preserves
the winding rule without restricting the stored path geometry. Finite rectangle
clips apply the device-space bounding rectangle rule before raster clipping,
including when the input extends outside the bitmap.
The separate EdgeCoverage memo describes the remaining questions about fractional
rasterization and edge quantization.

### Additional path and clipping oracle answers

- `clip_offset_ellipses` records the first ellipse bounds [5.25, 8.75, 40, 34]
  and the intersection [24.75, 20.25, 20.5, 22.5], matching intersection of the
  input device-space bounding rectangles. After translation and nonuniform
  scale, the reported bounds are [14.333333, 30.333333, 13.666667, 30].
- `clip_rotated_polygons` confirms that bounds are computed from intersected
  device-space bounding rectangles and mapped back through the inverse CTM.
  Even the disjoint rotated polygons have nonempty reported bounds: the
  intersection is [-16, -6, 32, 32] in the rotated coordinates, while all
  sampled pixels are transparent. The overlapping pair also reports bounds
  larger than its geometric intersection. The mask intersection determines
  drawing independently of the reported bounds. This contradicts a reading
  of [clip] in which the bounds enclose only the actual clipped region.
- `zero_sized_path_rectangles` records nonempty paths before the fill for
  all three constructions and all three zero-size combinations, transparent
  samples and an empty path afterward.
- `nonfinite_path_rectangles` records nonempty paths for immutable and mutable
  rectangle builders for all twelve component/value combinations. Context
  `addRect` rejects NaN in any component and positive infinity in the origin,
  but retains the tested infinite extents and negative infinite origins.
  Every tested fill consumes the path and leaves the samples transparent.
- `nonfinite_rounded_radii` records nonempty paths for both builders. The
  immutable NaN-radius shapes leave all samples transparent, while mutable
  NaN-radius shapes have the same sampled pixels as positive infinite radii
  (consistent with clamping to half the side). Negative infinite radii give
  the sampled square corners in both builders. All fills consume the path.
- `fill_path_singular_ctm` records a nonempty path before filling, an empty
  path afterward and opaque interior pixels. A singular CTM applied after
  path construction does not suppress the existing device-space path fill.

- `path_construction_singular_ctm` records a nonempty current path for each
  rectangle, ellipse, prebuilt path, move and line under a zero horizontal
  scale. The collapsed geometry is retained in the current path.
- `clip_singular_ctm` records [0, 0, 64, 64] before either clip operation
  under the same singular CTM. Both operations consume the path and return
  the nonnull bounds [0, 16, 0, 32], consistent with reporting device-space
  bounds when the CTM cannot be inverted. The samples after both finite and
  infinite rectangle fills are transparent. Restoring the saved graphics
  state restores the original clip bounds and makes the subsequent full
  rectangle fill opaque. The recorded transparent fills do not establish
  the coverage of a singular clip independently of the singular CTM.

- `clip_rotated_curves` records identical device-space control and clip bounds
  [36.604599, 38.316916, 55.290803, 50.866168] for the rotated ellipse and
  rounded rectangle, matching the transformed defining rectangle. Their
  tight curve bounds differ: [43.156329, 45.658285, 42.187343, 36.18343] and
  [40.225559, 42.269577, 48.048882, 42.960846], respectively. With the rotation
  still in place both clip queries return [-37.314791, -36.825356, 74.629582,
  73.650713], consistent with mapping the device bounding rectangle back
  through the inverse CTM. The defining rectangle contributes to the control
  bounds even where its corners are beyond the transformed curve or controls.
- `clip_degenerate_rectangles` records identical bounds and samples for both
  clipping entry points. Zero width, zero height and both zero retain their
  nonnull input bounds (also after the prior clip when contained within it),
  while all sampled pixels remain transparent. A positive-size rectangle
  disjoint from the prior clip produces null bounds and transparent samples;
  on a fresh context it instead retains its finite bounds and paints inside.
  The null rectangle leaves the previous clip unchanged, including its
  samples and bounds, whether the prior clip is restricted or full. Adding
  the null rectangle to the current path leaves it empty. Every clip call
  leaves an empty current path.

- `clip_nonfinite_rectangles` records unchanged bounds and samples for NaN
  in any rectangle component or positive infinite origins in both entry
  points. Direct clipping also leaves the prior clip unchanged for negative
  infinite origins and extents. In contrast, adding a rectangle with negative
  infinite origin and clipping produces null bounds and transparent samples;
  negative infinite extents preserve the reported prior bounds but leave all
  samples transparent. Both entry points retain the prior clip for
  `CGRect.infinite`, and yield null bounds and transparent samples when the
  positive infinite extent starts beyond the bitmap.
- A direct clip with positive infinite width and finite height reports the
  visible width and zero height; with positive infinite height it reports
  zero width and the visible height. Both leave all sampled pixels transparent.
  The corresponding path clips report the intersection of their nominal
  unbounded rectangle bounds with the prior clip. Their samples include
  opaque and half-covered pixels on a descending diagonal despite some
  lying outside the reported bounds. The current implementation extends
  the finite edge diagonally in the direction of the infinite extent and
  integrates coverage on the scanline grid, assigning half coverage byte 128
  as recorded in these samples.

- `clip_infinite_extent_coverage` records complete alpha maps and clip bounds
  for 78 combinations. Under identity, the context builder and mutable builder
  give a strip extending diagonally from the finite edge in device coordinates.
  Varying the origin or finite extent retains this general shape, but does not
  always retain exactly parallel edges. The immutable builder
  instead gives an axis-aligned unbounded rectangle. All three report the
  nominal unbounded rectangle intersected with the bitmap. Fractional identity
  maps are consistent with a 256-unit scale for the diagonal strips and
  truncation on a 255-unit scale for the immutable rectangle. The finer
  controls below distinguish truncation from rounding for linear edge coverage.
- Under the tested nonidentity CTMs, the context and immutable builder give
  identical maps and nominal bounds. The finite edge follows the transform,
  but the direction of the unbounded edges changes with the signs of the
  transformed unbounded axis. The mutable builder reports only the transformed
  finite edge bounds and its coverage extends down and left in the tested cases.
  The exact slopes and last-byte quantization of these edges remain unsettled,
  even under identity: shifting the finite axis of the context width case
  produces successive edge alpha bytes 129, 131, 134, 137 and 139 where the
  parallel-ray implementation gives 128. The translated mutable width has one
  edge with alpha 128 along
  the diagonal and the other with successive intermediate bytes 130, 135, 141,
  146, 151 and 155. The finite-edge and ray-sign model does not determine these
  drifting slopes.

### Follow-up observations of nonfinite clip coverage

- `clip_infinite_extent_sizes` records the bounds and every nonzero coverage
  run for 32-, 64- and 256-square bitmaps. The shifted finite-axis identity
  case on the 32-square bitmap has alpha 128 along both diagonal edges,
  whereas the same rectangle on the 16-square bitmap in
  `clip_infinite_extent_coverage` has a drifting upper edge. The scaled
  infinite-width case starts with alpha 70 on the 32-square bitmap, followed
  by edge samples 67, 63, 60, 57, 53 and 50. The 64-square bitmap starts
  with 72 and retains 72 on the next sampled upper-edge rows, as does the
  16-square bitmap. The translated mutable width case has the same
  sequence 130, 135, 141, 146, 151, 155 on the 32-square bitmap as on
  the original 16-square bitmap. These observations establish a bitmap-size
  dependence for some edges, while other drifting edges remain the same.
  The high-corner context and mutable cases on the 256-square bitmap also
  include long runs along diagonals with coverage 128.
- `clip_infinite_extent_corner_sweep` records complete runs while moving
  the original width rectangle along either axis in quarter-point steps.
  The identity case with y = 7.25 records 185, 187, 189 and 190 in consecutive
  rows along an edge. Moving the finite corner changes the drift even on
  the same bitmap, rather than just translating a fixed mask. The sweep
  records the output coverage without exposing the finite endpoints or the
  stored nonfinite segment coordinates.
- `clip_mixed_infinite_path` records identical alpha maps for winding and
  even-odd on each of the two single-shape controls. For the combined path,
  winding retains the overlap and even-odd removes it. The finite-only
  top edge has byte 223 in full-width edge pixels, while the same finite
  edge away from overlap in the combined path has byte 224. The corresponding
  left-edge bytes are 159 and 160. The existing scanline coverage with
  256-unit quantization for the combined path and rectangle coverage for the finite
  control passes this probe.

The ray-sign model gives the correct general direction, but the follow-up
maps do not establish the finite raster endpoint or exact slope and rounding
rule. The same scaled rectangle yields different edge bytes on 16-, 32- and
64-square contexts, and the same bitmap size yields different drift after
quarter-point changes to its corners. Exact reproduction of this nonfinite
geometry is outside the `CoreGraphics/BitmapContextPaths` goal. Its existing
probes retain their oracle results, and the discrepancies are recorded in
`docs/known-gaps/CoreGraphics/BitmapContext.md`. The follow-up item
`CoreGraphics/BitmapContextNonFinite` uses the separate path-element, device-size,
current-clip and finite-edge controls below to refine the ray model.

The following public controls have oracle goldens.

- `clip_infinite_extent_elements` traverses both standalone path builders and
  the context path produced by each of the three builders with `applyWithBlock`.
  Rectangles have one positive infinite extent, a finite extent of 5 and finite-axis
  origins 4, 7.25 and 8. Each context is observed before clipping, in its original
  user space and after returning to identity. The standalone builders are also
  observed with their default transforms and explicit identity, translation and
  nonuniform scale. Each element records its type and every defined point, with
  finite coordinates as numbers and NaN, positive infinity and negative infinity
  as distinct strings. Path presence is recorded separately. This distinguishes
  construction of nonfinite segments from their later conversion to raster edges.
  All 156 path-presence observations are true. The default immutable rectangle retains
  infinity in the unbounded coordinate and a finite value in the other coordinate.
  Passing an explicit identity transform or using
  the mutable builder gives NaN in the other coordinate. For context paths, identity
  preserves the elements of an added path, while `addRect` gives the same nonfinite
  points as the explicitly transformed builder. Under translation and scale the context
  and immutable builders give one infinite and one NaN coordinate in device space;
  the mutable builder gives two NaNs. Returning the copied path in the original
  transformed user space gives two NaNs for all three builders. This is consistent with
  applying affine arithmetic to the stored points at each transformation.
  The target now retains those nonfinite elements and classifies its unbounded raster
  rays by their stored far-point coordinates. A finite secondary coordinate selects an
  axis-aligned ray, two nonfinite coordinates select the diagonal signs, and two
  NaNs select the finite-edge bounds and down-left ray of the observed transformed mutable
  cases. The construction control below compares explicit builder transforms and context
  path copies at both the element and raster levels.
- `clip_infinite_extent_dimensions` crosses the width and height cases with identity
  and nonuniform scale. Around each of 16, 32 and 64, it changes one bitmap dimension
  by one pixel while holding the other fixed, with the square as a control. Each
  case is repeated on a 72-by-72 bitmap clipped first to the same finite rectangle
  as the smaller bitmap's extent. Bounds and lossless nonzero alpha runs are
  recorded for every memory row. Matching the smaller extent in user coordinates
  allows comparison across device sizes and across prior clip sizes in the fixed
  larger bitmap.
  For the identity infinite-width case the first five partial upper-edge bytes are
  129, 131, 134, 137 and 139 for widths of 16 and heights 15, 16 and 17, but
  128 at widths 15 and 17 with height 16. The same sequences occur with a prior
  finite clip of those dimensions on the larger bitmap. For scaled infinite-width
  paths at height 32, width 31 gives first edge bytes 73, 76, 80, 84 and 88,
  width 32 gives 70, 67, 63, 60 and 57, and width 33 gives 72 throughout.
  These corresponding restricted cases also agree. The clip extent, rather than
  the allocation alone, can therefore change the rasterized edges. The rule that
  selects the endpoint from the clip extent and initial point remains unspecified.
- `clip_infinite_extent_finite_controls` pairs each infinite-width and infinite-height
  context path with explicit finite quadrilaterals. The identity cases use a
  16-square bitmap and the scaled cases use a 32-square bitmap. Each finite edge
  begins at the corresponding transformed finite corners. Far points extend 24
  or 48 device units along the observed diagonal directions, with independent
  half-unit perturbations of each far point's y coordinate and a joint perturbation
  as a control. The near corner shifts by a quarter unit in x or three quarters
  of a unit in negative y, with an integral control. The complete alpha maps
  compare the effect of a change in edge slope with the bytes produced by a finite
  path rasterizing the same neighborhood.
  The identity integral infinite-width map equals the finite control extending
  48 units with the second far endpoint raised by 0.5, at every pixel. The
  identity shifted-y case equals both parallel controls at every pixel. The
  shifted-x infinite map differs in three pixels from the 48-unit second-plus
  control. For the scaled integral infinite-width map, even the closest tested
  finite control (24-unit second-minus) differs in nine pixels. The comparisons
  establish equivalent finite slopes for some inputs. Endpoint conversion and
  rounding as the initial point and clip extent change remain unspecified.

The public target run after retaining the nonfinite path elements reports
228/233 PASS (5 FAIL). `clip_infinite_extent_elements` passes. The three
original coverage failures and the finite-control probe still disagree on the
drifting diagonal bytes. The dimensions probe stops in ProbeKit when recording
its `CGRect` bounds directly, before comparing its coverage. An explicit array of
the four numeric components, as in `clip_infinite_extent_coverage`, now replaces
the rectangle record and has a fresh oracle golden.

Two further public controls have oracle goldens:

- `clip_infinite_extent_origins` holds the device size at 48 square and uses prior
  finite clips of 16 or 32 square. It moves the clip origin from (0, 0) to (6, 0),
  (0, 3), (6, 3) and (12, 9), with the same device-space displacement applied to
  each infinite-width or infinite-height rectangle. Under nonuniform scale the
  rectangle origin is shifted by the corresponding inverse-scaled distance.
  Bounds and full alpha maps in bitmap memory order allow the maps to be compared
  after compensating for that displacement, separating a clip-relative endpoint
  conversion from an absolute device-coordinate conversion.
  The translated crops do not always agree. In the 16-square identity width case,
  the first five partial bytes are 129, 131, 134, 137 and 139 at origin zero and
  128 throughout at each of the four shifted origins. In the 16-square scaled
  width case, shifts (6, 0) and (0, 3) give respective initial edge sequences
  73, 76, 80 and 70, 67, 63 where the unshifted sequence is 72 throughout.
  Both identity height cases have identical crops across all five origins. In the
  32-square identity width case the shifts (6, 3) and (12, 9) change 16 pixels
  each in the translated crop, while the single-axis shifts preserve it.
  Absolute device coordinates can therefore affect the drifting edge bytes even
  when the relative shape and clip size are held fixed.
- `clip_infinite_extent_construction` compares explicit immutable and mutable
  builder transforms, rectangles added under a context transform (directly or
  from either default path builder), and copies of those context paths added to
  fresh identity contexts. Identity, translation and nonuniform scale are applied
  to both infinite axes with finite-axis origins 4, 7.25 and 8. Each context
  has identity CTM at clipping. Element types and classified coordinates are
  recorded before clipping, followed by clip bounds and the complete alpha map.
  Thus paths with matching observable elements can be compared for differences
  attributable to their construction and copying history.
  All 18 axis, offset and transform groups have exactly two distinct combinations
  of path elements, bounds and alpha map. For identity these split off the default
  immutable context path and its copy from the six other construction routes.
  For translation and scale they split off the default mutable context path and its
  copy. Within each group all matching element lists have identical bounds and
  complete maps. Every context path and its copy agree. The target retains the two
  finite edge points through the same transformations as the far point and classifies
  the reported bounds and ray direction from those coordinates. `CGPath.copy()` returns
  an independent immutable path, consistent with CGPath memo U51–U53 and the `copy_*` probes there.

The public target run with the repaired dimensions probe and added controls reports
228/235 PASS (7 FAIL). The dimensions probe completes recording and fails on
coverage. The construction probe compiles with path copying and fails on the
drifting translated mutable width edge. The origin probe fails on the first
drifting width edge, as do the original coverage and finite-control probes.

The following public controls give finer endpoint comparisons.

- `clip_infinite_extent_boundary_width_16`, `clip_infinite_extent_boundary_width_32`,
  `clip_infinite_extent_boundary_height_16` and `clip_infinite_extent_boundary_height_32`
  use the corresponding 16- or 32-square prior clip on a fixed 48-square bitmap.
  They repeat the identity and nonuniform-scale cases of the origin control,
  including all five prior clip origins. The scaled cases additionally shift
  the finite corners by (0, −0.75), (0, 0.25) and (0.25, 0) in user space at
  origin zero. Each infinite rectangle is compared with finite quadrilaterals
  constructed in device coordinates. For infinite width, each far point lies on
  the lower clip boundary with x equal to the near x plus the vertical distance
  to that boundary plus a perturbation. For infinite height, it lies on the left
  boundary with y equal to the near y plus the horizontal distance to that
  boundary plus a perturbation. Both perturbations independently take all five
  values −1/8, −1/16, 0, 1/16 and 1/8 device points, yielding 25 finite controls
  for each infinite clip. Complete alpha maps are represented by the nonzero
  constant-alpha runs of every memory row. These maps compare the proposed
  boundary displacements directly against the drift at translated and fractional
  corners.
  The infinite maps equal a unique finite control at every pixel in 48 of the 52
  cases. All 13 width-32 and all 13 height-32 cases agree, as do 12 width-16
  and 10 height-16 cases. The unmatched width-16 integral identity case has 10
  differing pixels at its closest control (first delta 0, second +1/8).
  The unmatched height-16 scaled integral, positive y shift and positive x shift
  cases have 10, 6 and 16 differing pixels respectively at their closest controls.
  In each unmatched case at least one nominal ray reaches the right or upper clip
  side before the lower or left side used by the controls. In the earlier finite
  controls the matching integral identity width ray from (4, 13) to (52, −34.5)
  intersects the right boundary at (16, 1.125), one eighth above its nominal
  diagonal intersection. Its extrapolated lower boundary intersection has an
  x displacement of 13/95, so a lower-boundary perturbation of exactly 1/8
  describes a different slope. In the matched cases,
  rounding the other coordinate of the first boundary intersection to the nearest
  eighth (ties to even) reproduces 82 of the 96 independently identified endpoint
  displacements, including all 14 half-eighth displacements. The other 14 are
  additional ±1/8 displacements at intersections already on that grid. The
  general rule selecting those additional displacements is still unspecified.
  For the finite control maps, a comparison of exact polygon pixel areas with
  the recorded bytes gives 1,185 differing pixels across all 1,300 maps when
  truncating coverage times 256, compared with 13,775 when rounding times 256.
  All differences for the truncation comparison are one byte. This establishes
  truncation as the closer linear-edge area rule while leaving edge arithmetic
  and the last coverage byte unresolved.
  The target projects unbounded rays to the pixel extent of the prior clip,
  rounds the other coordinate at their first boundary intersection to the nearest
  eighth, and extends through that point to a common projection side. Linear
  nonrectangular clips use the existing scanline accumulation with truncation
  on the 256-unit scale. The scanline keeps finite vertex coordinates at their
  available precision so clipping a distant finite point does not first erase
  a small slope difference by rounding to the native 26.6 grid. The additional
  eighth-grid shifts remain unresolved.
- `clip_infinite_extent_extreme_width` and `clip_infinite_extent_extreme_height`
  compare the infinite clips with extreme finite quadrilaterals for every integer
  exponent 16 through 24. They repeat both prior clip extents and five cases from
  the boundary controls: identity at origins (0, 0) and (6, 3), scaled at origins
  (0, 0) and (0, 3), and scaled with a −0.75 user-space y shift at origin zero.
  With magnitude M = 2^exponent, the absolute first far point is (M, −M) for
  infinite width and (−M, M) for infinite height. The relative first far point
  adds that same diagonal vector to the first finite corner. In both cases the
  second far point preserves the vector between the two near points, giving a
  finite quadrilateral with two independently located parallel long edges in each
  comparison. Only four vertices have large coordinates and the bitmap stays
  48 square. Complete alpha maps use the same lossless run encoding. The
  comparison tests whether conversion of large finite endpoints has the same
  effect as conversion of nonfinite endpoints.
  Every tested extreme finite control fails to reproduce each infinite map with
  a drifting edge. For example, the closest width-16 integral identity controls
  differ in 15 pixels and the closest height-16 scaled integral controls in 31.
  The stable diagonal cases have matching relative controls. The extreme
  quadrilaterals retain distinct far vertices and parallel edges, whereas the
  nonfinite rectangle element lists contain identical far vertices. A finite
  path with a common extreme vertex remains an untested comparison.
  For finite paths, increasing the magnitude eventually makes absolute and
  relative maps identical even when the geometric slope differs. For example,
  the height-16 integral identity absolute maps differ from their relative
  counterparts in 11 pixels at exponents 16 through 20 and agree at exponents
  21 through 24. The height-16 scaled integral maps differ in 26 pixels at
  exponents 16 through 19 and agree from exponent 20. This records a loss of
  resolution but does not distinguish slope quantization from clipping the
  far endpoints.

The following additional public controls have oracle goldens; their answers follow them:

- `clip_infinite_extent_shared_width` and `clip_infinite_extent_shared_height`
  repeat the two prior extents and all five cases of the extreme quadrilateral
  controls. Each infinite rectangle is compared with a triangle having the same
  near edge and one common far vertex at (M, −M) or (−M, M), respectively, for
  every M = 2^exponent with exponent 16 through 24. Every memory row records
  the nonzero constant-alpha runs, preserving the complete alpha map. These
  comparisons test the common saturation point suggested by the identical
  nonfinite far vertices in the element observations.
- `clip_infinite_extent_slopes_width` and `clip_infinite_extent_slopes_height`
  retain the near-edge geometry of the extreme controls under identity,
  translated identity, nonuniform scale and fractional scaled y displacement,
  for prior extents 16 and 32. Small finite quadrilaterals have a 64-point
  horizontal run, a unit slope or a slope of 1 ± 2^-k for every k from 12 through
  20, and a far edge parallel to the near edge. Each extreme absolute
  quadrilateral at exponents 16 through 24 is also recorded, together with
  a small finite quadrilateral with its geometrically matching slope. All
  comparisons use complete alpha maps represented by lossless runs. The
  short and long paths with matching slopes test loss of precision due to
  far-endpoint clipping independently of the explicit slope sweep.
- `clip_infinite_extent_prior_fractional` compares the integral 16- and 32-square
  prior rectangles with rectangles at origin (0.25, 0.5) and unchanged extent.
  The second infinite-width or infinite-height rectangle is tested with identity
  and nonuniform scale, both fixed and displaced by the fractional device-space
  translation of the prior clip. The prior clip alone and each resulting
  intersection record nullity, four numeric bound components and the complete
  alpha map.
- `clip_infinite_extent_prior_mask` compares two infinite-extent prior path
  clips on a 32-square bitmap with finite rectangular controls occupying their
  nominal reported bounds. The prior width rectangle starts at (4, 8), the prior
  height rectangle at (8, 4), and each has finite extent 5. The diagonal path
  masks extend outside their nominal bounds. Each prior is intersected with a
  second infinite-width or infinite-height path whose finite-axis origin is 4,
  8 or 12, under identity and nonuniform scale. Nullity, numeric bounds and full
  alpha maps are recorded for both the prior alone and the intersections. The
  paired rectangular controls distinguish projection using reported bounds from
  projection using the extent of covered pixels in the prior raster mask.

The target run with the boundary projection and linear coverage changes reports
228/241 PASS (13 FAIL). The six new probes fail on either the unresolved extra
eighth-grid shifts or finite-edge coverage bytes. With the goldens of the six
shared-vertex, slope and prior-clip controls above, the run reports 228/247
PASS (19 FAIL); all 19 are `clip_infinite_extent_*` probes. Regression checks of
`CoreGraphics/EdgeCoverage` report the previously recorded 36/56 PASS (20 FAIL)
with none of its passing-list probes failing.

Answers recorded by these controls:

- In `clip_infinite_extent_shared_width`, some shared-vertex triangle equals the
  infinite map at every pixel in three of the ten cases: translated identity at
  extent 16, identity at extent 32 and translated scale at extent 32. In
  `clip_infinite_extent_shared_height` this holds in six of ten: identity,
  translated identity and translated scale at both extents. No tested exponent
  reproduces the other cases. In particular the identity extent-16 width map
  drifts from alpha 129 while its shared triangles at exponents 20, 21 and 24
  record 128. A single large finite common vertex therefore does not stand for
  the nonfinite vertices in every case.
- In `clip_infinite_extent_slopes_width` and
  `clip_infinite_extent_slopes_height`, the far endpoints at exponents 16 to 24
  give the same map as the 64-point quadrilateral of matching slope in every
  case, except one width case at exponent 17. The one-byte differences the
  target shows in these two probes therefore also occur on short finite edges.
- A single-precision computation of the boundary intersection from a far vertex
  of magnitude 2^21 was compared with 84 edge positions identified in the four
  boundary probes and the finite controls. It reproduces 69 and was not adopted.

For outlines exceeding the signed FreeType point count, each tile first clips
and flattens contours to its neighborhood. If the resulting outline still
exceeds the limit, a scanline sweep accumulates signed crossings together on
the 26.6 grid to evaluate winding or parity before producing coverage. This
keeps large overlapping sets of contours within the rasterizer's representable
range without compositing separate fill masks. The bitmap path unit checks
exercise oversized rectangle arrays, paths, clips and a long single contour.

### Additional public oracle answers

- `gray_bitmap_format` records bits per component and pixel, explicit and automatic stride,
  and alpha and bitmap information for DeviceGray with premultiplied-last alpha. Exact integer
  bytes from a partial-alpha gray fill and two different partial-alpha RGB fills distinguish
  gray-plus-alpha storage from RGBA and distinguish alternative RGB-to-gray conversions.
  The oracle records 16 bits per pixel, automatic stride 64 at width 20, explicit stride 80,
  and both alpha and bitmap information 1. The four samples are [71, 102], [75, 153],
  [106, 153] and [0, 0]. The results are consistent with direct gray and the RGB-to-device-gray
  conversion already implemented from the CGColor memo, followed by premultiplication.
- `normal_blend_quantization` initializes caller memory to known transparent, translucent and
  opaque premultiplied pixels. Four asymmetric fill colors with different color alphas and five
  global alphas are drawn independently over each destination. The interior pixel is recorded as
  four integer bytes with exact comparison, in destination, color, global-alpha order. This
  distinguishes rounding of the source before compositing, rounding of the blended result, and
  the quantization of global alpha. All 60 recorded pixels match rounding each premultiplied
  source component (using the product of the two alphas) to the nearest byte, then adding the
  destination byte multiplied by the complement of the quantized source alpha and rounded
  to the nearest byte.
- `nonfinite_rgb_components`, `nonfinite_rgb_alpha`, `nonfinite_gray_components`,
  `nonfinite_gray_alpha`, `nonfinite_global_alpha`, and `nonfinite_color_object` record the
  result of NaN, positive infinity and negative infinity on a fresh bitmap. The color-object
  case also records whether the public CGColor initializer succeeds. These distinguish clamping,
  treating invalid values as zero, and retaining the prior fill color or alpha. The samples
  show NaN and negative infinity behaving as zero, and positive infinity as one. All six
  tested color object initializations succeed.
- `nonfinite_fill_rect` and `nonfinite_clear_rect` try each nonfinite value separately as x, y,
  width and height, recording interior samples after the operation. They distinguish leaving
  the destination unchanged from treating an infinite extent as covering the bitmap. A positive
  infinite width or height paints or clears all three samples with the other extent spanning
  the bitmap. The tested NaN and negative-infinite extents and all nonfinite origins leave
  the samples unchanged.
- `nonfinite_translate`, `nonfinite_scale`, `nonfinite_rotate`, and `nonfinite_concatenate`
  record the six CTM components and the resulting interior pixel. ProbeKit encodes nonfinite
  floating-point values as their canonical strings. The observations distinguish rejecting a
  transformation, retaining nonfinite CTM components, and suppressing subsequent drawing.
  The oracle retains the nonfinite results of affine multiplication, including NaN from zero
  times infinity. All sampled pixels remain transparent after each transformation.

### Additional creation and color conversion oracle answers

- `color_generic_rgb` and `color_generic_gray` use the public `CGColor(red:green:blue:alpha:)`
  and `CGColor(gray:alpha:)` initializers. `color_extended_rgb`, `color_extended_linear_rgb`,
  `color_extended_gray` and `color_extended_linear_gray` use the extended and extended linear
  color spaces described and observed in the [CGColor memo](CGColor.md) (including its public
  named-space probes). They include mid-range colors and, for extended spaces, components below
  zero and above one. For each source color, the direct color-object fill and the corresponding
  numeric fill setter occupy disjoint rectangles in DeviceRGB, DeviceGray and sRGB bitmaps.
  Each result is an exact pair of integer pixel byte arrays in that order. The mid-range linear
  colors distinguish transfer-function conversion from using components directly, while the
  unequal and out-of-range RGB values distinguish converting before clipping from clipping
  individual input components. `color_object_to_gray` also records the exact DeviceGray bytes
  for DeviceRGB, sRGB, DeviceGray and generic gamma-2.2 gray color objects.
- `create_rgb_order_formats` and `create_gray_order_formats` enumerate every observed public
  `CGImageAlphaInfo.allCases` value (U6), including noneSkipFirst, none, premultipliedFirst and
  noneSkipLast, crossed with raw bitmap order-option inputs 0, 4096, 8192, 12288 and 16384.
  The last value was observed for byteOrder32Big in U6, and the other raw inputs exercise the
  alternative order-option bit patterns without requiring additional constant declarations.
  For each combination the probe records creation success or failure, and when successful,
  bits per pixel, automatic stride, alpha and bitmap information, and exact integer bytes of
  opaque and translucent asymmetric RGB fills. This distinguishes supported combinations,
  component order and storage of alpha or skipped bytes.
- `create_caller_strides` requests a zero, minimum, and two padded strides with caller-allocated
  memory for DeviceRGB and DeviceGray premultiplied-last contexts. It records creation success,
  bits per pixel, resulting stride, pointer equality, the opaque and translucent pixel bytes, and
  sentinel bytes placed in the padding before drawing. This distinguishes rejecting zero stride
  from inferring one and tests whether the padding is preserved.

The color samples are consistent with converting each CGColor from its own space
using the conversion described in the CGColor memo before clamping and
premultiplying. For example the generic-gray 0.5 with alpha 0.6 has byte 88
instead of the numeric gray setter's 77 in all three destinations. Extended RGB
conversion to gray retains out-of-range inputs until after conversion (88 rather
than 77 for the second tested color). The extended linear source samples also
show the transfer-function conversion. The DeviceRGB and sRGB object fills into
DeviceGray both give [75, 153], [106, 153], [51, 255], and DeviceGray and gamma
gray objects both give [5, 153], [32, 179], [128, 255].

For both order-format probes the oracle records the following complete results
for the 8-bit requests in the tested domains:

- RGB accepts alpha raw values 1, 2, 5 and 6 with order 0, 8192 or 16384.
  All other tested pairs return nil. The pixel size is 32 bits. Order 8192
  reverses the bytes of the corresponding order-0 layout. Order 16384 has the
  order-0 layout. Alpha 5 and 6 store the same bytes as 1 and 2 respectively.
- DeviceGray accepts alpha raw values 0, 1, 5 and 7 with order 0 only. All other
  tested pairs return nil. Values 0 and 7 have one byte per pixel, respectively
  premultiplied gray and alpha in the samples. Values 1 and 5 have two bytes,
  premultiplied gray followed by alpha. For the opaque and translucent fills,
  the gray bytes are 145 and 58 and the alpha bytes 255 and 102.
- `create_caller_strides` returns nil for zero stride in both spaces, and accepts
  all three tested nonzero strides with pointer identity and the recorded
  padding sentinel bytes preserved.

### Stride acceptance

The following public probes extend the creation coverage to every accepted 8-bit
DeviceRGB and DeviceGray alpha/order combination observed by the order-format
probes above. They use width 20 and height 4 and independently request both
nil data and a 32-byte-aligned caller buffer large enough for the largest
stride and the automatic allocation. Each records creation, the returned
stride on success, and pointer equality on success with caller memory.

- `create_rgb_stride_default`, `create_rgb_stride_little`, and
  `create_rgb_stride_big` cross alpha raw values 1, 2, 5 and 6 with orders
  0, 8192 and 16384 respectively. Each requests strides 0, 76, 79, 80,
  81, 82, 83, 84 and 112. At 32 bits per pixel and width 20, the minimum
  is 80. The stride 82 distinguishes requiring a multiple of four from
  requiring only an even stride.
- `create_gray_stride_matrix` requests strides 0, 38, 39, 40, 41, 42 and
  72 for the two 16-bit layouts (alpha 1 and 5), and strides 0, 19, 20,
  21, 22 and 52 for the two 8-bit layouts (alpha 0 and 7).
- `create_srgb_stride_matrix` repeats the RGB stride inputs for the
  observed sRGB premultiplied-last default-order layout.

The short strides include both aligned and unaligned requests where
applicable. The exact-minimum and padded strides provide comparison inputs.
The oracle records the same acceptance for allocated and caller memory at
each tested nonzero stride. `create_rgb_stride_default`,
`create_rgb_stride_little`, `create_rgb_stride_big` and
`create_srgb_stride_matrix` accept 80, 84 and 112 and reject the other
nonzero strides. `create_gray_stride_matrix` accepts 40, 42 and 72 for
16-bit gray, and 20, 21, 22 and 52 for 8-bit gray, rejecting the other
nonzero requests. Each successful nonzero request returns that stride and
preserves the caller pointer when supplied. Zero stride with caller memory
fails throughout; with allocated memory it succeeds with stride 96 for RGB,
64 for 16-bit gray and 32 for 8-bit gray.

These observations support the existing creation rule: a nonzero stride
must be at least the width times the pixel size and divisible by the pixel
size in bytes; automatic allocation rounds that minimum up to a multiple
of 32.

### Drawing over initialized storage across layouts

`layout_normal_fill`, `layout_copy_fill` and `layout_clear_rect` each
record the exact integer bytes of an interior pixel in an 8-by-8 caller
bitmap after one operation. Each probe uses a fresh context and restores
all its caller bytes to the initial pixel before each operation.

- DeviceRGB: alpha raw values 1, 2, 5 and 6, each at orders 0, 8192 and
  16384. The two initial pixels have component bytes (24, 60, 105, 153)
  and (75, 139, 201, 255), arranged by the storage order established by
  `create_rgb_order_formats`. The last component is alpha or the skipped
  byte, so its nonzero initial values distinguish preserving it, writing
  source alpha, compositing it, and clearing it.
- DeviceGray: alpha 0 starts with gray bytes 73 and 171 in separate
  contexts; alpha 7 starts with alpha bytes 153 and 255. Alpha 1 and 5
  each start with gray-plus-alpha bytes (73, 153) and (171, 255).
  All four layouts use order 0.

The normal and copy probes fill with RGB (0.8, 0.3, 0.1) and color
alpha 0.4. The clear probe clears the same full-bitmap rectangle using
the default graphics state. The two independent initial pixels distinguish
source replacement from destination-dependent blending, and the exact
bytes expose whether the layouts with skipped or absent alpha change
their storage or compositing behavior. Creation succeeds in every case.

The three oracle goldens record the same RGB results for alpha and skipped
byte layouts, in their corresponding byte orders. In RGBA order the normal
fill produces [96, 67, 73, 194] and [127, 114, 131, 255]; copy produces
[82, 31, 10, 102] for either initial pixel. Clear writes zero to every byte.
For 16-bit gray, both alpha layouts produce [91, 193] and [150, 255] under
normal fill, [48, 102] under copy, and [0, 0] under clear. The corresponding
single-channel gray and alpha layouts record the respective component alone.
The gray normal samples are consistent with rounding the premultiplied source
to bytes and truncating the destination contribution, while the RGB samples
match the rounding rule of `normal_blend_quantization`. The gray samples
in these three layout probes alone do not distinguish other possible
fixed-point quantization rules; the matrix below resolves that question.

### Wide, shallow bitmap and packed-gray quantization

- `wide_shallow_bitmap` requests a 40,000-by-1 DeviceRGB premultiplied-last
  bitmap with automatic stride, and records creation and stride. It samples
  columns 100, 32740, 32760, 32767, 32768, 32775, 32800 and 39990 before
  drawing, after an opaque RGB (0.8, 0.3, 0.1) fill from column 1000
  through 38999, and after clearing columns 32750 through 32789. Both
  integral rectangles span the only row. The samples distinguish whether
  the fill or clear stops, wraps or changes behavior near the signed
  16-bit coordinate boundary, while the outer samples check that drawing
  remains confined to the requested rectangles.
- `packed_gray_quantization` exercises DeviceGray alpha raw values 1 and 5
  with order 0. Each uses an 88-by-720 caller bitmap, with every row
  initialized to the same eleven destination gray/alpha pairs
  (0, 0), (1, 1), (1, 2), (2, 3), (63, 127), (127, 128), (73, 153),
  (128, 254), (253, 254), (17, 255), (255, 255), repeated in both halves.
  Each gray level 0, 0.47 or 1 is crossed with color alphas 0, 0.5/255,
  1/255, 2/255, 0.17, 0.4, 0.5, 0.73, 254/255 and 1, and global alphas
  0, 1/255, 0.17, 0.5, 0.91 and 1. Each combination fills its own
  four-row band in normal mode on the left and copy mode on the right.
  An interior pixel of each destination tile is recorded in the order
  listed above, as exact gray and alpha bytes. The keys identify the
  layout and zero-based gray, color-alpha and global-alpha indices.
  Copy results expose source quantization at each input, and the normal
  results expose the destination contribution for low, intermediate and
  maximum destination bytes. These inputs distinguish rounding versus
  truncation, division by 255 versus fixed-point shifts by eight bits,
  and the handling of zero and near-zero effective alpha.

The `wide_shallow_bitmap` golden records successful creation with stride
160000 and zero at all eight initial samples. The six interior fill samples,
including those on either side of column 32768, are [204, 77, 26, 255]; the
two outer samples remain zero. Clear zeroes the four samples inside its
rectangle and preserves the two painted samples outside it.

In `packed_gray_quantization` both layouts succeed. All 360 copy records
(3960 pixels) match rounding `gray * (colorAlpha * globalAlpha) * 255` and
`colorAlpha * globalAlpha * 255` to the nearest integer, with half values
rounded up. All 360 normal records (3960 pixels) match the corresponding
copy source byte plus `floor(destinationByte * (255 - sourceAlphaByte) / 255)`
for each channel, clamped to 255. This includes the zero-source-alpha cases,
which preserve the destination. Rounding the destination contribution or
using a denominator of 256 fails some recorded values. This confirms the
packed-gray rule used by the current rectangle implementation.

### sRGB pixel format domain

`create_srgb_order_formats` repeats the DeviceRGB order-format matrix
with an sRGB destination. It requests each of the eight alpha raw values
observed in U6 crossed with orders 0, 4096, 8192, 12288 and 16384.
Each request uses 8 bits per component, width 16, height 8, nil data and
automatic stride. On success it records bits per pixel, stride, alpha
information and bitmap information, and exact integer bytes at interior
pixels of opaque and translucent RGB (0.2, 0.6, 0.9) fills with alpha
1 and 0.4 respectively. The matched inputs distinguish a shared
DeviceRGB/sRGB format table and byte layout from destination-specific
acceptance or storage.

The `create_srgb_order_formats` golden records the same acceptance and byte
layout as `create_rgb_order_formats` across all 40 pairs. Twelve succeed:
alpha raw values 1, 2, 5 and 6 at orders 0, 8192 and 16384. Every successful
request returns 32 bits per pixel, stride 64, and the requested alpha and
bitmap information. In RGBA order the opaque and translucent samples are
[51, 153, 230, 255] and [20, 61, 92, 102]. Alpha 2 and 6 store the alpha
first at orders 0 and 16384; order 8192 reverses each corresponding
default-order byte layout. All other tested pairs return nil.

The recorded bitmap spaces are DeviceRGB, sRGB and DeviceGray. All three
8-bit alpha/order domains tested above have oracle answers.
Other component widths and raw order/alpha inputs beyond those domains
remain unspecified except for the five-bit DeviceRGB, premultipliedLast,
default-order rejection recorded by `create_five_bits`. Other five-bit
formats, including the RGB noneSkipFirst layout documented in [Qctx],
await observations and implementation. Blend modes other than normal
and copy are outside the implemented scope.
