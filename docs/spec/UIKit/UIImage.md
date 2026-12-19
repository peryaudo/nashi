<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIImage

Spec memo for images made at run time: made from a `CGImage` or from PNG and JPEG data, their
attributes, the copies with changed attributes, drawing, encoding and equality (PROMPT.md §7.6
step 2, a baseline area: nothing under `Sources/`).

State of this memo (2026-12-19): documentation only. The oracle has not run for this area. Nothing
below is an observation of `UIImage` unless it cites a golden.

## Sources

Read 2026-12-19 from developer.apple.com, at most one page per second, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. `I` stands for
`https://developer.apple.com/documentation/uikit/uiimage`.

| Tag | Page |
|---|---|
| [I] | I |
| [data] | I/init(data:), I/init(data:scale:) |
| [cg] | I/init(cgimage:)-14qlb, I/init(cgimage:scale:orientation:)-2ouhh |
| [get] | I/cgimage |
| [size] [scale] | I/size, I/scale |
| [ori] | I/imageorientation |
| [O] | I/orientation, with the pages of its eight cases and of `init(rawValue:)` |
| [exif] | https://developer.apple.com/documentation/imageio/cgimagepropertyorientation |
| [flip] | I/withhorizontallyflippedorientation() |
| [mode] | I/renderingmode-swift.property, I/withrenderingmode(_:) |
| [M] | I/renderingmode-swift.enum, with the pages of its three cases and of `init(rawValue:)` |
| [tmpl] | https://developer.apple.com/documentation/uikit/providing-images-for-different-appearances |
| [tint] | I/withtintcolor(_:), I/withtintcolor(_:renderingmode:) |
| [cap] | I/resizableimage(withcapinsets:), I/resizableimage(withcapinsets:resizingmode:) |
| [capget] | I/capinsets, I/resizingmode-swift.property |
| [Z] | I/resizingmode-swift.enum, with the pages of its two cases and of `init(rawValue:)` |
| [align] | I/alignmentrectinsets, I/withalignmentrectinsets(_:) |
| [at] | I/draw(at:), I/draw(at:blendmode:alpha:) |
| [in] | I/draw(in:), I/draw(in:blendmode:alpha:) |
| [pat] | I/drawaspattern(in:) |
| [png] [jpg] | I/pngdata(), I/jpegdata(compressionquality:) |
| [fmt] | I/imagerendererformat (a declaration and one line) |
| [plain] | I/images, I/duration, I/issymbolimage, I/flipsforrighttoleftlayoutdirection, I/baselineoffsetfrombottom-3emg, I/ishighdynamicrange |
| [ins] | https://developer.apple.com/documentation/uikit/uiedgeinsets |
| [eq] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:), https://developer.apple.com/documentation/objectivec/nsobjectprotocol/hash |
| [init] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/init() |

## Scope

The entries of `api-docs/UIKit.json` with `"area": "UIKit/UIImage"`: the class with the members below,
and the enumerations `UIImage.Orientation`, `UIImage.RenderingMode` and `UIImage.ResizingMode`, whole.

- The class entry has `membersTranscribed: false`: images from asset catalogs, system symbols, Core
  Image, animations, files and archives are left out. `docs/known-gaps/UIKit/UIImage.md` lists every
  documented member and conformance without an entry.
- Beyond the members the goal of the area names, these have entries because they are attributes of
  the same images: `capInsets`, `resizingMode`, `renderingMode`, the alignment insets,
  `withHorizontallyFlippedOrientation()`, `drawAsPattern(in:)`, `imageRendererFormat` (which
  `UIKit/UIGraphicsImageRenderer` left to this area) and the six attributes of [plain], which a plain
  bitmap image answers with one fixed value.
- `isEqual(_:)`, `hash` and `init()` have entries with `requirementOf`, as in `UIKit/UIColor`.
- `UIEdgeInsets` [ins] has no entries in any area yet; probes of this one use its
  `init(top:left:bottom:right:)`, `zero` and its four fields.
- `CGImage` belongs to `CoreGraphics/CGImage`, `CGBlendMode` to `CoreGraphics/BitmapContext`, the
  arithmetic of blending to `CoreGraphics/BlendModes`, image drawing by Core Graphics to
  `CoreGraphics/ImageDrawing`, decoding to `ImageIO/ImageSource`, the renderer to
  `UIKit/UIGraphicsImageRenderer`. Probes use them without this area listing them.
