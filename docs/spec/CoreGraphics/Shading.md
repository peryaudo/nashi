<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Shading

Spec memo for `CGShading`, `CGFunction` with its callback table, and `CGContext.drawShading(_:)`
(PROMPT.md §7.6 step 2, a baseline area: nothing under `Sources/`). Documentation statements are
own-words summaries of the cited pages. The initial oracle run has recorded public observations. The numbered questions below describe the
coverage, with the callback reevaluation question still open as noted under U20 and U22.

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
function, and hands over its state through `info`. Whether the alias is accepted where a
`@convention(c)` type is written out is for the compile probes to say.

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
  parameter, and points outside on both sides.
- The plain function is linear between (0.15, 0.35, 0.8, 1) and (0.85, 0.65, 0.2, 1) with domain
  [0, 1] and range [0, 1] four times: the colors of the gradient probes, so that the goldens
  of the two areas can be compared. Axis (16, 32) to (48, 32); concentric radii 8 and 24 about
  (32, 32); the points of the matching gradient probe.
- The callback writes every output on every call. It must be able to run on any thread and any
  number of times: an observation made inside it (U17–U20) goes into storage allocated for the
  probe, behind `info`, guarded by a lock. It records the fact asked for, never a list of calls.
- Keep the storage behind `info` alive to the end of the probe, also past the release of the function.

## Unspecified: confirm with a probe

Where a question says "as the gradient", the answer sought is whether the samples equal those that
the cited gradient item gives for the same colors and geometry.

### `CGFunctionCallbacks`

- U1. `init()`: the version, and whether each callback is `nil`.
- U2. The member values after the memberwise initializer and after assignment: version 7 is kept,
  a `nil` callback stays `nil`, and a callback read back still computes the same outputs when called.

### Creating a function

- U3. `init` with a `nil` evaluate callback: `nil` or an object. Creation only; nothing is drawn.
- U4. Versions 1 and `UInt32.max` in the table: `nil` or an object, and if an object, whether the
  plain ramp is drawn with it.
- U5. `domainDimension` 0 and -1, and `rangeDimension` 0 and -1, each with the other argument valid and
  both arrays `nil`: `nil` or an object.
- U6. A domain of [1, 0], and a range of [1, 0] for the first output: `nil` or an object.
  D2 rules both out without naming the consequence.
- U7. Dimensions 2 and 3 (no shading): an object is made.
- U8. Equality and hash: the object with itself, and two objects made from the same arguments. The
  same for two shadings.
- U9. `typeID` of each class equals `CFGetTypeID` of an instance, and the two differ from one another.
- U10. The table is copied (D4): replace the evaluate member of the caller's variable after creation, then
  draw; the colors of the first callback or of the second.

### Release of `info`

- U11. `releaseInfo` runs exactly once after the last reference to the function is gone, and gets the
  pointer given as `info`. Count after the release of the only reference, with no shading.
- U12. With a shading alive that uses the function: the count after the function reference is dropped,
  and after the shading is dropped too (D10). Once more with the shading drawn before it is dropped: whether the
  context keeps the function beyond the drawing.
- U13. A creation refused by U5 or U6: whether `releaseInfo` runs.

### Creating a shading

- U14. A function whose outputs do not match the space: 3 outputs in device RGB (no alpha), 5 outputs, and
  4 outputs in device gray: `nil` or an object. Creation only, because drawing might read
  outputs nobody wrote.
- U15. A function of 2 inputs: `nil` or an object. Creation only.
- U16. Negative radii, equal points and identical circles: `nil` or an object.

### What the callback receives

- U17. The smallest and the largest input seen in one drawing of the axial ramp, with neither flag and with
  both: inside [0, 1], and whether exactly 0 and exactly 1 are among them.
- U18. Domain [0.25, 0.75]: whether the ramp runs over the domain (start is 0.25, end is 0.75) or over
  0...1 with inputs clipped, so that the first and the last quarter are flat. Sample the
  axis at pixels 19, 27 and 39 and the extended ends; a function linear in its input tells the two apart.
- U19. Domain [-1, 2] and domain [2, 5] with a function linear over that domain, and a `nil` domain with
  the plain function: which inputs the two ends get, from the samples as in U18.
- U20. Whether the callback runs at creation, at drawing, or both, and whether a second drawing
  of the same shading calls it again: record the count as zero, or above zero, at each
  stage. The number itself is not recorded: nothing documents it.
- U21. Whether the callback runs on the thread that calls `drawShading`. Record it only if it is stable
  over the oracle's repeated runs.
