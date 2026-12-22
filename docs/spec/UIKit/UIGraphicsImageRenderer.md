<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIGraphicsImageRenderer

Spec memo for drawing into an image: the image renderer with its format and context, their base
classes, and the older functions around the current graphics context (PROMPT.md §7.6 step 2, a
baseline area). Implemented on the target in `Sources/UIKit/UIGraphics.swift`,
`Sources/UIKit/UIGraphicsRenderer.swift` and the bitmap context of `Sources/CoreGraphics/`; what
stays failing is in `docs/known-gaps/UIKit/UIGraphicsImageRenderer.md`.

State of this memo (2026-12-18): documentation and public oracle observations.
Probe names under "Oracle answers" identify JSON goldens in
`conformance/goldens/UIKit/UIGraphicsImageRenderer/`.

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
- D3. The bounds are in points. The simulator rounds the backing clip to whole pixels (U9). [Iinit] [Fb]
- D4. The format given is copied at initialization, so the caller may go on changing its own;
  [Rget] describes a copy on reading `format`, but the simulator returns the same mutable object on successive reads (U6). [Rinit] [Rget]
- D5. `allowsImageOutput` says whether the renderer can produce `CGImage`s. [Rget]
- D6. `image`, `pngData` and `jpegData` run the closure and return a `UIImage`, PNG data or JPEG data
  of what it drew. [Iimg] [Ipng] [Ijpg]
- D7. The JPEG quality runs from 0 (most compression) to 1 (documented as lossless, contradicted by U34). JPEG stores no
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
- D17. `cgContext` is the underlying context; `format` has the renderer's format values but is a distinct, unequal object on the simulator (U6). [Ccg] [Cfmt]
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

## Oracle answers

Format

- U1. On the pinned screen all three factories produce scale 3, opaque false, range automatic (0), extended true, HDR false and zero bounds. Repeated calls yield distinct objects (`format_defaults`).
- U2. Unspecified, automatic, extended and standard have raw values -1, 0, 1, 2. All of -2 through 4 and 100 are accepted with the same raw value (`range_raw_values`).
- U3. The extended Boolean is false for -1 and 2, true for 0 and 1. Setting it false selects standard and true selects extended from either tested starting case (`range_switches`).
- U4. Traits with scale 1, 2 or 3 retain that scale; unset uses 3. For every scale, unset gamut selects automatic, sRGB standard and P3 extended. Opaque and HDR are false and bounds zero (`trait_formats`).
- U5. On 40×30 bounds, scale 0 reads back 0 but renders at screen scale 3 (120×90 pixels); 0.5 and 1.5 read back unchanged and render 20×15 and 60×45 pixels, respectively, all with size 40×30. Scale -2 reads back unchanged and returns a zero-size image of scale 1 with no CGImage fields. NaN and infinity read back as such and yield zero size (`scale_0`, `scale_0_5`, `scale_1_5`, `scale_negative_2`, `scale_nan`, `scale_infinity`).
- U6. Initialization copies the supplied format: changing original scale 2 to 3 and opacity false to true leaves the renderer at scale 2, opaque false. Two renderer.format reads are identical; changing that object to scale 4 changes context.format and the returned image scale to 4. Context.format is distinct and unequal; original bounds remain zero while renderer and context bounds are (0,0,40,30). This contradicts the getter-copy documentation (`format_copy`).
- U7. Copies retain all recorded format fields, including opacity and nonzero renderer bounds; copies are distinct and unequal to the originals (`format_copy`).

Renderer and geometry

- U8. Both origin cases yield 80×60 pixels, size 40×30, scale 2 and clip equal to supplied bounds. CTM is (2,0,0,-2,-20,100) for origin (10,20), and (2,0,0,-2,20,50) for (-10,-5). Origin-relative fill reaches the corner; the fill at zero is outside the positive bounds, inside the negative ones (`bounds_positive`, `bounds_negative`).
- U9. At scales 1, 2, 3, size 10.5×7.25 yields 11×8, 21×15, 32×22 pixels. Size 10.1×10.9 at 1 yields 11×11. Image size and clip size equal pixel dimensions divided by scale, and the CTM flip translation is the rounded pixel height (`fractional_1_10_5`, `fractional_2_10_5`, `fractional_3_10_5`, `fractional_1_10_1`).
- U10. All four sizes (0,0), (0,10), (10,0), (-10,10) call no closure, return size zero with no CGImage, and return zero bytes for PNG and JPEG (`empty_0_0_*`, `empty_0_10_*`, `empty_10_0_*`, `empty_negative_10_10_*`, each of image, pngData, jpegData).
- U11. allowsImageOutput true, rendererContextClass is UIGraphicsImageRendererContext. The context factory with the bounded scale-2 format returns 80×60, 8/32 bits, alpha 2, bitmap 8194, sRGB, row 320, identity CTM and clip (0,0,80,60). The drawing transform is absent before preparation (`output_context`).
- U12. Each of image, pngData and jpegData calls its closure once at both standard and automatic range (`closure_counts`).