- What an image view does with an image is `UIKit/UIImageView`.
- `SendableMetatype`, `Copyable` and `Escapable`, which the page lists, have no entry.
- A platform for which a page states no version is left out of the entry. The pages of `pngData()`,
  `jpegData(compressionQuality:)`, `Orientation` and `ResizingMode` state only watchOS 2.0. This says
  nothing about iOS; the compile probes show whether they are there.

**Compile probes.** Each entry names its probe in `compileProbe`; the conformances of one type share
`compile_conformances_<Type>`. The overloads of `draw`, `withTintColor` and `resizableImage` are
referenced with the function type written out.

## Documented behavior

Making an image
- D1. An image object is immutable: its attributes are fixed when it is made, and it may be made and
  used on any thread. [I]
- D2. `init(data:)` and `init(data:scale:)` accept data in a format the system supports and answer
  nil when no image can be made from it. [data]
- D3. `init(cgImage:)` and `init(cgImage:scale:orientation:)` are not failable in Swift. [cg]
- D4. The scale divides the pixel size to give `size`. It is 1 unless it is given or comes from a
  file name. [data] [cg] [scale]
- D5. `size` is in points and takes the orientation into account. Size times scale is the size in
  pixels. [size] [scale]
- D6. `cgImage` is the underlying Quartz image; nil for an image made from a `CIImage`. [get]
- D7. `imageOrientation` is `up` by default, or what the metadata of the image (Exif, for one) says.
  [ori]

Orientation
- D8. The case names the transform UIKit applies to the stored pixels to display the image: `left` is
  a quarter turn counterclockwise, `right` a quarter turn clockwise, `down` a half turn, `upMirrored`
  a horizontal and `downMirrored` a vertical flip; `leftMirrored` is a quarter turn clockwise and then
  a horizontal flip, `rightMirrored` a quarter turn counterclockwise and then a horizontal flip. [O]
- D9. With `w` by `h` stored pixels `E(column, row)` from the top left, the displayed pixel `D(x, y)`
  is as follows. The table is derived here from D8; it agrees with the table of
  [ImageSource](../ImageIO/ImageSource.md) for the same-named Exif cases, derived there from other
  pages.

| Case | D(x, y) | Displayed pixels |
|---|---|---|
| `up` | E(x, y) | w × h |
| `down` | E(w-1-x, h-1-y) | w × h |
| `left` | E(w-1-y, x) | h × w |
| `right` | E(y, h-1-x) | h × w |
| `upMirrored` | E(w-1-x, y) | w × h |
| `downMirrored` | E(x, h-1-y) | w × h |
| `leftMirrored` | E(y, x) | h × w |
| `rightMirrored` | E(w-1-y, h-1-x) | h × w |

- D10. The raw values differ from those of `CGImagePropertyOrientation`; the same names correspond.
  [O] [exif] The one value a page states is 7 for `leftMirrored` [exif]. If the raw values followed
  the order in which [O] lists the cases, from 0, it would be 6 (U1).
- D11. `withHorizontallyFlippedOrientation()` returns an image whose orientation is the mirrored
  version of the original's (`left` gives `leftMirrored`), leaving
  `flipsForRightToLeftLayoutDirection` as it was. [flip]

Rendering mode and tint
- D12. The default mode is `automatic`: the context in which the image is used decides.
  `alwaysOriginal` draws the image's colors; `alwaysTemplate` ignores them. [mode] [M]
- D13. Of a template image only the opacity counts; a view paints its tint color through it. [tmpl]
- D14. `withRenderingMode(_:)` returns a new image with the mode. [mode]
- D15. `withTintColor(_:)` gives, for a bitmap image, what comes of painting the tint color and then
  the image over it in the mode `destinationIn`: the color, with the image's alpha. The rendering
  mode stays the original's; the second form sets it. [tint]

Resizable images
- D16. `resizableImage(withCapInsets:)` returns a new image with the insets and leaves the original
  as it was; it also replaces insets set before. [cap]
- D17. The insets cut the image into at most nine parts. Corners keep their size, edges grow along
  one axis, the center along both. [I] [capget]
- D18. `tile` repeats the inner part, `stretch` scales it. [Z] The form without a mode tiles, except
  that a resizable part one pixel wide or high is stretched. Zero insets tile the whole image. [cap]
