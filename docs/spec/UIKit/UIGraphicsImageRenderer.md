<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIGraphicsImageRenderer

Spec memo for drawing into an image: the image renderer with its format and context, their base
classes, and the older functions around the current graphics context (PROMPT.md §7.6 step 2, a
baseline area: nothing under `Sources/`).

State of this memo (2026-12-18): written from the documentation alone. No probe of the area has run
on the oracle, so nothing below is an oracle answer unless it cites a golden of another area.

## Sources

Read 2026-12-18 from developer.apple.com, at most one page per second, reference pages in their JSON
form under `https://developer.apple.com/tutorials/data/documentation/uikit/...`. `U` stands for
`https://developer.apple.com/documentation/uikit`, `D` for
`https://developer.apple.com/library/archive/documentation/2DDrawing/Conceptual/DrawingPrintingiOS`.

| Tag | Page |
|---|---|
| [R] | U/uigraphicsrenderer |
| [Rinit] | U/uigraphicsrenderer/init(bounds:), U/uigraphicsrenderer/init(bounds:format:) |
| [Rget] | U/uigraphicsrenderer/format, U/uigraphicsrenderer/allowsimageoutput |
| [Rrun] | U/uigraphicsrenderer/rundrawingactions(_:completionactions:) |
| [Rsub] | U/uigraphicsrenderer/context(with:), U/uigraphicsrenderer/prepare(_:with:), U/uigraphicsrenderer/renderercontextclass() |
| [F] | U/uigraphicsrendererformat |
| [Fdef] [Fpref] [Fb] | U/uigraphicsrendererformat/default(), U/uigraphicsrendererformat/preferred(), U/uigraphicsrendererformat/bounds |
| [C] | U/uigraphicsrenderercontext |
| [Ccg] [Cfmt] | U/uigraphicsrenderercontext/cgcontext, U/uigraphicsrenderercontext/format |
| [Cfill] | U/uigraphicsrenderercontext/fill(_:), U/uigraphicsrenderercontext/fill(_:blendmode:) |
| [Cstroke] | U/uigraphicsrenderercontext/stroke(_:), U/uigraphicsrenderercontext/stroke(_:blendmode:) |
| [Cclip] | U/uigraphicsrenderercontext/clip(to:) |
| [I] | U/uigraphicsimagerenderer |
| [Iinit] | U/uigraphicsimagerenderer/init(size:), U/uigraphicsimagerenderer/init(size:format:), U/uigraphicsimagerenderer/init(bounds:format:) |
| [Iimg] [Ipng] [Ijpg] | U/uigraphicsimagerenderer/image(actions:), U/uigraphicsimagerenderer/pngdata(actions:), U/uigraphicsimagerenderer/jpegdata(withcompressionquality:actions:) |
| [act] | U/uigraphicsimagerenderer/drawingactions, U/uigraphicsdrawingactions |
| [IF] | U/uigraphicsimagerendererformat |
| [IFtc] | U/uigraphicsimagerendererformat/init(for:) |
| [scale] [opaque] | U/uigraphicsimagerendererformat/scale, U/uigraphicsimagerendererformat/opaque |
| [range] | U/uigraphicsimagerendererformat/preferredrange |
| [ext] | U/uigraphicsimagerendererformat/prefersextendedrange |
| [hdr] | U/uigraphicsimagerendererformat/supportshighdynamicrange (a declaration, no text) |
| [Rg] | U/uigraphicsimagerendererformat/range, with the pages of its four cases and of `init(rawValue:)` |
| [IC] [cur] | U/uigraphicsimagerenderercontext, U/uigraphicsimagerenderercontext/currentimage |
| [beg] | U/uigraphicsbeginimagecontext(_:) |
| [begO] | U/uigraphicsbeginimagecontextwithoptions(_:_:_:) |
| [get] | U/uigraphicsgetimagefromcurrentimagecontext() |
| [end] | U/uigraphicsendimagecontext() |
| [now] | U/uigraphicsgetcurrentcontext() |
| [push] [pop] | U/uigraphicspushcontext(_:), U/uigraphicspopcontext() |
| [col] | U/uicolor/set(), U/uicolor/setfill(), U/uicolor/setstroke() |
| [Dco] | D/GraphicsDrawingOverview/GraphicsDrawingOverview.html |
| [Dim] | D/HandlingImages/Images.html (its address; the body covers making images with a bitmap context) |
| [Qctx] | https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_context/dq_context.html |