State at entry

- U13. At scales s=1,2,3, standard context has CTM (s,0,0,-s,0,30s), device transform (s,0,0,s,0,0), clip (0,0,40,30), empty path, interpolation 0, width 40s, height 30s, row 160s, 8/32 bits, alpha 2, bitmap 8194, kCGColorSpaceSRGB (`entry_scale_1`, `entry_scale_2`, `entry_scale_3`).
- U14. Legacy options use the same geometry and numeric state at these scales and scale 0 selects 3, but space is kCGColorSpaceDeviceRGB. The opaque 28×18 scale-3 case has width 84, height 54, row 352, alpha 6, bitmap 8198 in context and image (`legacy_entry_scale_1`, `legacy_entry_scale_2`, `legacy_entry_scale_3`, `legacy_entry_screen`, `legacy_entry_opaque`).
- U15. Renderer default fill and stroke produce opaque black (`entry_colors_false`, `entry_colors_true`).
- U16. Untouched renderer and legacy pixels are transparent black if nonopaque, opaque black otherwise. In opaque contexts half-alpha red becomes premultiplied (0.501961,0,0,1), cleared pixels black with alpha 1 (`entry_colors_false`, `entry_colors_true`, `legacy_colors_false`, `legacy_colors_true`, `opaque_clear`).
- U17. The subsequent rendering has normal entry state, fresh pixels and black default fill; earlier red image remains red. Extra save or restore does not prevent rendering and the next context still has normal entry state and black fill (`reuse_state`, `unbalanced_saveGState`, `unbalanced_restoreGState`).
- U18. Same or different renderer nesting gives distinct contexts and restores outer current context, with independent correct red outer and green inner samples (`nesting`).
- U19. Current context is identical to cgContext during drawing, restored afterwards with or without a previously pushed context; legacy image retrieval also succeeds during rendering (`current_context_identity`).
- U20. Unbalanced push leaves renderer context current afterwards (extra context no longer current, original not restored); unbalanced pop leaves renderer context noncurrent during closure and original restored afterwards (`renderer_unbalanced_push`, `renderer_unbalanced_pop`).

Fill, stroke, clip

- U21. Implicit fill uses copy even with context normal, and honors global alpha (half red replaces blue with premultiplied half red) (`fill_implicit_copy`, `fill_implicit_normal`, `fill_global_alpha`).
- U22. Explicit multiply produces black on red over blue. Later ordinary CG fill produces red after either explicit operation, demonstrating that multiply does not persist for that fill (`fill_explicit_mode`, `stroke_explicit_mode`).
- U23. Implicit stroke similarly uses copy and honors global alpha (`stroke_implicit_copy`, `stroke_implicit_normal`, `stroke_global_alpha`).
- U24. Default one-point stroke is inside the rectangle: both outside samples clear, 0.25 and 0.75 inside red, 1.25 inside clear (`stroke_placement`).
- U25. Width 4 paints the sweep samples at x=164,172,184,200,216 at scale 16, with samples x=156 and 232 clear, consistent with a four-point inside border. Later CG stroke retains width 4. Dash creates gaps; round join removes a corner sample present with miter; combined settings retain dash and width behavior. All samples of the undersized rectangle are clear (`stroke_line_settings`, `stroke_dash_settings`, `stroke_join_settings`, `stroke_combined_settings`, `stroke_smaller_than_width`).
- U26. Fill and stroke discard the pending path. Negative rectangles paint sampled standardized regions; empty and null cases paint nothing; infinite fill paints all samples, infinite stroke none (`pending_path`, `fill_rect_empty`, `fill_rect_negative`, `fill_rect_null`, `fill_rect_infinite`, corresponding `stroke_rect_*`).
- U27. Repeated clips intersect to (15,15,10,10). Transformed clip is (2,2,8,7), restoring state brings back (2,2,30,24). Pending path is discarded. Empty clip clears all samples; negative, null and infinite cases leave the recorded samples painted (`clip_intersection`, `clip_transformed`, `pending_path`, `clip_rect_empty`, `clip_rect_negative`, `clip_rect_null`, `clip_rect_infinite`).

Images

