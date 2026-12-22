<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIImage

`UIKit/UIImage` covers images made at run time from a `CGImage` or from PNG and JPEG data. The
members and conformances below are named on
https://developer.apple.com/documentation/uikit/uiimage (read 2026-12-19 and 2026-12-20).
The class inventory now has oracle goldens for these compile probes. Their runtime behavior
remains outside the M6 construction slice.

- Asset catalogs: `init(named:)`, `init(named:in:compatibleWith:)`, `init(named:in:with:)`,
  `init(imageLiteralResourceName:)`, `init(resource:)`, `imageAsset`. They need a compiled catalog in the
  app bundle.
- System symbols: `init(systemName:)`, `init(systemName:compatibleWith:)`,
  `init(systemName:withConfiguration:)`, `init(systemName:variableValue:configuration:)`,
  `init(named:in:variableValue:configuration:)`, `applyingSymbolConfiguration(_:)`,
  `symbolConfiguration`, `UIImage.SymbolConfiguration`, and the standard images `add`, `remove`,
  `actions`, `checkmark` and `strokedCheckmark`. The glyphs are Apple's assets and cannot be in the
  repository (PROMPT.md §2.1 item 8).
- Configurations and traits: `configuration`, `withConfiguration(_:)`, `UIImage.Configuration`,
  `traitCollection`.
- Files: `init(contentsOfFile:)`.
- Core Image: `init(ciImage:)`, `init(ciImage:scale:orientation:)`, `ciImage`.
- Animations: `animatedImageNamed(_:duration:)`,
  `animatedResizableImageNamed(_:capInsets:duration:)`,
  `animatedResizableImageNamed(_:capInsets:resizingMode:duration:)`.
- Preparation and thumbnails: `preparingForDisplay()`, `prepareForDisplay(completionHandler:)`,
  `preparingThumbnail(of:)`, `prepareThumbnail(of:completionHandler:)`, `UIImageReader`.
- Right-to-left layout: `imageFlippedForRightToLeftLayoutDirection()`.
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

The target implements the construction, attribute, resizing and tint copy APIs. Drawing and
encoding await their later implementations. The remaining public probes below are unedited and
unskipped. The target judge (`make conform FILTER=UIKit/UIImage`) reported
`public 170/268 PASS (21 FAIL, 77 TRAP)`. IDs are relative to `UIKit/UIImage/`.

Each group is the first diagnostic the judge gave for its probes. A probe may need more than
that one member before it passes.

### Fails to build: cannot convert value of type `CGBitmapInfo` to expected argument type `UInt32`

- `encode_format_alpha_only`

### Fails to build: cannot find `CGColorSpaceCreateDeviceCMYK` in scope

- `encode_format_cmyk`

### Fails to build: cannot find `UIGraphicsPushContext` in scope

- `draw_push_context`

### Fails to build: cannot find type `UIAccessibilityIdentification` in scope

- `compile_UIImage_conforms_UIAccessibilityIdentification`

### Fails to build: cannot find type `UIImageAsset` in scope

- `compile_UIImage_imageAsset`

### Fails to build: cannot find type `UIItemProviderPresentationSizeProviding` in scope

- `compile_UIImage_conforms_UIItemProviderPresentationSizeProviding`

### Fails to build: no such module `CoreImage`

- `compile_UIImage_ciImage`
- `compile_UIImage_init_CIImage_legacy`
- `compile_UIImage_init_CIImage_scale_orientation_legacy`
- `compile_UIImage_init_ciImage`
- `compile_UIImage_init_ciImage_scale_orientation`

### Fails to build: no such module `DeveloperToolsSupport`

- `compile_UIImage_init_resource`

### Fails to build: type `CGBlendMode` has no member `multiply`

- `draw_at_blends`
- `drawing_context_at`
- `drawing_context_at_long`
- `drawing_context_in`
- `drawing_context_in_long`

### Fails to build: type `CGColorSpace` has no member `displayP3`

- `encode_format_wide_sixteen`
- `png_roundtrip_wide_sixteen`
- `renderer_format_wide`

### Fails to build: value of type `UIColor` has no member `setFill`

- `rendering_mode_drawing`

### Traps in `CGContext.interpolationQuality`

- `png_roundtrip_gray_eight`
- `png_roundtrip_gray_sixteen`
- `tint_backing_left`

### Traps in `UIImage.draw(at:)`

- `caps_native_draw`
- `draw_at_scales`
- `draw_without_context_at`
- `empty_draw`
- `orientation_draw_at`
- `transformed_clip`

### Traps in `UIImage.draw(in:)`

- `alignment_insets`
- `caps_draw`
- `caps_enlarged_draw`
- `caps_narrow_centers`
- `caps_one_pixel`
- `caps_one_pixel_interiors`
- `caps_partial_tiles`
- `caps_scaled_axes`
- `caps_transformed`
- `caps_undersized_cells`
- `decode_jpeg_l`
- `decode_jpeg_rgb`
- `decode_png_l`
- `decode_png_p`
- `decode_png_rgb`
- `decode_png_rgba`
- `draw_rect_infinite`
- `draw_rect_negative`
- `draw_rect_null`
- `draw_rect_zero`
- `draw_without_context_in`
- `flip_orientation`
- `invalid_data_cut_jpeg`
- `invalid_data_cut_png`
- `invalid_data_trailing`
- `jpeg_exif_0`
- `jpeg_exif_1`
- `jpeg_exif_2`
- `jpeg_exif_3`
- `jpeg_exif_4`
- `jpeg_exif_5`
- `jpeg_exif_6`
- `jpeg_exif_7`
- `jpeg_exif_8`
- `jpeg_exif_9`
- `jpeg_transparency`
- `orientation_draw_in_double`
- `orientation_draw_in_skew`
- `small_cap_rectangle`
- `tint_explicit_modes`
- `tint_original_modes`
- `tint_twice`
- `zero_caps_drawing`

### Traps in `UIImage.draw(in:blendMode:alpha:)`

- `blend_modes_0_5_false`
- `blend_modes_0_5_true`
- `blend_modes_1_false`
- `blend_modes_1_true`
- `draw_alpha_nan`
- `draw_alpha_negative`
- `draw_alpha_negative_infinity`
- `draw_alpha_over`
- `draw_alpha_positive_infinity`
- `draw_alpha_zero`

### Traps in `UIImage.drawAsPattern(in:)`

- `draw_pattern`

### Traps in `UIImage.jpegData(compressionQuality:)`

- `encode_orientation_jpeg`
- `jpeg_quality`
- `jpeg_quality_negative_infinity`
- `jpeg_quality_positive_infinity`

### Traps in `UIImage.pngData()`

- `empty_attributes`
- `encode_format_float_gray`
- `encode_format_gray_eight`
- `encode_format_gray_one`
- `encode_format_gray_sixteen`
- `encode_format_mask`
- `encode_orientation_png`
- `png_header`
- `png_scale_density`
- `png_template_tint_caps`
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage.swift`:186: Open, not verified against the oracle: UIImage(data:) and UIImage(data:scale:) with GIF or WebP data, still or animated: size, images, duration, the pixels of cgImage, and imageOrientation for a WebP with an Exif orientation. The target returns the first composed frame as a still image with orientation up.