## Scope

The entries of `api-docs/UIKit.json` with `"area": "UIKit/UIGraphicsImageRenderer"`: the six classes
[R] [F] [C] [I] [IF] [IC], the enumeration `UIGraphicsImageRendererFormat.Range`, the two closure
types and the seven functions `UIGraphics...`, each with every documented member and conformance.

- Inheritance: `UIGraphicsImageRenderer`, `UIGraphicsImageRendererFormat` and
  `UIGraphicsImageRendererContext` derive from `UIGraphicsRenderer`, `UIGraphicsRendererFormat` and
  `UIGraphicsRendererContext`, and those from `NSObject`. Both format classes conform to `NSCopying`.
- `init(forTraitCollection:)` has no entry: `docs/known-gaps/UIKit/UIGraphicsImageRenderer.md`.
- The PDF classes and the `UIGraphics...PDF...` functions belong to no area yet.
- `UIImage`, its `imageRendererFormat` included, belongs to `UIKit/UIImage`, `UIColor` to
  `UIKit/UIColor`, `CGContext` and `CGBlendMode` to `CoreGraphics/BitmapContext`, `CGImage` to
  `CoreGraphics/CGImage`. Probes use them without this area listing them.
- What each blend mode computes is `CoreGraphics/BlendModes`. Here `normal`, `copy` and `multiply`
  serve only to show which mode a method uses. Pixels on an edge are `CoreGraphics/EdgeCoverage`.
- `SendableMetatype`, which some pages list, has no entry.
- A platform for which a page states no version is left out of the entry; the pages of [now], [push]
  and [pop] state only watchOS 2.0.

**Deprecation.** The four functions of [beg], [begO], [get] and [end] are deprecated from iOS 27.0,
after the pinned iOS 26.2; `prefersExtendedRange` since iOS 12.0. All have entries with
`deprecated: true`, and all are probed because the goal of the area names them or the replacement's
behavior shows through them. `default()` is deprecated on tvOS alone.

**Compile probes.** Each entry names its probe in `compileProbe`. Conformances are grouped per type in
`compile_conformances_<Type>`. The three image classes are documented as Sendable, but the
2026-12-18 oracle compiler rejected each conformance because its base class has an unavailable
Sendable conformance on iOS. The affected compile probes now check inheritance, and the API entries
for those three conformances have been removed. The overridable class methods of [Rsub] are
referenced as methods.

## Documented behavior

Renderer
- D1. A renderer makes Core Graphics contexts of one size and format, and can be used repeatedly;
  each result has the same dimensions and format. It keeps contexts and reuses them. [I] [Iimg] [R]