- U28. Snapshot identity differs between reads. Initial snapshot transparent, and remains so after drawing; later snapshots and final image show two red and one clear sample, even after clip and CTM change. All four images 80×60, size 40×30, scale 2, orientation 0, sRGB, 8/32 bits, alpha 2, bitmap 8194 (`current_image_snapshot`).
- U29. Retained context returns a late snapshot, size 40×30, with the same red and clear samples as the returned image. A late fill through retained cgContext leaves both sampled returned-image pixels unchanged (`retained_currentImage`, `retained_cgContext`).
- U30. The following tables state the full result of the fourteen `range_table_<opaque>_<content index>` goldens. Each cell is context entry / image format; all images are 20×12, size 20×12, scale 1, orientation 0. All contexts have CTM (1,0,0,-1,0,12), clip (0,0,20,12), empty path and interpolation 0.

| Label | Alpha | Bitmap | Bits/component,pixel | Color space | Model | Bytes/row | Width×height | Device transform |
|---|---:|---:|---|---|---|---|---|---|
| F1 | 0 | 0 | 0/0 | nil | - | 0 | 0×0 | 1,0,0,-1,0,12 |
| F2 | 1 | 1 | 8/16 | kCGColorSpaceGenericGrayGamma2_2 | 0 | - | 20×12 | - |
| F3 | 1 | 4353 | 16/64 | kCGColorSpaceExtendedSRGB | - | 160 | 20×12 | 1,0,0,1,0,0 |
| F4 | 1 | 4353 | 16/64 | kCGColorSpaceExtendedSRGB | 1 | - | 20×12 | - |
| F5 | 2 | 8194 | 8/32 | kCGColorSpaceSRGB | - | 96 | 20×12 | 1,0,0,1,0,0 |
| F6 | 2 | 8194 | 8/32 | kCGColorSpaceSRGB | 1 | - | 20×12 | - |
| F7 | 1 | 1 | 8/32 | kCGColorSpaceSRGB | 1 | - | 20×12 | - |
| F8 | 0 | 0 | 8/8 | kCGColorSpaceGenericGrayGamma2_2 | 0 | - | 20×12 | - |
| F9 | 5 | 4357 | 16/64 | kCGColorSpaceExtendedSRGB | - | 160 | 20×12 | 1,0,0,1,0,0 |
| F10 | 5 | 4357 | 16/64 | kCGColorSpaceExtendedSRGB | 1 | - | 20×12 | - |
| F11 | 6 | 8198 | 8/32 | kCGColorSpaceSRGB | - | 96 | 20×12 | 1,0,0,1,0,0 |
| F12 | 6 | 8198 | 8/32 | kCGColorSpaceSRGB | 1 | - | 20×12 | - |
| F13 | 5 | 5 | 8/32 | kCGColorSpaceSRGB | 1 | - | 20×12 | - |

| Opaque | Content (index) | Unspecified (-1) | Automatic (0) | Extended (1) | Standard (2) |
|---|---|---|---|---|---|
| false | nothing (0) | F1/F2 | F1/F2 | F3/F4 | F5/F6 |
| false | opaque black (1) | F1/F7 | F1/F7 | F3/F4 | F5/F6 |
| false | opaque gray (2) | F1/F7 | F1/F7 | F3/F4 | F5/F6 |
| false | sRGB color (3) | F1/F7 | F1/F7 | F3/F4 | F5/F6 |
| false | translucent sRGB (4) | F1/F7 | F1/F7 | F3/F4 | F5/F6 |
| false | extended sRGB (5) | F1/F4 | F1/F4 | F3/F4 | F5/F6 |
| false | Display P3 red (6) | F1/F4 | F1/F4 | F3/F4 | F5/F6 |
| true | nothing (0) | F1/F8 | F1/F8 | F9/F10 | F11/F12 |
| true | opaque black (1) | F1/F13 | F1/F13 | F9/F10 | F11/F12 |
| true | opaque gray (2) | F1/F13 | F1/F13 | F9/F10 | F11/F12 |
| true | sRGB color (3) | F1/F13 | F1/F13 | F9/F10 | F11/F12 |
| true | translucent sRGB (4) | F1/F13 | F1/F13 | F9/F10 | F11/F12 |
| true | extended sRGB (5) | F1/F10 | F1/F10 | F9/F10 | F11/F12 |
| true | Display P3 red (6) | F1/F10 | F1/F10 | F9/F10 | F11/F12 |

