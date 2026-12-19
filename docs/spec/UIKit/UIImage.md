<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIImage

Spec memo for images made at run time: made from a `CGImage` or from PNG and JPEG data, their
attributes, the copies with changed attributes, drawing, encoding and equality (PROMPT.md §7.6
step 2, a baseline area: nothing under `Sources/`).

State of this memo (2026-12-19): documented behavior and public oracle observations. The
answers below identify the golden records in `conformance/goldens/UIKit/UIImage/` by basename.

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
  [O] [exif] The UIKit raw value of `leftMirrored` is 6 (U1, `orientation_raw_values`); the Exif
  enumeration uses different values.
- D11. `withHorizontallyFlippedOrientation()` returns an image whose orientation is the mirrored
  version of the original's (`left` gives `leftMirrored`), leaving
  `flipsForRightToLeftLayoutDirection` as it was. [flip]

Rendering mode and tint
- D12. The default mode is `automatic`: the context in which the image is used decides.
  `alwaysOriginal` draws the image's colors; `alwaysTemplate` ignores them. [mode] [M]
- D13. Of a template image only the opacity counts; a view paints its tint color through it. [tmpl]
- D14. `withRenderingMode(_:)` returns an image with the mode. [mode] For the existing mode the simulator returns the same object
  (`rendering_mode_copies`, U26).
- D15. `withTintColor(_:)` gives, for a bitmap image, what comes of painting the tint color and then
  the image over it in the mode `destinationIn`: the color, with the image's alpha. The rendering
  mode stays the original's; the second form sets it. [tint] The simulator preserves the backing
  CGImage and applies the tint when drawing (U28–U32, U53), including in template mode.

Resizable images
- D16. `resizableImage(withCapInsets:)` returns a new image with the insets and leaves the original
  as it was; it also replaces insets set before. [cap]
- D17. The insets cut the image into at most nine parts. Corners keep their size, edges grow along
  one axis, the center along both. [I] [capget]
- D18. `tile` repeats the inner part, `stretch` scales it. [Z] The form without a mode tiles, except
  that a resizable part one pixel wide or high is stretched. The explicit tile probe at scale 2
  instead samples a neighboring color (U37); the cap-placement rule needs further observation. Zero insets tile the whole image in tile mode. [cap] Explicit stretch mode stretches it (U36).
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
  and more than 1 counts as 1. [at] [in] The simulator replaces the context alpha and blend mode
  for these calls and restores them afterward (U16–U17).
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

## Oracle answers

The U numbers retain the original questions' numbering. Each basename below refers to the
corresponding public JSON golden. The observations apply to the inputs of those probes.

Types and raw values
- U1. `orientation_raw_values`: up, down, left, right, upMirrored, downMirrored,
  leftMirrored, rightMirrored are 0 through 7. `rendering_raw_values`: automatic,
  alwaysOriginal, alwaysTemplate are 0 through 2. `resizing_raw_values`: tile and
  stretch are 0 and 1. Each initializer accepts the tested out-of-domain raw values
  (-1, one past the last, 100), returning that value.

Making an image
- U2. `cgimage_default` and `cgimage_scaled`: original CGImage identity is retained;
  the stored dimensions are 40×24, the default size is 40×24 at scale 1 and up,
  and the left-oriented scale-2 size is 12×20. Both have zero alignment and cap
  insets, automatic rendering, tile resizing and RTL false.
- U3. `size_40_24` and `size_7_5`: exact division by scale 1, 2 or 3,
  including fractional sizes, swapping axes for right orientation.
- U4. `cg_scale_zero`, `cg_scale_fraction`, `cg_scale_negative`,
  `cg_scale_nan`, `cg_scale_infinite` and the corresponding `data_scale_*`
  goldens: zero and -2 give scale 1, 0.5 gives size 80×48, NaN gives NaN
  size components and infinity gives zero size. All yield an image.
  `data_scale_positive` gives 20×12 at scale 2.
- U5. `decode_png_rgba`, `decode_png_rgb`, `decode_png_l`, `decode_png_p`,
  `decode_jpeg_rgb`, `decode_jpeg_l`: all yield default attributes for 40×24.
  Their CGImage formats match ImageIO for identical bytes. All are 8 bits per
  component. RGBA is 32 bits/pixel, alpha and bitmap info 1; RGB PNG and JPEG
  are 32 bits/pixel, alpha and bitmap info 5; all three use sRGB. Gray PNG/JPEG
  are 8 bits/pixel, alpha and bitmap info 0, generic gray gamma 2.2.
  Palette PNG is 8 bits/pixel, alpha and bitmap info 0, model 5, unnamed space.
  The interior samples retain the source quadrant colors and RGBA alpha.
