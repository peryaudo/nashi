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

The entries of `api-docs/UIKit.json` with `"area": "UIKit/UIImage"` cover the class's documented
member inventory and the enumerations `UIImage.Orientation`, `UIImage.RenderingMode` and
`UIImage.ResizingMode`, whole.

- On 2026-12-20 the class inventory was completed from [I] and each newly listed member's official
  declaration page (the `url` of its entry). It includes asset catalogs, system symbols, configurations,
  files, Core Image, animations, display preparation and thumbnails, baseline and RTL copies, dynamic
  range, standard system images, and deprecated cap-width APIs. Both asynchronous preparation
  forms are documented on the completion-handler pages and have their own entries and probes.
  The class entry now has `membersTranscribed: true`. The nested `Configuration`, `SymbolConfiguration`
  and `DynamicRange` types and the related top-level `UIImageReader` have type references; their own
  member inventories are outside this item's construction slice. The target declares these
  type references and the class members whose signature types exist. NSCoding, NSSecureCoding
  and the Foundation item-provider protocols have declaration-only witnesses; their required
  member signatures are documented by the protocol entries in `api-docs/Foundation.json`. The
  target judge passes 58 of the 64 additional compile probes. The six that require CIImage or
  ImageResource await those declarations, as listed in the known gaps. UIImageAsset and the
  two UIKit protocols are in "Image assets and identification".
  Oracle request `001797767881306-45606a48` rejected the six alternate initializer spellings on [I]
  as renamed: the uppercase `CGImage` and `CIImage` labels are lowercase, and the two `inBundle`
  overloads use `in:compatibleWith:` and `in:with:`. The inventory keeps the current signatures;
  the rejected probes now reference the renamed initializers directly by their function types.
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
- The additional listed conformances have individual compile probes, including `SendableMetatype`,
  `Copyable` and `Escapable`. Request `001797767881306-45606a48` could not import the
  `JournalingSuggestions` module on the simulator SDK. The conformance entry is removed, and its
  probe records module availability, requiring the conformance only if the module imports.
  `AttachableAsImage` requires Xcode 26.4
  and Swift 6.3, newer than the pinned oracle's Xcode 26.3 and Swift 6.2.4
  (https://developer.apple.com/documentation/testing/attachableasimage, see
  [CoreGraphics/CGImageInventory](../CoreGraphics/CGImageInventory.md), Entries that cannot be probed).
  Its conformance has no compile probe or entry on this oracle.
- A platform for which a page states no version is left out of the entry. The pages of `pngData()`,
  `jpegData(compressionQuality:)`, `Orientation` and `ResizingMode` state only watchOS 2.0. This says
  nothing about iOS; the compile probes show whether they are there.

**Compile probes.** Each entry names its probe in `compileProbe`; the conformances of one type share
`compile_conformances_<Type>`. The overloads of `draw`, `withTintColor` and `resizableImage` are
referenced with the function type written out.
The entries of the members and conformances of `UIImageAsset`, of `accessibilityIdentifier`
(that of `UIView`, area `UIKit/UIView`, among them) and of
`preferredPresentationSizeForItemProvider` name the compile probe of `imageAsset` or of the
protocol's conformance, which references them.

## Documented behavior

Making an image
- D1. An image object is immutable: its attributes are fixed when it is made, and it may be made and
  used on any thread. [I]
- D2. `init(data:)` and `init(data:scale:)` accept data in a format the system supports and answer
  nil when no image can be made from it. [data]
- D3. `init(cgImage:)` and `init(cgImage:scale:orientation:)` are not failable in Swift. [cg]
  Both CGImage initializers and both data initializers are designated, as declared in
  [cg] and [data]. Subclasses can call them as superclass initializers.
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
  one axis, the center along both. [I] [capget] What the simulator does when the
  destination is smaller than the caps is in U38, as far as the samples tell.
- D18. `tile` repeats the inner part, `stretch` scales it. [Z] The form without a mode tiles, except
  that a resizable part one pixel wide or high is stretched. [cap] In the simulator
  zero insets tile the whole image in tile mode and stretch it in explicit stretch mode (U36).
  Which stored pixels fill the center also depends on the scale of the destination context:
  with differing scales even a one-pixel center can show the neighboring band (U37).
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

Files (read 2026-12-22: I/init(contentsoffile:))
- D30. `init?(contentsOfFile:)` takes a path that should carry the file name extension of the
  data's type, and answers nil when the file is not found or no image can be made from it. The image
  may purge its data and read the file again. D4 lets the scale come from the file name.