- D2. `init(size:)` takes points and uses the `default()` format, as `init(bounds:)` of the base
  class does. (The page of `init(size:)` names the method on the context class; the method is the
  format's.) [Iinit] [Rinit]
- D3. The bounds are in points and are the bounds of every context the renderer makes. [Iinit] [Fb]
- D4. The format given is copied at initialization, so the caller may go on changing its own;
  `format` gives back a copy. [Rinit] [Rget]
- D5. `allowsImageOutput` says whether the renderer can produce `CGImage`s. [Rget]
- D6. `image`, `pngData` and `jpegData` run the closure and return a `UIImage`, PNG data or JPEG data
  of what it drew. [Iimg] [Ipng] [Ijpg]
- D7. The JPEG quality runs from 0 (most compression) to 1 (documented as lossless). JPEG stores no
  transparency; the page recommends it for opaque images only. [Ijpg]
- D8. During the closure the renderer's context is the current context. [I]
- D9. `runDrawingActions` calls the first closure and then, if given, the completion closure, with a
  context made by `context(with:)`, wrapped in the class `rendererContextClass()` names, and set up by
  `prepare(_:with:)`, which is called on every run. It is not meant to be overridden. [Rrun] [Rsub] [R]

Format
- D10. `default()` gives the highest fidelity the device can do, whatever it is using now;
  `preferred()` suits the main screen's present configuration. [Fdef] [Fpref]
- D11. `init(for:)` gives the most suitable format for a trait collection. [IFtc]
- D12. `scale` is pixels per point; its default is the main screen's scale. [scale]
- D13. `opaque` true means a context without an alpha channel. The default is false. [opaque]
- D14. `preferredRange` influences the pixel format; the system makes the final choice. [range]
  `automatic` chooses by the color range of the content, `extended` supports wide color,
  `standard` does not and brings colors into the standard range of their color space, `unspecified`
  states nothing and is not meant to be set by apps. [Rg]
- D15. `prefersExtendedRange` is the older switch, true by default on a device with a wide-color
  display. [ext]
- D16. `bounds` of a format a renderer made itself are the renderer's bounds. [Fb]

Context
- D17. `cgContext` is the underlying context; `format` is the format given to the renderer, or the
  default one made for it. [Ccg] [Cfmt]
- D18. `fill(_:)` paints a rectangle with the current fill color, `stroke(_:)` paints a rectangular
  path with the current stroke color; the second form of each takes a blend mode. Colors are chosen with
  `setFill()`, `setStroke()` or `set()` of `UIColor`, which change the current context. [Cfill]
  [Cstroke] [col]
- D19. `clip(to:)` limits later drawing to a rectangle. [Cclip]
- D20. `currentImage` is the state of the drawing so far as a `UIImage`. [cur]

Current context and image contexts
- D21. UIKit's contexts have their origin at the top left with y downward, unlike a bitmap context
  made by Core Graphics. [begO] [Dco] [Qctx]
- D22. `UIGraphicsGetCurrentContext()` is nil until something pushes a context. [now]
- D23. `UIGraphicsPushContext` makes a context current and `UIGraphicsPopContext` goes back to the
  previous one; calls must balance. [push] [pop]
- D24. `UIGraphicsBeginImageContextWithOptions(size, opaque, scale)` makes a bitmap of size times
  scale pixels and pushes it. Scale 0 stands for the main screen's scale. The scale also applies to the
  coordinate system and to the images. [begO]
- D25. Its pixels are 32-bit ARGB in host byte order: `premultipliedFirst`, or `noneSkipFirst` when
  opaque. [begO]
- D26. `UIGraphicsBeginImageContext(size)` is the same with opaque false and scale 1. [beg] [Dim]
- D27. `UIGraphicsGetImageFromCurrentImageContext()` returns the contents as an image, or nil when
  there is no current context or it is not an image context. [get]
- D28. `UIGraphicsEndImageContext()` removes the image context from the stack, and does nothing when
  the current context is not one. `UIGraphicsPopContext()` is not to be used for that. [end] [begO]
- D29. All seven functions may be called from any thread. [beg] [begO] [get] [end] [now] [push] [pop]

## How the probes should record

- **Two readings of an image.** (a) The format, as values: `cgImage`'s `width`, `height`,
  `bitsPerComponent`, `bitsPerPixel`, `alphaInfo`, `bitmapInfo`, `colorSpace?.name` and model, and
  `size`, `scale` and `imageOrientation` of the `UIImage`. (b) The colors, as samples: draw the
  `cgImage` at its own pixel size, interpolation `.none`, mode `.copy`, into a context the probe makes
  (8 bits, sRGB, `premultipliedLast`) and read that one. The bytes of the renderer's own image depend
  on (a), which is what is being asked, so no probe should assume their layout.
- Row 0 of context (b) is the top row of the image (U1 of
  [BitmapContext](../CoreGraphics/BitmapContext.md), `row_order`), so a sample at point (x, y)
  of the renderer is pixel (scale * x, scale * y) from the top left when the bounds start at 0.
- Set `scale` and `preferredRange = .standard` explicitly except where the default is the question:
  the default belongs to the device. Colors are built from explicit sRGB components.
- Shapes are asymmetric in both axes, so that a flip shows. A sampled pixel's center keeps at least
  1.5 pixels from each edge.
- Inputs marked **alone** may end the process. Each goes in a probe of its own with no other
  question in it, and what is recorded is only whether the process ended.

## Unspecified

Each point is "Unspecified: confirm with a probe". The inputs named tell the open answers apart.

Format
- U1. The values of `default()`, `preferred()` and `UIGraphicsImageRendererFormat()` (the initializer
  inherited from `NSObject`): `scale`, `opaque`, `preferredRange`, `prefersExtendedRange`,
  `supportsHighDynamicRange`, `bounds`, and whether two calls give the same object.
- U2. The raw values of the four cases of `Range`, and whether `Range(rawValue:)` is nil for values
  next to them (-2 to 4) and far from them (100).
- U3. How `preferredRange` and `prefersExtendedRange` move together: after setting each of the four
  cases read the Boolean; after setting the Boolean to each value read the case, starting from both
  `standard` and `extended`.
- U4. `init(for:)`: every property for `displayScale` 1, 2, 3 and unset, for `displayGamut` sRGB, P3 and
  unset. Does it follow the traits or the screen? Does an unset scale give 0, 1 or the screen's?
- U5. `scale` set to 0, -2, 1.5 and 0.5: the value read back, and the pixel size, `size` and `scale` of
  an image from a 20 by 12 renderer. Zero may be kept, or mean the screen's scale or 1. NaN and
  infinity, each **alone**.
- U6. Copies. After the renderer is made, change the original's `scale` and `opaque` and read
  `renderer.format` and an image. Are two reads of `renderer.format` the same object? Does changing the
  object a read returned (cast to the image format) change later images? Is `context.format` the same
  object as `renderer.format`, and equal to it? What are `bounds` of the original, of the
  renderer's format and of the context's, when the caller supplied the format?
- U7. `copy()` of a format keeps which properties; is a copy `==` to its original?

Renderer and geometry
- U8. Bounds with an origin, (10, 20, 40, 30) and (-10, -5, 40, 30), at scale 2: image size, the CTM and
  clip bounds at entry, and where a fill at the origin of the bounds and one at (0, 0) land. Is the
  origin moved to the corner of the image, or drawn relative to zero?
- U9. Sizes that are not whole pixels: 10.5 by 7.25 at scales 1, 2 and 3, and 10.1 by 10.9 at scale 1.
  Pixel counts (up, down or nearest), `size` of the image (requested, or pixels over scale), CTM and
  clip bounds. The translation in the CTM shows whether the flip uses the requested or rounded height.
- U10. Empty sizes: 0 by 0, 0 by 10, 10 by 0, -10 by 10, each **alone**. Is the closure called,
  what is `size`, is `cgImage` nil, how many bytes do `pngData` and `jpegData` return?
- U11. `allowsImageOutput` of an image renderer; the name of `rendererContextClass()`; and for
  `UIGraphicsImageRenderer.context(with:)` with the format of a 20 by 12 renderer, nil or the size,
  pixel format and CTM of what it returns (compare U13: is the flip there already, or does `prepare`
  add it?).
- U12. How often the closure runs per call (a counter, for all three methods, and with `automatic`,
  where a system that inspects the content could run it twice).

State at entry
- U13. For a 40 by 30 renderer at scales 1, 2 and 3: `ctm`, `userSpaceToDeviceSpaceTransform`,
  `boundingBoxOfClipPath`, `isPathEmpty`, `interpolationQuality`, and the context's `width`, `height`,
  `bitsPerComponent`, `bitsPerPixel`, `bytesPerRow`, `alphaInfo`, `bitmapInfo` and color space name. Any
  of the bitmap properties may be zero if the context is not a plain bitmap context.
- U14. The same for `UIGraphicsBeginImageContextWithOptions` at scales 1, 2, 3 and 0, to show whether
  the two kinds of context start alike and whether D25 holds.
- U15. Colors at entry: fill and stroke a shape without choosing a color. [BitmapContext](../CoreGraphics/BitmapContext.md) U8 shows
  opaque black for the fill of a plain context (`default_fill`).
- U16. Untouched pixels with `opaque` true (black, white, or leftover memory) and false, for the
  renderer and for the older function; the alpha that (b) reads for the opaque ones; and what a
  translucent fill and `cgContext.clear(_:)` leave in an opaque context.
- U17. Reuse. In a first image change the CTM, clip, fill color, blend mode and alpha, and paint
  everything; in a second from the same renderer fill a small rectangle without choosing a color. Do
  state or pixels leak? Does the first image stay as it was? Repeat with one `saveGState()` left
  unbalanced, and with one `restoreGState()` too many (**alone**).
- U18. Nesting: an image made inside the closure of the same renderer, and of another one. Are the two
  contexts different, are both images right, and which context is current after the inner call?
- U19. `UIGraphicsGetCurrentContext()` against `cgContext` by identity during the closure; the
  current context after the call, both when none was current and when one had been pushed.
- U20. Unbalanced stack calls in the closure: a push without a pop, and a pop without a push (each
  **alone**). What is current afterwards?

Fill, stroke, clip
- U21. The mode of `fill(_:)`. Set the context's blend mode to `copy`, fill a translucent color over an
  opaque one: is the context's mode, `normal` or `copy` used? The case with the context left at
  `normal` tells `copy` from the rest. Repeat with `setAlpha(0.5)` to see whether the alpha counts.
- U22. After `fill(_:blendMode: .multiply)`, does a following `cgContext.fill` still multiply? Ask the
  same of `stroke(_:blendMode:)` and whether the two change the fill color, clip or alpha.
- U23. The mode of `stroke(_:)`, with the inputs of U21.
- U24. Where `stroke(_:)` paints. At scale 16 with the default line width, a border one point wide is
  16 pixels. For the rectangle (10, 10, 20, 12) sample 0.25 and 0.75 points outside the edge and 0.25,
  0.75 and 1.25 inside: centered on the edge, wholly inside and wholly outside give different sets.
- U25. Does `stroke(_:)` follow `setLineWidth(4)`, `setLineDash` and `setLineJoin(.round)`? Sample at
  widths between the candidates, in a gap, and at an outer corner. With width 4, does any inset
  grow (half the width) or stay (half a point)? Is the context's line width kept for a later
  `cgContext.stroke(_:)`, and what does a rectangle smaller than the line give?
- U26. `fill(_:)` and `stroke(_:)` with a path pending in the context: is the path kept or discarded
  (`isPathEmpty`)? With a negative width, an empty, a null and an infinite rectangle: what is painted?
- U27. `clip(to:)` twice, (5, 5, 20, 20) then (15, 15, 20, 20): intersection, or the second alone? The
  page speaks of setting the clip. Also after `cgContext.clip(to:)`, under a translated and scaled
  CTM, with an empty, a null and a negative rectangle, inside `saveGState()` and `restoreGState()`,
  and whether a pending path survives.

Images
- U28. `currentImage`: before any drawing, its size, scale, orientation, pixel format and colors; after
  later drawing, whether the earlier image is unchanged; whether two reads give one object; whether the
  clip and the CTM at the time affect it; and whether it equals the final image in (a).
- U29. A context object kept after the closure has ended: `currentImage`, and `cgContext` with a fill
  and whether that fill reaches the image already returned (each **alone**).
- U30. The pixel format of the result, reading (a), for **every** combination of `preferredRange`
  (four cases), `opaque` (two) and content (nothing; opaque black; opaque gray; an sRGB color; the same
  translucent; an extended sRGB color with red 1.2; a Display P3 red). No rule is documented for the
  choice, so the table must be recorded whole (R68), for the image and for the context at entry.
- U31. The color each range keeps for Display P3 (1, 0, 0) and for extended sRGB (1.2, -0.2, 0.5), read
  by drawing into an 8-bit Display P3 context instead of sRGB: clamped to sRGB or kept.
- U32. `image` after `cgContext` drew with another mode or layer open: an unclosed
  `beginTransparencyLayer` at the end of the closure (**alone**).
- U33. `pngData`: the header's width, height, bit depth, color type and the list of chunk types (a
  resolution chunk among them?) for each range and for `opaque`; `size` and `scale` of `UIImage(data:)` at
  renderer scale 2; samples of opaque and translucent fills after decoding; whether two calls are
  byte-equal, and equal to `image(actions:).pngData()`. Compressed bytes themselves are not recorded.