- U6. `density_png`, `density_jpeg`: 144 dpi does not alter scale 1.
- U7. `jpeg_exif_0` through `jpeg_exif_9`: UIKit raw orientations in that order
  are 0,0,4,1,5,6,3,7,2,0. Stored pixels remain 40×24, and drawing and size
  follow the orientation. `png_exif` honors orientation 6 as UIKit right (3).
- U8. `invalid_data_empty`, `invalid_data_junk`, `invalid_data_signature`:
  nil. `invalid_data_cut_png`, `invalid_data_cut_jpeg`, `invalid_data_trailing`:
  40×24 images with CGImage. The cut PNG samples are transparent, cut JPEG
  shows the top quadrants and opaque gray bottom quadrants, trailing bytes
  leave the PNG samples intact.
- U9. `empty_attributes` and `empty_draw`: size zero, scale 1, default
  remaining attributes, nil CGImage and both encoders nil; draw leaves the sample clear.
- U10. `plain_bitmap`, `plain_data`, `plain_renderer`: images nil, duration 0,
  symbol/HDR/RTL false and no baseline offset.

Orientation
- U11. `orientation_draw_at`: all eight quadrant permutations agree with D9,
  including clear samples past both axes.
- U12. `orientation_draw_in_double`, `orientation_draw_in_skew`: the same
  permutations under both enlargements; the target rectangle sets the displayed axes.
- U13–U14. `flip_orientation`: raw orientation mapping is 4,5,6,7,0,1,2,3.
  Twice restores the original orientation; CGImage identity stays fixed.
  D11's named-case mapping holds, but D9 and the samples show that left to
  leftMirrored flips the displayed image vertically, despite the method name.

Drawing
- U15. `draw_at_scales`: all six combinations of renderer scales 1–3 and image
  scales 1–2 preserve native point size and origin; exterior samples are clear.
- U16–U17. `drawing_context_at`, `drawing_context_in` and their `_long`
  variants: CTM and clip unchanged, interpolation raw value 1 remains.
  The subsequent fill is identical in all four cases. Short forms draw
  original opaque colors despite context alpha 0.5 and multiply. Long forms
  produce the explicit half-alpha normal blend over the backdrop, with no
  further alpha multiplication.
- U18. `transformed_clip`: translation (64,4), scale 2, rotation π/2 and clip (0,0,24,24):
  the four interior colors are ordered top-left,
  bottom-left, top-right, bottom-right of source; both exterior samples clear.
- U19. `blend_modes_0_5_false`, `blend_modes_0_5_true`,
  `blend_modes_1_false`, `blend_modes_1_true`: every UIKit sample row equals
  its paired CG row for all raw modes 0–27 and both backdrop alphas.
  The outside sample retains the backdrop in every case, including copy and clear.
- U20. `draw_at_blends`: normal, multiply and copy at alpha 0.5 match
  the corresponding rectangle samples in `blend_modes_0_5_true` over opaque
  backdrop, including the unchanged exterior sample.
- U21. `draw_alpha_negative`, `draw_alpha_zero`, `draw_alpha_nan`:
  transparent samples. `draw_alpha_over`: full opacity.
- U22. `draw_rect_zero`, `draw_rect_negative`, `draw_rect_null`,
  `draw_rect_infinite`: sampled pixels remain clear.
- U23. `draw_without_context_at`, `draw_without_context_in`: both return.
- U24. `draw_push_context`: memory samples are bottom-left, bottom-right,
  top-left, top-right relative to the renderer's usual order.
- U25. `draw_pattern`: the 96-pixel square at scale 2 repeats every 48 points
  with right orientation and alpha 0.5. Samples (18,18) and (30,18) differ
  across the context-origin tile's midpoint, consistent with context-origin
  anchoring. Outside the rectangle is clear.

Rendering mode and tint
- U26. `rendering_mode_copies`: all nine mode pairs retain CGImage identity,
  and the UIImage identity is unchanged exactly when mode is unchanged.
- U27. `rendering_mode_drawing`: automatic and original retain colors
  regardless of fill. Untinted template draws black with default fill, or
  the set fill color, with the source alpha in both drawing forms.
- U28. `tint_original_modes`: all three modes retain their mode and draw
  the supplied tint, even template, multiplying source alpha by tint alpha.
- U29. `derived_attributes`: tinted scale-2 right image retains the original
  CGImage object, 40×24 pixels, all insets and mode. Left-oriented tint and
  direct CGImage samples await the added probe below.