Preparation and thumbnails (read 2026-12-22: I/preparingfordisplay(),
I/preparefordisplay(completionhandler:), I/preparingthumbnail(of:),
I/preparethumbnail(of:completionhandler:))
- D31. `preparingForDisplay()` decodes and returns a new image for display, or nil when the image
  cannot be decoded (a `CIImage`, for one). `prepareForDisplay(completionHandler:)` does so
  asynchronously and passes the image to the handler; `byPreparingForDisplay()` is its `async` form.
  The page states no thread for this handler.
- D32. `preparingThumbnail(of:)` returns a new image at the given size, or nil when the source has no
  `CGImage` or its data is damaged. `prepareThumbnail(of:completionHandler:)` makes it on a
  background thread and calls the handler on that thread; `byPreparingThumbnail(ofSize:)` is its
  `async` form.

Right-to-left layout (read 2026-12-22: I/imageflippedforrighttoleftlayoutdirection())
- D33. `imageFlippedForRightToLeftLayoutDirection()` returns a new version of the image whose
  `flipsForRightToLeftLayoutDirection` is true. The pixels are not flipped; an image view in a
  right-to-left layout shows it mirrored.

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
  The interior samples retain the source quadrant colors and RGBA alpha. The six
  corresponding `_construction` goldens independently confirm successful decoding,
  size 40×24, scale 1, orientation 0, CGImage presence, stored dimensions and these formats.
- U6. `density_png`, `density_jpeg`: 144 dpi does not alter scale 1.
- U7. `jpeg_exif_0` through `jpeg_exif_9`: UIKit raw orientations in that order
  are 0,0,4,1,5,6,3,7,2,0. Stored pixels remain 40×24, and drawing and size
  follow the orientation. `png_exif` honors orientation 6 as UIKit right (3).
  The ten `jpeg_exif_*_construction` goldens independently confirm those orientations,
  scale 1, stored dimensions 40×24, point size 24×40 for Exif 5 through 8 and
  40×24 otherwise. Each has a CGImage with 8 bits/component, 32 bits/pixel,
  alpha and bitmap info 5, RGB model 1 and sRGB.
- U8. `invalid_data_empty`, `invalid_data_junk`, `invalid_data_signature`:
  nil. `invalid_data_cut_png`, `invalid_data_cut_jpeg`, `invalid_data_trailing`:
  40×24 images with CGImage. The cut PNG samples are transparent, cut JPEG
  shows the top quadrants and opaque gray bottom quadrants, trailing bytes
  leave the PNG samples intact. `invalid_data_cut_png_construction`,
  `invalid_data_cut_jpeg_construction` and `invalid_data_trailing_construction`
  independently record successful decoding, size and stored dimensions 40×24,
  scale 1, orientation 0 and a CGImage with 8 bits/component, 32 bits/pixel,
  alpha and bitmap info 5, RGB model 1 and sRGB.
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
  transparent samples. `draw_alpha_negative_infinity` also yields clear samples.
  `draw_alpha_over` and `draw_alpha_positive_infinity` yield full opacity.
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
  CGImage object, 40×24 pixels, all insets and mode. `tint_backing_left` confirms
  this for left orientation, scale 2, size 12×20, template mode, stretch mode,
  caps (2,3,4,5) and alignment (1,2,3,4). Both identities (input and original
  backing) are true. Direct CGImage samples before and after tinting are identical,
  including the half-alpha bottom-right quadrant.
- U30. `tint_explicit_modes`: explicit mode is reflected in the row, and
  purple is drawn in all three modes with the source alpha.
- U31. `tint_twice`: opaque blue replaces red; changing rendering mode
  to original retains blue.
- U32. `png_template_tint_caps`: template and purple-tinted images encode
  original source colors, including half alpha, and decode in automatic mode.

Resizable images
- U33. `cap_insets_values`: insets 0,8,-2,30 are read back unchanged.
  Default mode is tile, explicit stretch is stretch, and resetting a tiled
  image to zero with the default overload yields tile.
- U34. `caps_draw`: all nine sampled cells appear in source order for
  both modes at 72×56 with caps 8.
- U35. `caps_partial_tiles`: tile samples repeat the center cells in order,
  starting at the inner part and cutting the last tile; stretch samples
  span the four center colors without repeating. The revised golden samples all
  four stretch cell interiors away from their boundaries.