- U22. A callback that changes its colors between two drawings through `info`: whether the second drawing
  shows the old or the new ones.

  Oracle observations in the public goldens for `callback_stages` and `changed_callback_state`:
  the former records no calls at function or shading creation, a call during the first draw and
  no call during the second draw. Its contexts allocate their own data and no pixels are read.
  The latter records red changing from 51/255 to 204/255 across two draws, using caller-owned
  bitmap storage that is read and a changed color in the callback state. The general reevaluation
  rule remains open.

  The public `callback_owned_*` and `callback_supplied_*` probes compare the same shading and
  geometry with context-owned and caller-owned bitmap storage, with and without pixel reads,
  and with the color unchanged or changed between draws. They reset the call flag after each
  draw and after each read to distinguish evaluation at those stages. The accessor variants
  use `context.data` with caller-owned storage, and the read variants use the supplied buffer
  directly. The reused variants draw twice into one context. The sequential variants release
  each context before creating the next, while the other two-context variants keep both alive.
  These observations are awaiting an oracle run.

### Colors along the shading

- U23. The plain ramp, axial and concentric radial: as the gradient of Gradients.md U16 and U21. Once in
  device RGB and once in sRGB. The gradient quantizes its parameter (Gradients.md U15); if the
  samples here differ from the gradient's by more than the tolerance, the strip probes of that item are owed
  here too: black to white at lengths 16, 32 and 64, all interior pixels.
- U24. A step function (first color below 0.5, second from 0.5 on), sampled at least 1.5 pixels from the
  jump on both sides: flat on both sides. Then a narrow band, the second color only for inputs from 0.48
  to 0.52 on an axis 48 pixels long: whether the pixel in the middle shows the band, which tells
  a sampled table coarser than the pixels from an evaluation at every pixel (D16).
- U25. A quadratic function and one period of a sine, sampled at three interior points: the function's own
  values, or chords between a few samples.
- U26. Outputs outside 0...1 (-0.5 and 1.5 at the ends) with the range [0, 1], and with a `nil` range, in device
  RGB, sRGB and extended sRGB. With the range the ramp is flat where it is clipped. Without it the
  samples tell whether outputs reach the space unclipped or are clipped for each point.
- U27. A range of [0.25, 0.75] per color output: the samples are limited to it, and whether the alpha
  interval is honored as well ([0, 0.5] for alpha over a function that gives 1).
- U28. Alpha from 1 to 0 with the color going from red to blue: outputs are taken as unpremultiplied and
  then premultiplied, or as premultiplied already. Gradients.md U17 has the gradient's samples.
- U29. Device gray as the space, 2 outputs, from 0.2 to 0.8: samples equal to the gradient's of
  Gradients.md U9 or not.

### Geometry and the flags

- U30. Axial with the four combinations of flags, horizontal, vertical and diagonal: each flag paints only
  its own side, in the color of that end (D13), with the same points as Gradients.md U19.
- U31. Axial with equal points (16, 32), four combinations: what is painted on each side. The gradient's
  answer is Gradients.md U20.
- U32. Radial with four combinations each: concentric 8 to 24 and 24 to 8, a point inside a circle,
  a cylinder and a cone, with the geometry and points of Gradients.md U21–U25. Where two circles cover
  a point, whether the larger allowed parameter wins as there.
- U33. Radial degenerate cases, if U16 makes an object: identical circles, identical points, distinct points
  with radius 0, and negative radii, as Gradients.md U26 and U27.

### Context state

- U34. CTM with scale (2, 1), rotation, mirroring and shear, for both kinds; and that the CTM at the
  drawing counts, not the one at creation: one shading drawn in two contexts with different CTMs.
- U35. Clips: a rectangle, an ellipse, two disjoint rectangles and an empty clip, for both kinds. Colors inside are
  those of the unclipped shading.
- U36. Global alpha 0.5 over an opaque and over a varying-alpha shading.
- U37. Blend modes normal and copy over opaque, translucent and clear backgrounds, with and without flags:
  the background beyond an end that does not extend stays.
- U38. The current path neither limits the shading nor is consumed by it, and the fill color neither affects it
  nor changes: `isPathEmpty` after the drawing, then a fill of that path.

### Headroom

- U39. `contentHeadroom` after the two older initializers in device RGB, sRGB and extended sRGB.
- U40. The headroom initializers with -1, 0, 0.5, 1 and 2 in sRGB and extended sRGB: `nil` or the
  `contentHeadroom` of the object, for axial and radial.
- U41. The plain ramp in extended sRGB with headroom 1 and 2, axial and radial, beside the older initializer:
  as Gradients.md U14.

## Not probed

- Drawing with a `nil` evaluate callback, if U3 makes an object; drawing a shading whose function has too few
  outputs or another number of inputs, if U14 or U15 makes one: each may read memory nobody wrote or end the
  process. One drawing per case would settle it.
- Arrays shorter than the dimension asks for: they read memory the caller does not own.
- NaN and infinite points, radii, bounds, headroom and outputs: one probe per argument.
- The exact inputs the callback gets and how many there are: a sorted list of distinct inputs for axes of 16, 32 and 64 pixels
  would show a sampling grid, if U23–U25 point to one.
- Pixels on the edge of an end that does not extend, on the rim of a circle and at the point of a cone, as
  in Gradients.md: whole bitmaps would settle it.
- Pattern, indexed, wide-gamut, CMYK and Lab spaces, and contexts other than 8-bit device RGB: the plain axial
  ramp in each, after `CoreGraphics/ColorSpaces`.