- U30. `tint_explicit_modes`: explicit mode is reflected in the row, and
  purple is drawn in all three modes with the source alpha.
- U31. `tint_twice`: opaque blue replaces red; changing rendering mode
  to original retains blue.
- U32. `png_template_tint_caps`: template and purple-tinted images encode
  original source colors, including half alpha, and decode in automatic mode.

Resizable images
- U33. `cap_insets_values`: insets 0,8,-2,30 are read back unchanged.
  Default mode is tile, explicit stretch is stretch, and resetting to zero
  with the default overload yields tile.
- U34. `caps_draw`: all nine sampled cells appear in source order for
  both modes at 72×56 with caps 8.
- U35. `caps_partial_tiles`: tile samples repeat the center cells in order,
  starting at the inner part and cutting the last tile; stretch samples
  span the center colors without repeating.
- U36. `zero_caps_drawing`: both tile overloads with zero insets repeat
  the full image; explicit stretch and ordinary image samples coincide.
- U37. `caps_one_pixel`: samples throughout the inner region are green at
  scale 1 but red at scale 2, despite the nominal one-pixel center being green.
  Solid interior samples cannot distinguish stretching from repetition.
- U38. `small_cap_rectangle`: all four corner samples retain their original
  colors; the exterior is clear. The samples do not locate the seams or distinguish proportional scaling from cutting.
- U39. `caps_transformed`: scale 2, right orientation, raw insets
  (16,24,32,40), size 96×112. Horizontal samples select stored cell 3
  then 0, vertical samples cell 3 then 4. These are the recorded band
  tests. The first horizontal and vertical band transitions predicted by the probe
  are absent from the samples; the exact cap placement rule remains open.
- U40. `caps_native_draw`: both point and rectangle forms at native size
  have the same sampled content. `caps_enlarged_draw`: the two rectangle
  overloads have matching samples for each mode, distinct from plain stretch.
- U41. `png_template_tint_caps`: resizable image encodes native 40×24 pixels
  with original colors and decodes with zero caps.

Encoding
- U42. `png_header`: both RGBA inputs produce 40×24, depth 8, color type 6,
  chunks IHDR,sRGB,eXIf,pHYs,iDOT,IDAT,IDAT,IEND; repeated calls equal.
  `encode_format_gray_eight`, `encode_format_gray_sixteen` and
  `encode_format_wide_sixteen` give the formats in U48. Gray and wide-color
  decoded sample comparisons await the added probes below.
- U43. `encode_orientation_png`: all orientations encode stored 40×24
  dimensions, decode with the original orientation and scale 1, draw the
  expected quadrant order, repeat encoding byte-identically.
- U44. `encode_orientation_jpeg`: stored 40×24 frame, Exif present,
  orientation preserved on decode at scale 1; samples follow orientation
  with JPEG conversion over white.
- U45. `png_scale_density`: pHYs is (2835,2835,1) at scale 1 and
  (5669,5669,1) at scale 2, stored dimensions unchanged.
  `jpeg_quality` and `encode_orientation_jpeg` have JFIF densities
  (0,0,72,0,72) and (0,0,144,0,144) respectively.
- U46. `jpeg_transparency`: fully transparent area becomes white and
  half-transparent blue is composited over white.
- U47. `jpeg_quality`: sizes increase 933,1067,1328 bytes for q=0,0.5,1.
  First component sampling byte is 34 at 0 and 0.5, 17 at 1, with both
  other components 17. -1 equals 0 bytewise, 2 and NaN equal 1.
- U48. `encode_format_mask`, `encode_format_alpha_only`,
  `encode_format_cmyk`, `encode_format_gray_one`, `encode_format_gray_eight`,
  `encode_format_gray_sixteen`, `encode_format_float_gray`,
  `encode_format_wide_sixteen`: all return both formats. PNG depth/color
  type respectively 8/4,8/4,8/2,1/0,8/0,16/0,16/0,16/6. Repeated PNG
  bytes equal for each. The attempted alpha-only context actually produces
  a mask (alphaInfo 0, isMask true); genuine alpha-only encoding stays open.
- U49. `renderer_format`, `renderer_format_gray`, `renderer_format_opaque`,
  `renderer_format_wide`: scale preserved at 1 and 2, opaque true for
  gray and explicit opaque bitmaps, false for RGBA and wide; preferredRange
  raw -1, bounds size zero. Two reads return distinct format objects.