- U36. `zero_caps_drawing`: both tile overloads with zero insets repeat
  the full image; explicit stretch and ordinary image samples coincide.
- U37. `caps_one_pixel`: for 17×24 stored pixels with red and blue caps
  and a green one-pixel center, a scale-1 renderer samples green throughout
  the inner region of the scale-1 image but red for the scale-2 image.
  `caps_one_pixel_interiors` draws the same scale-2 image, caps 4 points,
  at 56×48 points in two renderer scales: the scale-1 center samples are
  red; at scale 2 the three interior center samples are green, with red
  and blue at the outer cap samples. `caps_narrow_centers` extends this
  observation to a scale-2 renderer, 16-point caps, and source center widths
  of one and three pixels. Images at scale 2 give red/green/green/green/blue;
  images at scale 3 give red/red/red/red/blue. `caps_one_pixel_interiors`
  establishes that, for one image, one set of caps and one destination, the
  band shown in the center changes with the renderer scale. In these probes
  the center band is shown wherever the two scales are equal. A source region
  of the image's size in points times the context scale would fit the samples;
  it is a candidate, not an established rule (see Not probed).
  Uniform center colors do not distinguish stretching from repetition.
- U38. `small_cap_rectangle`: all four corner samples retain their original
  colors and the exterior is clear. `caps_undersized_cells` uses a 192×192
  image with 64-point caps drawn into 96×80. Both modes sample stored cells
  (0,0,0,2) on each of the first three sampled rows (y=8,28,52), and
  (6,6,6,8) on the fourth (y=72), where cell numbers are row-major from 0.
  The change from the leading to the trailing cap therefore lies between
  x=56 and 84 and between y=52 and 72, and no sample shows a center cell.
  This excludes dividing the extent equally between the equal caps (changes
  at x=48 and y=40). Leading caps kept at their full 64 points would fit; the samples
  do not fix the place of the change, nor how the trailing caps are mapped,
  because each cell is a solid color (see Not probed).