- U31. In Display P3 samples, automatic, extended and unspecified give (1,0,0,1) and (1,0.145098,0.505882,1); standard gives (0.917647,0.2,0.137255,1) and (0.917647,0.2,0.498039,1) (`wide_color_samples`).
- U32. Unclosed transparency layer leaves both recorded pixels clear (`unclosed_layer`).
- U33. PNG output 48×32, decode scale 1 and size 48×32. Color type 6 nonopaque, 2 opaque. Standard, automatic and unspecified depth 8, chunks IHDR,sRGB,eXIf,pHYs,iDOT,IDAT,IDAT,IEND. Extended depth 16, replacing sRGB with iCCP,cICP. All comparisons with repeated PNG and image.pngData are byte-equal. Decoded standard/automatic/unspecified samples are (0.8,0.2,0.101961,1), (0.101961,0.4,0.05098,0.501961), clear, or alpha 1 in the latter two for opaque. Extended nonopaque gives (0.8,0.2,0.098039,1), (0.058824,0.2,0.035294,0.501961), clear; opaque gives (0.8,0.2,0.098039,1), (0.098039,0.4,0.05098,1), opaque black (`png_header`).
- U34. JPEG frame 96×64 with 8-bit, 3 components; sampling factors 2×2,1×1,1×1 at 0 and 0.5, all 1×1 at 1. Transparent rendering composites over white, opaque rendering over black. At quality 1 the input (0.45,0.25,0.75,1) decodes to (0.45098,0.25098,0.752941,1), demonstrating changed color even there. Half-alpha samples at quality 1 are (0.898039,0.6,0.701961,1) nonopaque and (0.4,0.101961,0.203922,1) opaque. Quality -1 matches 0; 2 and NaN match 1 by byte equality (`jpeg_header`, `jpeg_quality_negative_1`, `jpeg_quality_2`, `jpeg_quality_nan`).

Closures

- U35. Calls draw then completion with same context, current during draw but not during completion. Completion fill returns normally and default completion works; zero-size run throws without drawing (`run_drawing_actions`, `run_empty`).
- U36. First run sequence class, context, prepare, draw; second class, prepare, draw with same CGContext reused (`renderer_subclass`).

Older functions and stack

- U37. Scale zero uses screen scale 3. Fractional sizes round like U9; scale 1.5 on 20×12 gives 30×18 and scale 1.5. Valid calls push and restore. Invalid negative scale and nonpositive sizes end the process (see "Ended the process"); positive 0.5 scale on 20×12 gives 10×6, positive fractional widths and sizes give at least one pixel in the tested cases (`legacy_entry_screen`, `legacy_size_*`, `legacy_nearest_positive_scale`, `legacy_nearest_positive_size`, `legacy_nearest_positive_width`, `legacy_invalid_before_call`).
- U38. Simple and options(false,1) state and image fields identical for 24×16 (`legacy_equivalence`).
- U39. Nil without current context and with plain pushed CGContext; nonnil inside renderer. Snapshot before later drawing retains red and clear samples while subsequent snapshot is green and clear. Changing clip and CTM leaves snapshots full size and same samples (`legacy_no_context`, `plain_context_stack`, `current_context_identity`, `legacy_nested`, `legacy_changed_transform`).
- U40. End without context leaves current unchanged; with plain context on top leaves plain current; inside renderer removes current renderer context and restores previous context after return. Nested image contexts restore outer by identity (`legacy_no_context`, `plain_context_stack`, `renderer_legacy_end`, `legacy_nested`, `legacy_unbalanced_end`).
- U41. Empty pop leaves current unchanged, pop on image context restores previous (`pop_empty`, `legacy_unbalanced_pop`).
- U42. Push/pop do not restore graphics state. Repeated context retains changed CTM (1,0,0,1,4,3), clip (2,3,14,12), green fill. Distinct lower and upper contexts retain changes made while covered/current respectively, including lower green and upper yellow fill and their changed clips/transforms (`push_graphics_state`, `push_distinct_contexts`).
- U43. Stack is independent between main and worker threads in the tested sequence (`thread_context_stack`).
- U44. Outer setFill red and inner set green affect their respective current contexts; outer remains red after inner context ends (`stack_colors`).

Additional observations

- U45. For NaN and positive infinity scales the closure is never called, and the resulting image
  has size (0,0), scale 1 and no CGImage (`scale_nan`, `scale_infinity`).
- U46. Both explicit multiply fill and stroke honor the clip (6,6,25,19) and global alpha 0.5.
  The painted samples over opaque blue are (0,0,0.498039,1), while samples outside the clip
  remain blue. The clip is unchanged after the operation. Subsequent direct fill and stroke
  inside the clip yield (0.501961,0,0.498039,1) and (0,0.501961,0.498039,1), respectively,
  demonstrating preservation of normal blend mode, alpha and the red fill and green stroke
  colors. Their samples outside the clip remain blue (`fill_explicit_state`, `stroke_explicit_state`).