Equality
- U50. `equality_backing`: self, another image using the same CGImage,
  and one from the original's CGImage compare equal and hash equal.
  Another bitmap with identical bytes and CGImage.copy() compare unequal
  with unequal hashes. Two empty images compare and hash equal.
  `equality_data`: two images made from one Data compare unequal, hashes
  unequal, identity unequal.
- U51. `equality_attributes`: differing scale, orientation, mode, tint,
  or alignment compare unequal. Different cap insets or resizing mode
  compare equal, as does twice flipping. All those comparisons have
  equal hashes, including red vs blue tint; same tint twice compares equal.
- U52. `equality_backing`: nil, string and CGImage all compare unequal.

Derived copies
- U53. `derived_attributes`: all eight rows retain the CGImage identity,
  scale, size and RTL flag. Tint retains the existing mode unless explicit;
  flip changes orientation 3 to 7; alignment zero changes alignment only;
  resizable zero changes caps and mode to tile.
- U54. `alignment_insets`: all four insets read back -3,0,3 as given;
  size, other attributes and sampled drawing remain the same.

## Ended the process

No public golden for this area records a process ending.

## Not probed

- U48: encoding a genuine non-mask CGImage with alphaInfo.alphaOnly.
  The direct gray-space CGImage initializer returned nil in the initial
  UIImage oracle run. The optional nil-space CGContext initializer followed
  by makeImage() returned a mask in `encode_format_alpha_only`. The
  gray-space CGContext route also produces a mask, as observed in
  [CoreGraphics/CGImage](../CoreGraphics/CGImage.md), U17 and U19.
  The documented Swift CGImage initializer requires a nonoptional color
  space; the mask initializer specifically creates a mask. These recorded
  attempts exhaust the known construction routes within this area's scope.
  No documented construction of a non-mask alpha-only CGImage is known here.
  The alpha-only encoding result must await such a construction route.

- `withTintColor(_:)` with a dynamic color: when it is resolved (at the call, or at drawing) is open. It
  would take one dynamic color, one image, and drawing under a light and a dark trait collection.
- The colors of samples on an edge or in the transition between two source pixels of an enlarged
  image: they belong to `CoreGraphics/ImageDrawing` and `CoreGraphics/EdgeCoverage`.
- Images from asset catalogs, symbols, files, animations and Core Image: see the known gaps.
- Purging and reloading of image data under memory pressure: no public value shows it.
- HEIC data: a codec with patent royalties (PROMPT.md §2.3a).

## Probe coverage

The 173 public goldens cover the compile references, enum raw-value domains,
CGImage and independent PNG/JPEG inputs, bitmap attributes, orientation,
drawing in renderer and pushed contexts, all 28 blend modes, rendering and
tint, caps and alignment, encoding, renderer format and equality. The
observations above incorporate the revised interior sample points and
alpha-only context attempt. Remaining questions are listed under Not probed.

## Added probes awaiting the oracle

- U35: `caps_partial_tiles` retains the tile cell centers and now samples
  separate stretch cell interiors. The earlier stretch sample at (28,28)
  was blended on both center boundaries.
- U29: `tint_backing_left` compares the attribute rows, backing identity,
  and direct stored CGImage samples before and after tinting a left-oriented
  scale-2 image with cap and alignment insets.
- U37: `caps_one_pixel_interiors` repeats the 17-pixel input with interior
  cap samples and a scale-2 renderer. `caps_narrow_centers` varies scale 2
  and 3 and center widths of one and three pixels. Its caps are now 16
  points wide, with an exterior cap sample at x=185 in the 192-pixel
  destination. The earlier 8-point cap probe returned a blended color at
  x=104 for the scale-3 one-pixel center, so the wider cap and outer
  sample provide more margin beyond that displaced color transition.
- U38: `caps_undersized_cells` uses separate colors for all nine cells,
  with destinations smaller than the caps on both axes. The samples
  distinguish candidate seams away from the color boundaries.
- U39: `caps_scaled_axes` compares the same stored band boundaries at
  scales 1 and 2, unrotated and in both quarter turns. It samples between
  candidate boundaries for caps in points or pixels, on stored or
  displayed axes, and ordinary whole-image stretch.
- U42: the three `png_roundtrip_gray_eight`,
  `png_roundtrip_gray_sixteen` and `png_roundtrip_wide_sixteen` probes
  use four distinct quadrant colors, compare direct CGImage samples before
  and after encoding, and record the decoded size and scale.
- U21/U47: separate positive and negative infinity probes record drawn
  interior samples and JPEG encoding success, endpoint equality, frame
  metadata and decoded colors. Each infinite call is isolated.
