<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BitmapContext

Spec memo for drawing solid shapes into a bitmap `CGContext` (PROMPT.md §7.6 step 2, a baseline
area: nothing under `Sources/`). Every statement is an own-words summary of the cited page. No
oracle run has answered anything here yet; the open points are listed as "Unspecified: confirm with
a probe". Public probes live under `conformance/probes/CoreGraphics/BitmapContext/`.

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

The entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/BitmapContext"`: the types
`CGContext`, `CGPath`, `CGMutablePath`, `CGPathFillRule`, `CGBlendMode`, `CGImageAlphaInfo` and
`CGBitmapInfo`, and the members the tags above name.

- Every type but `CGPathFillRule` is transcribed only as far as this area needs it, so its entry
  carries `"membersTranscribed": false`. Stroking, curves and arcs, gradients, shadows, images,
  text, PDF, transparency layers, masks, the other blend modes and the path queries belong to
  later areas.
- `CGColor`, `CGColorSpace` and `CGColorSpaceCreateDeviceRGB()` belong to `CoreGraphics/CGColor`;
  `CGAffineTransform` to `CoreGraphics/CGAffineTransform`; `CGRect` and `CGPoint` to
  `CoreGraphics/Geometry`. The probes use them without this area listing them.
- Pixels on the antialiased edge of a shape belong to `CoreGraphics/EdgeCoverage`.
- `Copyable`, `Escapable` and `SendableMetatype`, which some pages list, have no entries.

**The initializer to call.** The documentation shows two. [old] takes the bitmap information as a
`UInt32` and a non-optional color space, and is deprecated from iOS 27.3. [new] takes a
`CGBitmapInfo` and an optional color space; it states iOS 2.0, but it is the replacement that came
with that deprecation, so the pinned Xcode 26.3 (`oracle/ORACLE_ENV.json`) is not expected to
declare it. Only [old] has an entry, and every probe calls it, passing
`CGImageAlphaInfo.premultipliedLast.rawValue`. [new] is recorded in `docs/known-gaps.md`.

**Compile probes.** Each entry names its probe in `compileProbe`. The conformances to
`CaseIterable`, `CustomDebugStringConvertible` and `CustomReflectable` have a probe each, apart from
the grouped `compile_conformances_<Type>`, because the pages do not say since when they hold and the
pinned SDK may lack them. If one does not build on the oracle, the compiler's diagnostic decides:
its entry goes and `docs/known-gaps.md` says so.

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
  three then empty the current path. There is no documented way to enlarge the clip but restoring
  a saved state; [reset] carries a declaration and no text.
- `boundingBoxOfClipPath` is the smallest rectangle that holds the clip path, control points
  included.

Paths [path] [P] [M] [rule]
- A context has one current path. `beginPath()` discards it. Points pass through the CTM when they
  are added, `addPath(_:)` included, so a later change of the CTM does not move them.
- `closePath()` adds a line to the start of the subpath, and does nothing on an empty path or a
  closed subpath. A segment added after it starts a new subpath at that same point.
- `addRect` runs counterclockwise from the bottom-left corner. Ellipses (Bézier approximations
  inscribed in their rectangle) and rounded rectangles run clockwise.
- A rounded rectangle's corners are quarters of an ellipse with axes `cornerWidth` and
  `cornerHeight` [P] [M]. The word leaves open whether those are the radii or the diameters (U23).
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
  on a side (128 for the unequal-corner probe, to separate the curves by enough pixels),
  and is kept alive while `data` is read.
- Sample points keep at least 2 pixels from every edge, and each probe takes some inside and some
  outside. Corner points of rounded shapes need the same distance from the curve.
- Counts, booleans, `ctm` and `boundingBoxOfClipPath` are recorded as values.
- Inputs are chosen so that the candidate answers differ by more than the tolerance: unequal red,
  green and blue, and shapes that are not symmetric about the middle of the bitmap.

## Unspecified: confirm with a probe

Creation and memory
- U1. Row order: whether the first row in memory is the top of the picture (the highest y) or the
  bottom. Fill a rectangle near y = 0 only and sample the first and the last rows.
- U2. The initial content of memory the context allocates: all zero bytes or not.
- U3. Memory passed by the caller: whether its content survives creation, and is blended over.
- U4. `bytesPerRow` when 0 was passed, at widths 1, 10, 16, 17 and 100: `width * 4`, or rounded up, and to
  which multiple. `bitsPerPixel`, `bitsPerComponent`, `alphaInfo` and `bitmapInfo.rawValue` of the
  same context.
- U5. Which requests give `nil`: width 0, height 0, a negative width, a `bytesPerRow` below
  `width * 4`, one that is above it but no multiple of 4, `last` in place of `premultipliedLast`,
  5 bits per component with a 32-bit layout, and a gray color space with `premultipliedLast`.
- U6. Raw values of the four listed `CGImageAlphaInfo` cases, of `byteOrder32Big`, of `normal` and
  `copy`, and of the two fill rules; `CGImageAlphaInfo(rawValue:)` with a number no case has.
- U7. With `noneSkipLast`, the fourth byte after an opaque and after a translucent fill, and where
  nothing was drawn. With `premultipliedFirst`, and with `byteOrder32Big` added to
  `premultipliedLast`, the byte order in memory.

Color and alpha
- U8. The fill color of a new context before any setter: opaque black, or transparent.
- U9. Red, green or blue outside 0...1 in the RGB setter: clamped or not (-0.5 and 1.5, each with
  alpha 1, and 1.5 with alpha 0.5, where an unclamped value would show).