- U34. `jpegData`: the frame header's width, height, component count and sampling factors at quality
  0, 0.5 and 1; what a transparent and a half-transparent region become (over black, white, or
  premultiplied values as they are); the same for `opaque` true; a flat mid-range color at quality 1,
  which tests "lossless"; and quality -1 and 2, with NaN **alone**, compared by byte equality to 0 and 1.

Closures
- U35. `runDrawingActions` on an image renderer: the order of calls, whether the completion gets the same
  context object, which context is current in it, whether drawing there is allowed, and whether the
  defaulted completion works. Which inputs make it throw is not documented: record whether a 0 by 0
  renderer does (**alone**).
- U36. A subclass of `UIGraphicsRenderer` that overrides `context(with:)` (an 8-bit bitmap context),
  `prepare` and `rendererContextClass()`: the sequence of calls over two runs, and whether
  the second run reuses the first context.

Older functions and the stack
- U37. `UIGraphicsBeginImageContextWithOptions` with scale 0: the image's `scale` against
  `UIScreen.main.scale`. Scale -2 and 1.5. Sizes as in U9. Sizes 0 by 0, 0 by 10 and -10 by 10 (each
  **alone**): is a context pushed, is an image returned, what does ending then do?
- U38. `UIGraphicsBeginImageContext` against the options form with (false, 1): the (a) and U13 values
  equal.