- D19. `resizingMode` is `tile` by default, and `capInsets` is zero for an image not made resizable.
  Such an image is stretched whole when drawn larger, so zero insets mean two different things
  depending on how the image was made. [capget]

Alignment
- D20. `alignmentRectInsets` are a hint for layout; `withAlignmentRectInsets(_:)` returns a new image
  that has them. [align]

Drawing
- D21. All four `draw` methods draw into the current context, honor the orientation and the context's
  transform, and place the image down and to the right of the point or of the rectangle's origin. [at]
  [in]
- D22. `draw(in:)` scales the image to the rectangle. [in]
- D23. The short forms use the mode `normal` at full opacity. In the long forms alpha runs from 0 to 1,
  and more than 1 counts as 1. [at] [in]
- D24. `drawAsPattern(in:)` tiles the rectangle with the image, without gaps and ignoring the fill
  color. [pat]

Encoding
- D25. `pngData()` and `jpegData(compressionQuality:)` answer nil when the image has no data or its
  `CGImage` has a pixel format that cannot be encoded. Quality runs from 0, smallest, to 1, best.
  [png] [jpg]
- D26. `imageRendererFormat` is the renderer format that suits the image. [fmt]

Equality
- D27. Two images are equal when they share the same backing storage and have matching attributes:
  scale, orientation and rendering mode are named as examples. Images made separately from the same
  pixels or the same file contents can be unequal. `==` in Swift calls `isEqual(_:)`. [I]
- D28. Equal objects have equal hashes. `isEqual(nil)` is false. [eq]

Plain bitmap images
- D29. `images` is nil and `duration` 0 for an image that is not animated; `isSymbolImage` is false
  for anything but a symbol. [plain]

## How the probes should record

- **Inputs.** A `CGImage` is made from bytes the probe states, sRGB, 8 bits, `premultipliedLast`
  unless the format is the question. PNG and JPEG input is a byte array in the probe, encoded with
  free tools on Linux, so that a decoding probe does not depend on `pngData()`; a comment states the
  tool, the size and the colors. A round trip through the encoders is a separate question.
- **The attribute row.** For every image that is made or derived, record together: `size`, `scale`,
  `imageOrientation.rawValue`, `renderingMode.rawValue`, `capInsets`, `resizingMode.rawValue`,
  `alignmentRectInsets`, `flipsForRightToLeftLayoutDirection`, and the width and height of `cgImage`
  or that it is nil. A method that changes one attribute is thereby checked against losing another.
- **Samples.** Draw inside an image renderer with `scale` set, `opaque` false and `preferredRange`
  `.standard`; read the result by drawing its `cgImage` at its own pixel size, interpolation `.none`,
  mode `.copy`, into an RGBA, 8-bit, `premultipliedLast`, sRGB context. How the image under test is
  drawn must use the default interpolation, which is why samples keep away from edges.
- **Content.** Four quadrants of different colors with unequal red, green and blue, width unequal to
  height, every quadrant at least 8 by 8 pixels, so that a flip or a quarter turn shows at the four
  quadrant centers. Samples keep at least 3 destination pixels, and when the image is enlarged
  also 2 source pixels, from every change of color. For tiling, the repeated part consists of cells
  of at least 8 pixels.
- Also sample outside the expected image, so that a wrong place or size shows.
- Object identity is recorded as a Boolean (`===`), hashes only as equal or different. The text of
  `description` contains an address and is not recorded.
- Inputs marked **alone** may end the process. Each goes in a probe of its own, and what is recorded
  is only whether the process ended.

## Unspecified: confirm with a probe

Types and raw values
- U1. The raw value of each of the eight orientations, three rendering modes and two resizing modes,
  and what `init(rawValue:)` gives for -1, one past the last case, and 100: nil, or a value with that
  raw value. For `leftMirrored`, 6 or 7 (D10).

Making an image
- U2. `init(cgImage:)`: the attribute row, and whether `cgImage` is the same object as the one given
  (`===`), an equal one, or neither. The same for `init(cgImage:scale:orientation:)` at scale 2 with
  `left`: is the stored `CGImage` returned unturned?
- U3. `size` for 40×24 pixels at scale 1, 2 and 3, and for 7×5 pixels at 2 and 3: the exact quotient or
  a rounded size; for each scale with `up` and `right`.
- U4. `scale` and `size` for the given scales 0, 0.5, -2, NaN and infinity, with `init(cgImage:...)`
  and with `init(data:scale:)`: kept, replaced by 1, or nil for the failable form. Each **alone**.