- U47. In the completion closure, `currentImage` has size 40×30 and a CGImage. Its sampled pixels
  show both the green completion fill and the earlier red drawing fill, with the third sample
  transparent (`run_drawing_actions`).
- U48. In a nonopaque legacy context, the default fill and stroke both paint opaque black, and
  the two untouched samples are transparent (`legacy_default_colors`).
- U49. With a plain context pushed inside the renderer's closure, `setStroke()` changes that
  context's stroke to green. Popping restores the renderer context by identity, and both its
  earlier and later strokes are red (`stack_stroke_colors`).
- U50. `stroke(_:)` honors nonzero dash phase: with width 4, round join and dash lengths [4,4],
  changing phase from 0 to 3 changes the opaque-red and transparent samples along the top border
  (`stroke_dash_phase`).

## Not probed

- A bitmap too large to allocate: no input has a bounded cost that shows the limit.
- One renderer used by two threads at the same time: the outcome would not be deterministic.
- Whether a renderer's contexts are freed under memory pressure: no public value shows it.
- A device with another screen: the pinned device fixes the defaults of U1; U4 covers the traits.
- High dynamic range beyond the value of `supportsHighDynamicRange`: the page has no text.

Choices the target makes where nothing above decides:

- `clip(to:)` with a negative height leaves the clip, as with the recorded negative width
  (`clip_rect_negative`).
- `stroke(_:)` insets the rectangle by half the line width, so one narrower than the line in either
  dimension paints nothing. Settled by rectangles narrower in one dimension only, and as wide as the
  line.
- `stroke(_:)` of a rectangle with a NaN or infinite coordinate that is neither null nor infinite
  ends the process as `CGContext.stroke(_:)` does. Settled by such rectangles.
- An automatic-range bitmap turns half-float when a fill or stroke color has a component more than 1/1024
  outside 0...1; a clear alone counts as drawing. Settled by samples of fills with components just
  outside the range, and of a closure that only clears.
- `UIGraphicsImageRenderer` pops one stack entry after its closure. Settled by popping inside a
  renderer nested in an image context and reading the current context afterwards.
- `jpegData` samples chroma 4:4:4 at quality 1 and 4:2:0 below it, and maps the quality linearly
  onto libjpeg's. Settled by the frame headers at qualities such as 0.8, 0.9 and 0.99.
- `pngData` and `jpegData` of a bitmap with nothing drawn keep it gray.
- `UIColor.set()`, `setFill()` and `setStroke()` with no current context change nothing. Settled by
  calling each with the stack empty and recording that the process goes on.
- The extended-range PNG holds Display P3 samples, clipped to that gamut, under `cICP` alone, and
  the color samples stay premultiplied: U33's info and half-alpha samples show both.
- `jpegData` of a half-float bitmap traps. Settled by the frame, decoded image and samples of an
  extended-range JPEG.
- Traps (`nashiUnimplemented`): a range raw value outside -1...2 at rendering, a side over 2^20
  pixels, an image drawn from a half-float or Display P3 source into an automatic bitmap, and
  `allowsImageOutput`, `context(with:)` and `prepare(_:with:)` of the base `UIGraphicsRenderer`.
- Display P3 conversion uses the CSS Color 4 matrices and the sRGB curve
  (https://www.w3.org/TR/css-color-4/); `wide_color_samples` agrees with them.

## Probe coverage

The compile probes reference the declarations listed in the area's API entries. Runtime probes
record format defaults and copies, range selection and raw values, geometry and entry state,
drawing and clipping, image snapshots, encodings, nested drawing and the older graphics-context
stack. The range-selection table includes both opacity settings and each of the seven content
categories in U30. The probes in the holdout set repeat public observations with different
dimensions, colors, scales or drawing coordinates, covering format copying, image and context
geometry, range selection, drawing and clipping (including explicit blend mode with global alpha
and a rectangle that crosses the clip boundary), snapshots, reuse, nesting, encoding and legacy
context-stack behavior. The public observations above cite the committed oracle goldens.

## Ended the process

In oracle request 001797660934595-91c10714 the process ended in
`UIGraphicsBeginImageContextWithOptions`, called with no image context active and opaque false, for
each of these (size, scale) pairs: ((0, 0), 1), ((0, 10), 1), ((-10, 10), 1), ((20, 12), -2). Those
four probes were discarded and have no golden. The neighboring inputs that return bound the
precondition: positive width and height, with a scale that is positive or zero
(`legacy_nearest_positive_width`, `legacy_nearest_positive_size`, `legacy_nearest_positive_scale`,
`legacy_entry_screen`). `legacy_invalid_before_call` records the state before such a call.