- U10. `setFillColor(gray:alpha:)` in an RGB bitmap: whether 0.25, 0.5 and 0.75 arrive as equal
  components of the same value or are changed by color matching.
- U11. A `CGColor` in sRGB, and one in generic gray, in a device RGB bitmap; a device RGB color in an
  sRGB bitmap: unchanged, or color matched.
- U12. Whether a second `setAlpha(_:)` replaces the first or multiplies it (0.5 twice: alpha 0.5 or
  0.25).

Filling, clearing, blending
- U13. Rectangles with a negative width or height: taken as the standardized rectangle, or painting
  nothing; also for `clear(_:)`, `clip(to:)` and the ellipse.
- U14. An empty rectangle, `.null` and `.infinite` in `fill(_:)`: what is painted. Likewise an empty
  array of rectangles.
- U15. `fill(_:)` with two overlapping rectangles and a translucent color: whether the overlap is
  painted once (one shape) or twice.
- U16. Whether `clear(_:)` obeys the clip, the CTM, the global alpha and the blend mode, and whether
  it discards the current path (its page is silent; that of `fill(_:)` is not).
- U17. Translucent over opaque, over translucent and over transparent: whether the stored result
  agrees with the documented formula within the tolerance, the alpha channel included. `copy` with a
  translucent color over an opaque one.
- U18. Whether `fillPath` on an empty path paints nothing and returns.

State, transformation, clip
- U19. `restoreGState()` without a matching save: whether the process goes on, and if so whether the
  CTM, fill color and clip stay or return to their initial values. One call per probe.
- U20. Whether the global alpha set inside a saved state is undone by the restore together with fill
  color, CTM, clip and blend mode, at two and more levels of nesting.
- U21. A scale of 0 on one axis: whether a following fill paints nothing, and whether a later
  restore recovers.
- U22. `clip(to:)` with disjoint rectangles, with an empty array, and `clip(using:)` with an empty
  path: whether everything or nothing can be painted afterwards; `boundingBoxOfClipPath` in each
  case, in a new context, and after a scale and a rotation (it is expected in user space, which
  its page does not say). `resetClip()`: whether it returns to the whole bitmap, also past the clip of
  a saved state, and whether the next restore brings that clip back.

Paths
- U23. `cornerWidth` and `cornerHeight`: radii or diameters. In a square of side 60 with corner 24,
  the point 5 in from both sides of a corner is outside the shape for radii (26.9 from the center
  of the corner's arc, of radius 24) and inside for diameters (9.9 from the center, of radius 12).
- U24. Corners of exactly half the side, of 0, and of unequal width and height. Corners above half
  the side, and negative ones, may end the process: one probe for each input, run alone.
- U25. A rectangle with an ellipse inside it, both added to one path, under each rule: the documented
  opposite directions leave a hole under both rules; two nested `addRect` leave one only under
  even-odd.
- U26. Order of a `transform` argument and the CTM: a translated path in a scaled context (the
  documented order scales the translation too).
- U27. `addLine(to:)` without a current point: whether the process goes on, and whether a following
  triangle is painted.

## Not probed

- The rounding of a component to a byte (0.5 as 127 or 128, and the same for a blended value): the
  tolerance of 2/255 hides it. Exact bytes over a range of alphas would settle it.
- `NaN` and infinite coordinates, sizes or angles.
- A bitmap too large to allocate.
- Drawing from more than one thread.

## Probe coverage

The compile probes cover the declarations listed by the memo. The public observations below
address the open items (names relative to the public area):

- U1–U4: `row_order`, `initial_memory`, `caller_memory`, `automatic_stride`.
  The row samples are near the first and last rows, at interior positions.
- U5: the eight `create_*` probes isolate the parameter combinations.
- U6–U7: `enum_values` and the three `format_*` probes.
- U8–U12: `default_fill`, `rgb_clamp`, `gray_fill`, `color_spaces`,
  `color_device_to_srgb`, `alpha_replacement`, and `alpha_product`.
- U13–U15: `negative_rect`, `clear_negative_rect`, `clip_negative_rect`,
  `ellipse_negative`, `empty_rect`, `null_rect`, `infinite_rect`,
  `empty_rect_array`, and `overlapping_rects`.
- U16–U18: `clear_state`, `normal_blend`, `copy_blend`, and `empty_fill_path`.
- U19–U21: `unmatched_restore`, `nested_state`, and `singular_scale`.
- U22: `clip_rect_union`, `clip_empty_array`, `clip_empty_path`,
  `clip_bounds_transformed`, and `reset_clip`.
- U23–U24: `rounded_radii`, `rounded_half`, `rounded_zero`, `rounded_unequal`,
  `rounded_above_half`, and `rounded_negative`. The unequal-corner probe uses a 120-point
  square with corners 60 by 24 and transposed off-diagonal samples to distinguish the axes.
  The negative case uses -24 to distinguish square corners from the absolute radius.
  The above-half case uses 48 with an intermediate corner sample to distinguish a clamp
  at 30 from the requested radius.
- U25–U27: the four nested rectangle/ellipse winding and even-odd probes,
  `path_transform_order`, and `line_without_point`.

The holdout covers RGB filling, combined alpha, normal and copy blend modes, rectangle clearing,
translation, scaling, mirroring, rotation, concatenation, rectangle and ellipse-path clipping,
rounded rectangle and ellipse paths, even-odd nested rectangles, the CTM at path addition,
open triangular paths, and nested graphics state. It uses different component values or sample
positions from the corresponding public observations.