- U5. From PNG data (RGBA, RGB, gray, palette) and JPEG data (color, gray): the attribute row, and of
  `cgImage` the bits per component and pixel, alpha info, bitmap info, color space name and model.
  Does the format match what `CGImageSourceCreateImageAtIndex` gives for the same bytes? Samples of
  the four quadrants, one of them half transparent for RGBA.
- U6. Does a density in the file (PNG `pHYs` and JPEG JFIF of 144 dpi) change `scale`, or is it 1?
- U7. JPEG data with each Exif orientation 1 to 8: `imageOrientation`, `size`, the width and height of
  `cgImage` (stored or displayed), and the quadrants when drawn. Orientation values 0 and 9: `up` or nil
  image. PNG data with an `eXIf` chunk of orientation 6: honored or ignored.
- U8. Nil or an image for: empty data; 16 bytes that are no image; the PNG signature alone; a PNG cut
  in the middle of its pixel data; a JPEG cut in the middle of its scan; a whole PNG followed by extra
  bytes. Where an image comes back from cut data: its `size`, whether `cgImage` is nil, and whether a
  quadrant before the cut is drawn.
- U9. `UIImage()`: the attribute row; whether `pngData()` and `jpegData(compressionQuality:)` give nil;
  whether drawing it returns and changes no pixel (**alone**).
- U10. The values of [plain] for an image from a `CGImage`, from PNG data and from a renderer;
  `baselineOffsetFromBottom` and `flipsForRightToLeftLayoutDirection` have no documented default.

Orientation
- U11. The four quadrants of `draw(at:)` at native size for each of the eight orientations: does the
  simulator follow the table of D9? Also one sample just outside the displayed size on each axis.
- U12. The same for `draw(in:)` with a rectangle of twice the displayed size, and with one whose
  proportions differ from the displayed size: is the turned image stretched to the rectangle's axes?
- U13. `withHorizontallyFlippedOrientation()` of each of the eight orientations: the resulting case.
  The mirrored version of a mirrored case is not documented; applied twice, is it the original's
  orientation? And the drawn quadrants for `up`, `left` and `leftMirrored`: is the displayed image
  mirrored left to right? D8 makes `left` and `leftMirrored` differ by a vertical flip of
  the displayed image, so the name and the picture cannot both be followed for `left`.
- U14. Does `cgImage` stay the same object across U13?

Drawing
- U15. `draw(at:)` at (10, 6): the quadrants land at the point in points; with renderer scales 1, 2 and
  3 and image scales 1 and 2, is the drawn size `size` in points, independent of both?
- U16. Context state before and after each `draw` method: CTM, clip bounds, interpolation quality; and
  by a Core Graphics fill afterwards, whether the context's blend mode, alpha and fill color are
  as before the call.
- U17. Context state as input: with the context's alpha at 0.5, is the image drawn by `draw(at:)` and
  `draw(in:)` at half or full opacity? With the context's blend mode at `multiply`, are the short
  forms `normal`? With alpha 0.5 in both the context and the argument of the long forms: 0.25 or 0.5?
- U18. The transform: the context translated by (12, 4), scaled by 2, and turned by 90 degrees; and a
  clip rectangle set before. The quadrants inside, and clear samples outside the clip.
- U19. Blend modes in `draw(in:blendMode:alpha:)` over an opaque and over a half transparent backdrop,
  with an opaque and a half transparent image, alpha 1 and 0.5. All 28 cases of `CGBlendMode`, since
  no rule here generates the answer for the one from another; record the domain whole. The comparison of interest is the
  same image drawn with `CGContext` in the same mode and alpha: equal or different. For `copy`,
  `clear`, `sourceIn` and `destinationIn` also a sample outside the rectangle: unchanged, or cleared.
- U20. The same comparison for `draw(at:blendMode:alpha:)` with `normal`, `multiply` and `copy` at 0.5.
- U21. Alpha -0.5, 0, 1.5, NaN: transparent, opaque or other. Documented only above 1.
- U22. `draw(in:)` with a rectangle of zero width, of negative width and height, `.null`, and
  `.infinite`: nothing drawn, drawn in the standardized rectangle, or flipped. Each **alone**.