- U39. `UIGraphicsGetImageFromCurrentImageContext()`: nil with no context; with a pushed plain bitmap
  context (D27 says nil); inside an image renderer's closure; taken twice with drawing between (is
  the first image unchanged?); and with the CTM and clip changed.
- U40. `UIGraphicsEndImageContext()`: with no context; with a plain context pushed on top of an image
  context (D28 says nothing happens: check what is current afterwards); inside a renderer's closure
  (**alone**). Ending two nested image contexts restores the outer one by identity.
- U41. `UIGraphicsPopContext()` with an empty stack (**alone**) and on an image context (**alone**).
- U42. Does a push save the graphics state and the pop restore it? The page of the push mentions saving
  the previous state. Change the CTM, clip and fill color of the pushed context before the pop and
  read them after; do the same with the context that was current below, and with one context pushed twice.
- U43. Is the stack per thread? Push on the main thread, read on another thread, waiting for it; then
  push there and read on main.
- U44. `setFill()`, `setStroke()` and `set()` act on the context on top of the stack: with a plain
  context pushed inside a renderer's closure, which of the two contexts takes the color, and is the
  renderer's color as before after the pop?

## Not probed

- A bitmap too large to allocate: no input has a bounded cost that shows the limit.
- One renderer used by two threads at the same time: the outcome would not be deterministic.
- Whether a renderer's contexts are freed under memory pressure: no public value shows it.
- A device with another screen: the pinned device fixes the defaults of U1; U4 covers the traits.
- High dynamic range beyond the value of `supportsHighDynamicRange`: the page has no text.

