<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIImage

`UIKit/UIImage` covers images made at run time from a `CGImage` or from PNG and JPEG data. The
members and conformances below are named on
https://developer.apple.com/documentation/uikit/uiimage (read 2026-12-19 and 2026-12-20).
The class inventory now has oracle goldens for these compile probes. Their runtime behavior
remains outside the M6 construction slice.

- Asset catalogs: `init(resource:)` and `imageAsset`. The by-name initializers find image sets
  and PNG files (memo, "Images of the app's bundle"). Still missing: symbol sets, other idioms,
  gamuts and appearances, vector and single-scale images; `init(named:in:with:)` with a
  configuration and lookups on a subclass trap. The target's lookup without traits is always
  light, and a `UIImageView` under a dark style keeps the image it was given.
- System symbols: `init(systemName:)`, `init(systemName:compatibleWith:)`,
  `init(systemName:withConfiguration:)`, `init(systemName:variableValue:configuration:)`,
  `init(named:in:variableValue:configuration:)`, `applyingSymbolConfiguration(_:)`,
  `symbolConfiguration`, `UIImage.SymbolConfiguration`, and the standard images `add`, `remove`,
  `actions`, `checkmark` and `strokedCheckmark`. The glyphs are Apple's assets and cannot be in the
  repository (PROMPT.md §2.1 item 8).
- Configurations and traits: `configuration`, `withConfiguration(_:)`, `UIImage.Configuration`,
  `traitCollection`.
- Core Image: `init(ciImage:)`, `init(ciImage:scale:orientation:)`, `ciImage`.
- Animations: `animatedImageNamed(_:duration:)`,
  `animatedResizableImageNamed(_:capInsets:duration:)`,
  `animatedResizableImageNamed(_:capInsets:resizingMode:duration:)`.
- Image readers: `UIImageReader`.
- Baseline: `withBaselineOffset(fromBottom:)`, `imageWithoutBaseline()`.
- Dynamic range: `imageRestrictedToStandardDynamicRange()`, `UIImage.DynamicRange`, and `heicData()`, whose
  codec falls under PROMPT.md §2.3a.
- Deprecated: `stretchableImage(withLeftCapWidth:topCapHeight:)`, `leftCapWidth`, `topCapHeight`.
- Renamed spellings listed under "Initializers": `init(CGImage:)`, `init(CGImage:scale:orientation:)`,
  `init(CIImage:)`, `init(CIImage:scale:orientation:)` (two pages each),
  `init(named:inBundle:compatibleWithTraitCollection:)`, `init(named:inBundle:withConfiguration:)`.
- Archives and item providers: `init(coder:)` and the conformances `NSCoding`, `NSSecureCoding`,
  `NSItemProviderReading`, `NSItemProviderWriting`, `UIItemProviderPresentationSizeProviding`.
- Other conformances: `UIAccessibilityIdentification`,
  `SendableMetatype`, `Copyable`, `Escapable`.