- U39. `caps_transformed`: scale 2, right orientation, raw insets
  (16,24,32,40), size 96×112. Horizontal samples select stored cell 3
  then 0, with the change between x=152 and 231 at y=120. Vertical samples
  select cell 3 then 4, with the change between y=120 and 202 at x=152.
  `caps_scaled_axes` uses the same 224×192 bitmap of nine bands at image
  scales 1 and 2, a scale-1
  renderer, and up, right and left orientations. Its central-axis samples
  select these stored cell indices (row-major from 0):

  | Orientation, image scale | Horizontal | Vertical |
  |---|---|---|
  | up, 1 | 3,4,4,5 | 1,4,4,4,7 |
  | up, 2 | 3,3,3,4,4,4 | 1,1,4,4,4,4 |
  | right, 1 | 7,7,4,4,1 | 3,4,4,5 |
  | right, 2 | 3,3,3,3,3,3,0,0,0 | 3,3,3,3,3,3,4,4,4,4,4 |
  | left, 1 | 1,4,4,7,7 | 5,4,4,4,3 |
  | left, 2 | 0,0,3,3,3,3 | 4,4,4,3,3,3,3 |

  For the unrotated scale-2 image no sample, up to x=236 and y=256, shows the
  last stored band. The candidate of U37, here the first 112×96 of the 224×192
  stored pixels, would fit; these samples alone do not establish it.

  For the quarter turns, the adjacent samples of different colors bracket
  the following changes at the indicated destination coordinates. The
  horizontal samples are at y=136 and the vertical samples at x=128.

  | Orientation, image scale | Horizontal x intervals (cells) | Vertical y intervals (cells) |
  |---|---|---|
  | right, 1 | 72–149 (7→4), 218–240 (4→1) | 24–116 (3→4), 180–232 (4→5) |
  | right, 2 | 149–192 (3→0) | 160–181 (3→4) |
  | left, 1 | 16–37 (1→4), 106–181 (4→7) | 40–88 (5→4), 218–248 (4→3) |
  | left, 2 | 21–106 (0→3) | 88–156 (4→3) |

  At scale 1, applying the insets directly to the displayed edges for
  left orientation would put the last horizontal change at x=192,
  whereas cell 7 is already sampled at x=181. This excludes that
  displayed-edge rule. At scale 2, rotating the unrotated candidate source
  region and stretching its width over the destination height gives a
  right-oriented vertical transition at y=128, 88 or 75 for the tested
  inset assignments, or y≈117 without caps. The measured interval
  y=160–181 excludes each of those predictions. The source region and
  the assignment of the insets to the stored axes for quarter turns
  remain open (see Not probed).
  Those predictions cut the stored half-size region 112×96. Insets that are not turned with the
  image, on a region of 96 stored columns and 112 stored rows (`size`), fit all the intervals
  above, and at image scale 1 a region of 192 columns and 224 rows fits them too (see "Target
  implementation slice").
- U40. `caps_native_draw`: both point and rectangle forms at native size
  have the same sampled content. `caps_enlarged_draw`: the two rectangle
  overloads have matching samples for each mode, distinct from plain stretch.
- U41. `png_template_tint_caps`: resizable image encodes native 40×24 pixels
  with original colors and decodes with zero caps.

Encoding
- U42. `png_header`: both RGBA inputs produce 40×24, depth 8, color type 6,
  chunks IHDR,sRGB,eXIf,pHYs,iDOT,IDAT,IDAT,IEND; repeated calls equal.
  `encode_format_gray_eight`, `encode_format_gray_sixteen` and
  `encode_format_wide_sixteen` give the formats in U48. The three round trips `png_roundtrip_gray_eight`,
  `png_roundtrip_gray_sixteen`, and `png_roundtrip_wide_sixteen` all decode
  a 40×24 CGImage at scale 1, size 40×24, from the scale-2 source of size
  20×12. Decoded bits per component and pixel are respectively (8,8),
  (16,16), and (16,64). In each case all four direct CGImage quadrant
  samples match the source exactly in the 8-bit sRGB sampling context,
  including the wide-color half-alpha quadrant.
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
  `jpeg_quality_negative_infinity` succeeds and matches quality 0 bytewise;
  `jpeg_quality_positive_infinity` succeeds and matches quality 1. Their
  frame sampling, JFIF density and decoded quadrant samples match the
  corresponding endpoint records of `jpeg_quality`.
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
  resizable zero changes the caps and keeps the stretch mode of the source,
  with either overload. The target keeps the source's mode when tiling is asked
  with zero insets, and takes the requested mode otherwise.
- U54. `alignment_insets`: all four insets read back -3,0,3 as given;
  size, other attributes and sampled drawing remain the same.

## Target implementation slice

The M6 target slice covers CGImage and PNG/JPEG construction, point size, scale, orientation,
and backing identity. U1–U4 and U10 establish the default attributes and the normalization of
nonpositive scales (NaN and positive infinity retain their values). U7 establishes the mapping
from Exif to UIKit orientation. The data initializer uses ImageIO's decoder, including its current
format support and limitations. For truncated JPEG input it additionally accepts the EOF-related
scan warning, as in U8. Rendering mode copies, mirrored orientation and alignment insets preserve
the backing (U13–U14, U26, U53–U54). The image renderer format uses the backing alpha format and
scale (U49). `withTintColor` keeps the backing and records the tint, which image views draw
([UIImageView](UIImageView.md) Q28). `animatedImage(with:duration:)` keeps its frames
([UIImageView](UIImageView.md) Q37).

Encoding goes through ImageIO's writer. It writes one-bit gray at one bit, other gray at 8 or 16
bits, 32-bit float gray as 16 bits, 16-bit Display P3 at 16 bits with `cICP`, and a mask as gray
with alpha (U48); a PNG says 72 pixels per inch per unit of scale (U45), a JPEG the same number in
JFIF (U45, U47), and both say the orientation in Exif (U43, U44). The JPEG tables and chroma
sampling of a quality are ImageIO's
([ImageDestination](../ImageIO/ImageDestination.md), "JPEG quality"). Where no golden decides, the target clips float gray to 0...1 (NaN is 0), takes the
mask's samples as ImageIO's writer does (the sample is the coverage of black,
[ImageDestination](../ImageIO/ImageDestination.md) U36), writes no density for a scale that is not
finite, and leaves the orientation out for `up`. The chunk lists differ and a CMYK PNG traps (see
the known gaps).

Drawing puts the stored pixels through the orientation of D9 into the destination, under the
call's blend mode and alpha (U16, U17, U21). A tinted image draws the tint through its alpha
(U28–U31); an untinted `alwaysTemplate` image draws the context's fill color (U27). An empty,
negative or non-finite rectangle draws nothing (U22), and so does a call without a context (U23).
A pattern is tiled from the user space's origin (U25).

A resizable image with insets is cut along the stored image's axes and then turned: `left` and
`right` insets cut stored columns, `top` and `bottom` stored rows, whatever the orientation. The
region cut starts at the stored origin and is as wide and high as `size`, laid on those axes, so
that a quarter turn has the width on the stored columns and the height on the stored rows; where it
ends past the image, the edge pixel stands there. Where the context has fewer device pixels per
point than the image's scale, the region is taken at the context's pixels per point (the candidate
of U37). The goldens of U34–U41 match the target except one sample of `caps_scaled_axes`, which the
target filters between two bands (known gaps). With zero insets, tile mode tiles the whole stored
image (U36). In a destination too small for both caps the leading cap keeps its size and the
trailing one takes what is left (U38). An inset that is negative or NaN counts as 0, and one
beyond the image as what remains of the side.

Files. `file_png_*`, `file_jpeg_*`: a path whose name states no scale also finds the `@2x` and
`@3x` files beside it, and with all three present gives the `@3x` one on the oracle's screen of scale
3; the chosen file's suffix is the scale. A path without an extension finds PNG files and not JPEG
files. A path that states a scale reads only that file. `file_other_suffixes`: `@1x`, `@4x` and `@2X`
give scales 1, 4 and 2. `file_absent`: a missing file, a directory and the empty path give nil.
`file_damaged_png`, `file_damaged_jpeg`: damaged headers give nil, and so does the cut JPEG, while
the cut PNG gives its 40×24 image. `file_jpeg_exif_orientation`: the Exif orientation is applied.
The target looks for `@3x`, `@2x` and then the plain name, and reads a file with no extension by its
exact path when no PNG file is found. The image keeps what it decoded.

Thumbnails. `thumbnail_*`, `prepare_thumbnail_thread`, `by_preparing_thumbnail`: the stored image is
scaled so that its longer side has the longer side of the requested size times the scale, rounded
up, and the other side follows the source's aspect ratio, rounded down; larger requests enlarge it.
Scale and orientation stay. The bitmap is 8-bit sRGB with `premultipliedLast`. `.zero` and a
negative width give nil; a zero width with a positive height does not. The target also answers nil
for a negative height and non-finite sides, uses `noneSkipLast` for an opaque source, gives the
shorter side at least one pixel, keeps rendering mode, tint and the right-to-left flag, drops cap and
alignment insets, and traps above 16384 pixels on the longer side.

Completions. `prepare_for_display_thread`, `prepare_thumbnail_thread`: the handler runs off the main
thread and can run after the call returns. The target calls it on a global dispatch queue.
`by_preparing_for_display`, `by_preparing_thumbnail`: the `async` forms give the image.

Preparation and right-to-left copies, open where D31 and D33 leave a choice. `preparingForDisplay()`
gives a new image with the source's backing and attributes, nil for an image without a `CGImage`.
The right-to-left copy keeps the backing and every attribute, and later copies keep its flag (D11).
The flag does not take part in equality.

## Images of the app's bundle

State (2026-12-22): from the documentation below and the oracle's `app-launch` recording of
`Tests/NamedImagesApp` (`Tests/NamedImagesApp/recorded-launch.json`, "the recording"), which the
target's launch log matches. No probe covers these members: the probes' host holds no catalog.

Read 2026-12-22, in JSON form, from `https://developer.apple.com/documentation/uikit/uiimage`:
`/init(named:)`, `/init(named:in:compatiblewith:)`, `/init(named:in:with:)` and
`/init(imageliteralresourcename:)`.

Documented: a name is that of an image asset or a file; a `nil` bundle is the app's main bundle;
the answer is `nil` when nothing is found. `init(named:)` takes the variant best suited to the
main screen, `init(named:in:compatibleWith:)` the one best matching the traits (`nil`: the main
screen's), `init(named:in:with:)` the one matching the configuration. The system keeps the images
it found in a cache, which it may purge of unused ones.

Observed, in a light-appearance launch on a screen of scale 3 (the recording's lines are named
here by their labels):

- An image set is found by its name (`named Full`), and also by its name with `.png`
  (`named Full.png`). A folder without a namespace adds nothing to the name (`named Plain`, not
  `named Folder/Plain`); one with a namespace prefixes it, also through a folder without one
  inside it (`named Space/Inner`, `named Space/Leaf`).
- An image set is taken before a PNG file of the same name, also when asked with `.png`
  (`named Shared`, `named Shared.png`).
- A PNG file is found by its name with or without `.png` (`named single`, `named single.png`).
  Its scale is that of its suffix; of several files the 3x one is taken, else the 2x one
  (`named triple`, `named pair`, `named double`). `named triple@2x` gives the 2x file.
- Of a set without the screen's scale, the largest is taken (`named OneTwo`, `named One`).
- The image's scale is the file's. Its rendering mode is `alwaysTemplate` or `alwaysOriginal`
  for that rendering intent, otherwise `automatic` (`named Template`, `named Original`).
- A variant of a set that names no scale gives an image of scale 1, also a PNG, JPEG or template
  one and a set with a dark variant (`Tests/ResourceKindsApp/recorded-launch.json`: `named Single`,
  `named SingleJpeg`, `named SingleTemplate`, `light SingleDark`, `dark SingleDark`).
- A loose `.jpg` file is not found without its suffix (`named photo`, `named scaled`); with it, it
  is, and `name.jpg` also finds `name@2x.jpg`, at scale 2 (same recording: `named photo.jpg`,
  `named scaled.jpg`, `named scaled@2x.jpg`).
- Under a dark trait collection the dark variant is taken, even at a smaller scale than the
  set's other files (`dark Adaptive`, `dark SparseDark`); a set without one gives the any
  variant (`dark Full`). Under light the light variant is taken before the any one
  (`light Lit`, `named Lit`).
- A second lookup gives the same object, as do `init(imageLiteralResourceName:)`,
  `compatibleWith: nil`, `with: nil` and light traits after `init(named:)`. Under dark traits the
  object is another one, also where the file is the same (`dark Full is named`).

Rules of the target that the recording does not decide:

- A name part that is empty, `.` or `..`, or a name holding U+0000, finds nothing. Names are
  matched with their case.
- A file without a suffix has scale 1; `name@1x.png` is tried after `name.png`.
- A loose file is looked up as `Bundle.path(forResource:ofType:)` looks
  (`docs/spec/Foundation/Bundle.md`), so also in the language directories. The scale suffixes are
  tried one after another, each in all of those directories. Not probed: localized image files.
- A `.jpeg` file is found like a `.jpg` one, only when the name states its suffix.
- `name` and `name.png` are cached apart, so they give two objects. The target never purges.
- `init(named:in:with:)` with a configuration, and these initializers on a subclass of
  `UIImage`, stop with `nashiUnimplemented`.

The initializers delegate to the initializer of an internal protocol: only there can a Swift
initializer answer with an existing instance.

Appearance (documented by [Supporting Dark
Mode](https://developer.apple.com/documentation/uikit/supporting-dark-mode-in-your-interface), not recorded): a catalog
image resolves for the appearance in effect. In the target a lookup without a style in its traits takes the device's,
and an image of a set whose dark and light files differ is shown by an image view in the view's style, and drawn in the
style of `UITraitCollection.current`; copies such as `withRenderingMode(_:)` keep this. Not probed: whether an image
looked up with explicit traits also follows the view that shows it (it does in the target), and what `cgImage` and
`size` give after a change (in the target those of the image as looked up).

## Ended the process

No public golden for this area records a process ending. `init(imageLiteralResourceName:)` for a
name that finds no image stops the process in the target, having no other answer to give; the
simulator's behavior is not observed.

## Image assets and identification

Own-words summaries of the pages, read 2026-12-26, with what the public probes record.

- https://developer.apple.com/documentation/uikit/uiimage/imageasset: an image loaded from an
  asset catalog has an asset that gives its other variants; the page says an image not created
  from one answers `nil`. The simulator contradicts this: `UIImage()`, CGImage, data, file,
  loose-file and symbol images and their rendering mode and tint copies all have an asset
  (`image_asset_sources`). An image registered in an asset answers that asset, also after it
  is unregistered (`asset_register`, `asset_unregister`).
- https://developer.apple.com/documentation/uikit/uiimageasset and its member pages: images are
  registered under, retrieved by and removed by trait collections or configurations; a second
  registration for equal traits replaces the first. Recorded for registrations by appearance
  alone: an empty asset answers no object; a light registration answers light, unspecified and
  scale-only traits and not dark ones; with both, dark traits (with or without a scale) answer
  the dark image. The answer is another object than the registered image, of its size, whose
  `imageAsset` is the asset. Removing an appearance leaves the other. The page types
  `image(with:)` as `UIImage`; since the simulator answers `nil`, the target declares
  `UIImage!`.
- The target traps for registration or removal under other traits or a configuration, for a
  retrieval by configuration, for light traits where only dark is registered, for a retrieval
  by unspecified traits in dark appearance, for coding, and
  for every use of the asset an image has unasked. An image view showing an image, registered
  or retrieved, whose asset holds both appearances has the layer contents and the intrinsic
  size of the variant of its own style, while `image` stays the assigned one
  (`image_view_asset_appearance`). Drawing such an image follows the current appearance (not
  probed).
- https://developer.apple.com/documentation/uikit/uiaccessibilityidentification: a settable
  string that identifies an element. Unwritten it is `nil` on images of every source
  (`identifier_unwritten_images`) and on views, image views and labels
  (`identifier_unwritten_views`). No copy that is a new object takes it, and the same object
  answers it (`identifier_copies`). Images of one CGImage with different identifiers are equal
  and hash alike. An image view does not take its image's (`identifier_image_view`). The
  identifier is in no accessibility tree of the target.
- https://developer.apple.com/documentation/uikit/uiitemproviderpresentationsizeproviding: the
  size an image presents is its `size`, in points and turned, `(0, 0)` for `UIImage()`
  (`presentation_size`).
- A symbol has no thumbnail: `preparingThumbnail(of:)` answers `nil` (`identifier_copies`).
- A copy made resizable is unequal to its source when asked from the copy (`identifier_copies`),
  while the source is equal to it (U51). The target takes the rule to be that a resizable
  image equals only resizable ones; an identifier changes neither direction
  (`identifier_copies`).

## Not probed

- `accessibilityIdentifier` and `imageAsset` of the images of an asset catalog and their
  copies: the probes' host holds no catalog. Loose files stand in for named images.
- Whether writing a view's `accessibilityIdentifier` changes its accessibility element status or
  the tree.
- `UIImageAsset`: registering, retrieving and removing by `UIImage.Configuration` or by traits
  other than the appearance; light traits where only dark is registered; unspecified traits in
  dark appearance; whether two retrievals give one object; the asset an image has unasked
  (retrieval, registration into it, whether its copies share it); drawing an image of an asset
  that holds both appearances.
- Images of the app's bundle, beyond the recording's inputs: whether `Full` and `Full.png` give one
  object; a set asked with `.jpg`; `name@1x.png`; `init(imageLiteralResourceName:)`
  with a missing name (one launch ending there); `init(named:)` in an app launched in dark
  appearance; a bundle other than the main one; a PNG file in a folder of the bundle; files with
  `~iphone` names; a set with only dark variants looked up in light; a set whose largest scale is
  absent for one appearance but not for another; a JPEG with an Exif orientation in a set.
- Drawing, further inputs. The target's choices are in "Target implementation slice".
  - The device pixels per point of a resizable image are taken from the current transformation
    matrix. A context whose user transform scales, against one whose own scale differs, would
    tell that apart from the renderer's scale.
  - A destination with more device pixels per point than a capped image's scale takes the whole
    image. It would take a capped image of scale 1 drawn at renderer scales 2 and 3.
  - Negative, NaN and infinite cap insets drawn: one image drawn with each.
  - An untinted template image drawn as a pattern, a template drawn with a translucent or
    pattern fill, and an animated image drawn: one probe each.
  - `drawAsPattern(in:)` of an empty, negative or infinite rectangle: the target draws nothing.

- `init(cgImage:scale:orientation:)` with an unrecognized orientation raw value: the raw-value
  initializer accepts such values (U1), but constructing an image with one and reading its size
  and orientation is not recorded. The target retains the supplied orientation and uses unswapped
  dimensions for an unrecognized value.
- `resizableImage(withCapInsets:)`: the probes of U33–U41 stand as they are and this area adds no
  further one. The rule of "Target implementation slice" fits their intervals, which do not
  establish it; the inputs named are what would.
  - The source region where image scale and context scale differ (U37, U39): image and renderer
    scales 1, 2 and 3 in all pairs, an image of many narrow numbered bands on both axes, and one
    asymmetric inset varied at a time.
  - The caps of turned images: `down` and the four mirrored orientations were not drawn with caps,
    and `left` and `right` only in stretch mode. It would take the same band image in every
    orientation, in both modes, with one nonzero inset at a time.
  - How a stretched part is filtered: samples every destination pixel across one band boundary of
    a stretched center, at image scales 1 and 2.
  - Placement of the caps in an undersized destination: the exact change between leading and
    trailing caps, whether the trailing cap is clipped or scaled (U38), and unequal, scaled or
    rotated caps. It would take caps with stripes of distinct colors in the 96×80 destination.
- Files, further inputs (D30): an image loaded from a file and read again after the file changes;
  `n.png` with only `n.png` and `n@2x.png` on a screen of another scale, or with `n@1x.png` or `n@4x.png`
  beside it, which settles the search order and the suffixes searched; a suffix `@5x`; a file
  without an extension; a damaged variant beside a good plain file.
- Preparation (D31), no probe: object identity, `cgImage` identity, `renderingMode`, the
  `capInsets` of a resizable source, `cgImage` format and samples of the prepared image of a
  turned, scaled PNG and JPEG image, and nil or not for `UIImage()`. It would take those two images
  and an empty one. `by_preparing_for_display` records only nil or not, size, scale and orientation.
- Thumbnails (D32), further inputs: a negative height in a public probe, a source taller than wide,
  a mirrored orientation, sides whose ratio leaves less than one pixel, an opaque, translucent,
  gray, wide-color, tinted or animated source, cap insets, and more than 16384 pixels.
- Right-to-left (D33), no probe: object identity with the source and on a second application, the
  flag, also after `withRenderingMode(_:)` and `withHorizontallyFlippedOrientation()`,
  `isEqual(_:)` of the copy and its source, `cgImage` identity, orientation and samples of
  `draw(at:)`. It would take one bitmap image and its copy.
- Encoding, further inputs: the decoded samples of the PNG and JPEG data of a mask, an alpha-only
  image, a float gray image with values below 0, above 1 and NaN, and CMYK images over several
  colors; the depth and color type for 2- and 4-bit gray, indexed images, gray with alpha and a
  `decode` array; `pHYs` and the JFIF density at scales that are not whole, and the Exif orientation
  and resolution tags; `pngData()` of a masked image and of a half-float image with extended range.
  Also unrecorded are the lengths of the PNG chunks and the bytes of `iDOT`, `iCCP` and `eXIf`,
  which would take each chunk's body for gray, mask, alpha-only, wide and RGBA images of two sizes,
  and the JPEG `DQT` tables, which would take qualities 0, 0.1, 0.25, 0.5, 0.75, 0.9 and 1.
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
- Runtime behavior of images from asset catalogs, symbols, animations and Core Image: see the
  known gaps. The compile probes reference these APIs without loading assets or creating images.
- Purging and reloading of image data under memory pressure: no public value shows it.
- HEIC data: a codec with patent royalties (PROMPT.md §2.3a).

## Probe coverage

The 268 public goldens cover the compile references, enum raw-value domains,
CGImage and independent PNG/JPEG inputs, bitmap attributes, orientation,
drawing in renderer and pushed contexts, all 28 blend modes, rendering and
tint, caps and alignment, encoding, renderer format and equality. The
observations above incorporate the revised interior sample points and
alpha-only context attempt. Remaining questions are listed under Not probed.

Construction-only companions (suffix `_construction`) of the six `decode_*` probes,
the ten `jpeg_exif_*` probes, and the three truncated or trailing-data probes of U8
use the same encoded inputs. They record successful initialization, point size, scale,
orientation, CGImage presence, stored dimensions and format without drawing. The
oracle answers are incorporated in U5, U7 and U8. The existing drawing probes retain
their records.

The holdout set in `conformance/holdout/` for this area also covers the
CGImage and data initializers, orientation, point and rectangle drawing,
blend modes, rendering mode and tint, resizable images, PNG and JPEG
encoding, equality, alignment insets and horizontal flipping. These behaviors
are represented in the public set as well.

Files, thumbnails and completions. The `file_*` probes write PNG and JPEG files
`n.png`, `n@2x.png`, `n@3x.png` (and `.jpg`) of 10×8, 24×16 and 36×24 pixels, alone and all three
together, and load each of the three names with and without the extension. Others load names with
`@1x`, `@4x` and `@2X`, a missing file, a directory, the empty path, a cut and a header-damaged
PNG and JPEG, and a JPEG with Exif orientation 6. The `thumbnail_*` probes take a 40×24 bitmap of
scale 1 and 2, up and right-oriented, at a larger, a smaller, a fractional and the equal size, and
`.zero`, a zero width and a negative width each in its own probe. The `prepare_*_thread` probes
record the thread of a completion handler called from the main thread and whether it can run after
the call returns; the `by_preparing_*` probes record the `async` results.

The holdout set also covers, with other inputs, file names and scale for PNG and JPEG, damaged
JPEG data, thumbnails of a smaller and of a negative size, and the thumbnail completion handler.