## Probe coverage

The compile probes reference the declarations listed in the area's API entries. Runtime probes
record format defaults and copies, range selection and raw values, geometry and entry state,
drawing and clipping, image snapshots, encodings, nested drawing and the older graphics-context
stack. The range-selection table includes both opacity settings and each of the seven content
categories in U30. The probes in the holdout set repeat public observations with different
dimensions, colors, scales or drawing coordinates, covering format copying, image and context
geometry, range selection, drawing and clipping, snapshots, reuse, nesting, encoding and legacy
context-stack behavior. All observations await an oracle run.

## Ended the process

Oracle request 001797660934595-91c10714 reported an uncaught
NSInternalInconsistencyException from UIGraphicsBeginImageContextWithOptions when invoked with
no image context active, opaque false, and (size, scale) equal to ((0, 0), 1),
((0, 10), 1), ((-10, 10), 1), or ((20, 12), -2). The exception reports that the bitmap context
could not be allocated. The precondition for bounded valid inputs is positive width and height,
with a positive scale or zero for screen scale. The four crashing sources were discarded.
The probes legacy_invalid_before_call, legacy_nearest_positive_width,
legacy_nearest_positive_size and legacy_nearest_positive_scale observe the state before
the failing call and the neighboring valid inputs. The remaining oracle recorder failures
were repaired by converting geometry and CGFloat explicitly to JSON-compatible numeric arrays
and Double values.

### Extended observations after review

U25 now has separate width, dash, join and undersized-rectangle observations, with
a transverse border sweep and corner samples for both join styles. A combined-settings
probe also records the interaction and the subsequent Core Graphics stroke. U14 has an
opaque legacy context observation of both context and image formats. U28 reads the
snapshot again after translating and clipping the context, with samples on both sides
of the clip inside the painted region. U29 samples the previously returned image before
and after a late fill, and the late snapshot after drawing. U17 records the next
context's full entry state and samples after an unbalanced save or restore. U42 records
fill colors after popping both repeated and distinct contexts, including changes made
to the covered context. U7 copies an opaque format and a renderer's bounded format.
These new and revised observations require fresh oracle answers.