`AttachableAsImage` is listed by Apple, but its Testing protocol requires Swift 6.3 and Xcode 26.4
(https://developer.apple.com/documentation/testing/attachableasimage). The oracle is pinned to
Xcode 26.3 and Swift 6.2.4, so it cannot verify this conformance. The class inventory omits this
conformance until the oracle supports it, as for CGImage in `docs/spec/CoreGraphics/CGImageInventory.md`.

The newly listed `UIImage.Configuration`, `UIImage.SymbolConfiguration`, `UIImage.DynamicRange`
and `UIImageReader` have type compile probes. Their own member inventories remain open.
The two asynchronous preparation forms are also transcribed and probed. Oracle request
`001797767881306-45606a48` rejected all six alternate initializer spellings as renamed. Their entries
were removed and their probes repaired to reference the current initializer signatures directly.

These nine public compile probes remain failing because their signature types or protocols are
missing. They remain unskipped and unedited.

- `compile_UIImage_ciImage` — CoreImage's CIImage.
- `compile_UIImage_init_ciImage` — CoreImage's CIImage.
- `compile_UIImage_init_ciImage_scale_orientation` — CoreImage's CIImage.
- `compile_UIImage_init_CIImage_legacy` — CoreImage's CIImage.
- `compile_UIImage_init_CIImage_scale_orientation_legacy` — CoreImage's CIImage.
- `compile_UIImage_init_resource` — DeveloperToolsSupport's ImageResource.
- `compile_UIImage_imageAsset` — UIKit's UIImageAsset.
- `compile_UIImage_conforms_UIItemProviderPresentationSizeProviding` — UIKit's presentation-size protocol.
- `compile_UIImage_conforms_UIAccessibilityIdentification` — UIKit's accessibility identification protocol.

The Foundation reading, writing and coding protocols are available, and UIImage declares their
required witnesses. `compile_UIImage_conforms_JournalingSuggestionAsset` passes by recording the
absence of the JournalingSuggestions module, also observed in oracle request
`001797767881306-45606a48`. The conformance has no current inventory entry.

`UIEdgeInsets` (https://developer.apple.com/documentation/uikit/uiedgeinsets), the type of `capInsets` and
`alignmentRectInsets`, is owned by `UIKit/UIScrollView`, which transcribes and declares it.

## M6 target slice

The target implements the construction, attribute, resizing, tint copy and drawing APIs. Encoding
is partial. The public probes below are unedited and unskipped. The target judge
(`make conform FILTER=UIKit/UIImage`) reported `public 264/292 PASS (18 FAIL, 10 TRAP)`. IDs are
relative to `UIKit/UIImage/`. Besides the nine compile probes above, these remain.

### One sample of a stretched part is between two source pixels

`caps_scaled_axes`, record `vertical_3_2.0`, seventh sample (128, 181) of a `right` image of
scale 2: the oracle records red 0.427451, the pure color of the next band; the target gives
0.415686, a blend of the two bands. The target's band boundary lies at y=180, inside the oracle's
interval 160–181, and its filter of an enlarged image reaches 1.5 pixels past it. The goldens do
not say how a stretched part is filtered. Every other sample of the probe matches.

### A PNG cut inside its data draws opaque

`invalid_data_cut_png`: the oracle records a 40×24 image whose drawing leaves all six samples
transparent. The target gives the same attributes and draws the four quadrants opaque: its
decoder recovers the rows from the first half of this file. The goldens do not say which part of
a cut file the simulator keeps when drawing, and the decoder belongs to `ImageIO/ImageSource`
(its U32).

### Fails to build: cannot convert value of type `CGBitmapInfo` to expected argument type `UInt32`

- `encode_format_alpha_only` — also `nil` for the color space, both of `CGContext.init`.

### Traps in `UIImage.pngData()`

- `encode_format_cmyk`
- `encode_format_float_gray`
- `encode_format_gray_one`
- `encode_format_gray_sixteen`
- `encode_format_mask`
- `encode_format_wide_sixteen`
- `encode_orientation_png`
- `png_roundtrip_gray_sixteen`
- `png_roundtrip_wide_sixteen`

### Traps in `UIImage.jpegData(compressionQuality:)`

- `encode_orientation_jpeg`

### Encoded data differs

- `png_header`, `encode_format_gray_eight`: the oracle's files have the chunks IHDR, sRGB, eXIf,
  pHYs, iDOT, IDAT (and more IDAT), IEND; the target's have four chunks.
- `png_scale_density`: the oracle records a pHYs of three values, the target writes none.
- `jpeg_quality`, `jpeg_quality_negative_infinity`, `jpeg_quality_positive_infinity`: the oracle's
  data has an Exif segment and a JFIF density of 72, and 933 bytes at quality 0; the target's has
  no Exif, density 1, 663 bytes at quality 0, and other decoded samples.

### Files, thumbnails and right-to-left copies

What the goldens record of `init(contentsOfFile:)`, the thumbnail methods and the completions is in
"Target implementation slice" of the memo, with the target's choices for the rest; the inputs that
would settle them are in "Not probed". Two parts have no probe, because the item's goal does not name
them:

- `preparingForDisplay()`: object and `cgImage` identity, `renderingMode`, `capInsets`, format and
  samples for PNG and JPEG images, and the answer for `UIImage()`. Open, not verified against the
  oracle.
- `imageFlippedForRightToLeftLayoutDirection()`: identity, the flag and its copies, equality,
  `cgImage`, orientation and drawing. Open, not verified against the oracle.

Open, not verified against the oracle, since the item's probes are all used:

- Files: the order in which variants are searched when the screen's scale is not among them, and
  suffixes other than `@2x` and `@3x` as variants of a plain name.
- Thumbnails: a negative height, sides whose ratio leaves less than one pixel, sources that are
  opaque, translucent, gray, tinted or mirrored, and what becomes of cap and alignment insets.

Besides those:

- A thumbnail of a wide-color image is made in sRGB, and one of more than 16384 pixels on an axis,
  or of an animated image, traps.
- The target has no right-to-left layout: `UIImageView` does not mirror a flagged image.

### Drawing without a golden

These trap or are undefined by the goldens; none has a public probe.

- `draw(at:)`, `draw(in:)` and `drawAsPattern(in:)` of an animated image trap.
- `drawAsPattern(in:)` of a template image without a tint traps.
- A part of a resizable image reduced to less than two destination pixels, in an image that may be
  interpolated, traps in `CGContext.draw(_:in:byTiling:)`.

- Open, not established by the goldens: how a resizable image is cut where image and context
  scale differ, when `down` or mirrored, how it tiles when turned, how its stretched parts are
  filtered, and where the destination is smaller than its caps. The memo's "Not probed" names the
  inputs.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage.swift`:186: Open, not verified against the oracle: UIImage(data:) and UIImage(data:scale:) with GIF or WebP data, still or animated: size, images, duration, the pixels of cgImage, and imageOrientation for a WebP with an Exif orientation. The target returns the first composed frame as a still image with orientation up.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/ImageDrawing.swift`:644: UIImage.draw(in:) of a resizable image with a part drawn smaller than its source in a context whose interpolationQuality is .none: which source pixels are sampled.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage+Drawing.swift`:11: UIImage.drawAsPattern(in:) of an image made with resizableImage(withCapInsets:resizingMode:): whether caps and resizing mode affect the pattern.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage.swift`:80: flipsForRightToLeftLayoutDirection of UIImage.animatedImage(with:duration:) when the first frame is a right-to-left flipping copy.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage+Named.swift`:82: `UIImage(named:in:compatibleWith:)` with traits that set a `displayScale` other than the screen's: the target ignores the scale and takes the largest present; the simulator's choice is not observed.