- U23. `draw(at:)` and `draw(in:)` with no current context: returns or ends the process. **Alone**.
- U24. Into a context from `CGContext(...)` made current with `UIGraphicsPushContext`, whose
  y axis points up: is the image upside down in memory relative to a renderer's result?
- U25. `drawAsPattern(in:)` of a 16×16 image in the rectangle (5, 3, 40, 40): do the tiles start at the
  rectangle's origin, at the context's origin, or elsewhere? Is the tile 16 points for an image of 32
  pixels at scale 2? Is an orientation honored? With the context's alpha at 0.5: half or full opacity?

Rendering mode and tint
- U26. `withRenderingMode(_:)` for each mode from each mode: the attribute row; whether the mode the
  image already has gives the same object; whether `cgImage` is the same object.
- U27. A template image with colored pixels, one quadrant half transparent, drawn with `draw(at:)` and
  `draw(in:)` in a renderer: the original colors, black, the context's fill color, or a tint color,
  each with the image's alpha. Once with the fill color untouched and once after `setFill()` with a
  distinct color. The same for `automatic`.
- U28. `withTintColor(_:)` with an opaque color, and with one of alpha 0.5: the drawn quadrants (D15
  gives color alpha times image alpha) for originals in each rendering mode. In particular, is the
  tint drawn for a tinted image in mode `alwaysTemplate`?
- U29. `withTintColor(_:)`: the attribute row for an original with scale 2, orientation `left`, cap insets
  and alignment insets; is the mode the original's as D15 says? Is `cgImage` the original object, or
  a tinted bitmap: record its width, height and quadrant samples.
- U30. `withTintColor(_:renderingMode:)` for each mode: the attribute row and the drawn quadrants.
- U31. Tint applied twice: the last color alone, or a combination. Tint then `withRenderingMode(_:)`:
  is the tint kept?
- U32. `pngData()` of a template image and of a tinted image, decoded and sampled: original colors, or
  the colors as drawn.

Resizable images
- U33. `resizableImage(withCapInsets:)`: the attribute row for insets (8, 8, 8, 8), zero, negative, and
  insets whose sum exceeds the size; `resizingMode` when not given, and for both modes when given.
  Does a second call replace insets and mode?
- U34. A 24×24 image of nine 8×8 cells in nine colors, insets 8, drawn in 72×56 with `tile` and
  with `stretch`: the nine regions at their centers. Corners 8 points at every size?
- U35. The same image with a center of 16×16 made of four 8×8 cells, drawn large enough for two and a
  half repetitions: where the tiles start (left and top of the inner part, or centered, or aligned at
  the far side), whether the last is cut, and whether `stretch` scales the four cells.
- U36. Zero insets with `tile` (the two-argument form), zero insets with the one-argument form, zero
  insets with `stretch`, and the image never made resizable, each drawn at two and a half times its
  size: tiled or stretched (D18, D19).
- U37. An inner part one pixel wide with mode `tile`, and the same image at scale 2 where one pixel is
  half a point. Solid parts cannot tell a stretched from a tiled pixel; record only that the region
  is filled throughout.
- U38. Drawn in a rectangle smaller than the two caps together (12×12 for caps of 8): caps scaled down,
  overlapping or cut. Samples at the four corners at 2 points from each side.
- U39. The insets when the scale is 2 (points, not pixels) and when the orientation is `right`
  (relative to the displayed or to the stored image): use four different insets, each bounded by
  a change of color.
- U40. `draw(at:)` of a resizable image: the native size; the four `draw` methods honor the caps
  alike.
- U41. `pngData()` of a resizable image: the native pixels.

Encoding
- U42. `pngData()`: width, height, bit depth and color type of the header and the list of chunk names,
  for an opaque, a translucent, a gray and a 16-bit `CGImage`; decoded again, equal samples and `size`
  in pixels with scale 1. Is the output of two calls equal byte for byte?
- U43. Each orientation through `pngData()` and `init(data:)`: are the pixels turned before encoding, is
  an orientation written to the file, or is it lost? Record the header's width and height, the
  orientation and size read back, and the drawn quadrants.
- U44. The same for `jpegData(compressionQuality:)` at quality 1, with the frame's width and height and
  whether an Exif orientation is in the file.
- U45. Does scale 2 leave a trace in either format (a density), and does it change the pixel size?
- U46. JPEG of a translucent and of a fully transparent region: composited over white, over black, or
  the unpremultiplied color. The renderer composites over white (`jpeg_header` of
  `UIKit/UIGraphicsImageRenderer`); is this method the same?
- U47. Quality 0, 0.5, 1: the sampling factors in the frame header and the order of the sizes; -1, 2 and
  NaN compared with 0 and 1 byte for byte.
- U48. Nil or data for `CGImage`s in odd formats: an image mask, alpha only, CMYK, 1-bit gray,
  32-bit float. Which ones count as unsupported is not documented; one probe per format, with both
  encoders.
- U49. `imageRendererFormat` of an opaque, a translucent and a gray image at scales 1 and 2: `scale`,
  `opaque`, `preferredRange.rawValue`, `bounds`; the same for a wide-color (Display P3, 16-bit) image;
  whether two reads give the same object.

Equality
- U50. `==` and whether the hashes are equal, for these pairs: the image with itself; two from one
  `CGImage` object; two from two `CGImage`s made of the same bytes; two from a `CGImage` and its
  `copy()`; two from one `Data` value; an image and one made from its `cgImage`; two `UIImage()`.
- U51. The same for two images from one `CGImage` that differ in one attribute: scale; orientation;
  rendering mode; tint color (different colors, and the same color twice); cap insets; resizing
  mode; alignment insets; `up` and twice flipped. D27 names only three attributes.
- U52. `isEqual(_:)` with nil, with a string and with the `CGImage`: false.

Derived copies
- U53. From one original with scale 2, orientation `right`, cap insets, alignment insets and mode
  `alwaysTemplate`: the attribute row after each of the `with...` and `resizableImage` methods. Is
  every attribute but the named one kept?
- U54. `withAlignmentRectInsets(_:)` with positive, zero and negative insets: values read back, and no
  effect on `size` or on what is drawn.

Reading U19 and U48 as tables: each answers with one datum per member of a listed domain that no rule
generates, so the whole domain is recorded, not a selection.

## Not probed

- `withTintColor(_:)` with a dynamic color: when it is resolved (at the call, or at drawing) is open. It
  would take one dynamic color, one image, and drawing under a light and a dark trait collection.
- The colors of samples on an edge or in the transition between two source pixels of an enlarged
  image: they belong to `CoreGraphics/ImageDrawing` and `CoreGraphics/EdgeCoverage`.
- Images from asset catalogs, symbols, files, animations and Core Image: see the known gaps.
- Purging and reloading of image data under memory pressure: no public value shows it.
- HEIC data: a codec with patent royalties (PROMPT.md §2.3a).

## Probe coverage before oracle

Public probes include compile references for the area's entries, the enum raw-value
domains, independent PNG and JPEG inputs produced with Pillow, bitmap attributes,
orientation drawing, renderer and pushed-context drawing, blend modes, tint and
rendering modes, resizing and alignment, encoding and equality. The protected
set in `conformance/holdout/` varies inputs for bitmap attributes, size and
orientation, rendering and tint, cap and alignment insets, drawing and context
state, PNG and JPEG, renderer format, plain-image attributes and equality.

The oracle must establish the answers.


### Revised observations for U18, U25, U37, U39, U40, U45 and U48

- `transformed_clip`, `draw_pattern` and `caps_one_pixel` sample interior
  colors. The pattern uses a 48-point tile and a rectangle offset by 12 points,
  so samples can distinguish both candidate origins while retaining a margin.
  The one-pixel center uses vertical bands of solid color.
- `caps_transformed` uses separate colored bands bounded by the four requested
  insets in stored pixels at scale 2. Its two sample axes distinguish the
  candidate stretched boundaries for points and pixels, and for stored and
  displayed axes. `caps_enlarged_draw` compares both rectangle drawing forms
  in each resizing mode, with an ordinary image as a control.
- `png_scale_density` reads the two pixels-per-unit fields and unit specifier
  of the PNG pHYs chunk for the same CGImage at scales 1 and 2.
- `encode_format_alpha_only` uses the documented optional-color-space
  CGBitmapInfo initializer of CGContext (see [BitmapContext](../CoreGraphics/BitmapContext.md),
  the initializer to call) with nil space, then makeImage(). It records the
  actual alpha information and mask status as well as both encoders. The
  earlier gray-context route in [CGImage](../CoreGraphics/CGImage.md), U19,
  returned a mask rather than a CGImage with alphaInfo.alphaOnly. The oracle
  must establish whether the nil-space route can produce the latter.
