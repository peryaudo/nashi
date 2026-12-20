<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIImage

`UIKit/UIImage` covers images made at run time from a `CGImage` or from PNG and JPEG data. The
members and conformances below are named on
https://developer.apple.com/documentation/uikit/uiimage (read 2026-12-19 and 2026-12-20).
The class inventory now has compile probes for these declarations, with their oracle observations
pending. Their runtime behavior remains outside the M6 construction slice.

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
- Animations: `animatedImage(with:duration:)`, `animatedImageNamed(_:duration:)`,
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

These public compile probes require other modules or types, whose declarations must be available
on the target for the corresponding references to compile. If missing, the probes remain unskipped.

- `compile_UIImage_ciImage`, `compile_UIImage_init_ciImage`,
  `compile_UIImage_init_ciImage_scale_orientation`, `compile_UIImage_init_CIImage_legacy`,
  `compile_UIImage_init_CIImage_scale_orientation_legacy` require CoreImage's `CIImage`.
- `compile_UIImage_init_resource` requires DeveloperToolsSupport's `ImageResource`.
- `compile_UIImage_conforms_JournalingSuggestionAsset`: request `001797767881306-45606a48`
  reported that the simulator SDK has no importable JournalingSuggestions module. The conformance
  therefore has no current inventory entry. The repaired probe records whether the module is
  available and checks the conformance only when available.
- `compile_UIImage_imageAsset` requires `UIImageAsset`.
- `compile_UIImage_conforms_NSItemProviderReading`, `compile_UIImage_conforms_NSItemProviderWriting`
  and `compile_UIImage_conforms_UIItemProviderPresentationSizeProviding` require the corresponding
  item-provider protocols.

`UIEdgeInsets` (https://developer.apple.com/documentation/uikit/uiedgeinsets), the type of `capInsets` and
`alignmentRectInsets`, is owned by `UIKit/UIScrollView`, which transcribes and declares it.

## M6 target slice

The target implements the construction and attribute APIs. Drawing, tinting, resizing and
encoding await their later implementations. The remaining public probes below are unedited and
unskipped. The target judge (`make conform FILTER=UIKit/UIImage`) reported
`public 111/204 PASS (12 FAIL, 81 TRAP)`. The truncated JPEG probe now reaches
the unimplemented renderer initializer, as do the other mixed decode/drawing probes.
IDs are relative to `UIKit/UIImage/`.

### Drawing and renderer prerequisites

These probes need the drawing methods, the image renderer, the current graphics context stack,
interpolation quality, or UIColor drawing methods. The mixed data probes also record rendering
samples. All 19 construction-only companion probes pass, including the six decodes, ten JPEG
Exif orientations and three truncated or trailing-data cases.

- `alignment_insets`
- `blend_modes_0_5_false`
- `blend_modes_0_5_true`
- `blend_modes_1_false`
- `blend_modes_1_true`
- `decode_jpeg_l`
- `decode_jpeg_rgb`
- `decode_png_l`
- `decode_png_p`
- `decode_png_rgb`
- `decode_png_rgba`
- `draw_alpha_nan`
- `draw_alpha_negative`
- `draw_alpha_negative_infinity`
- `draw_alpha_over`
- `draw_alpha_positive_infinity`
- `draw_alpha_zero`
- `draw_at_blends`
- `draw_at_scales`
- `draw_pattern`
- `draw_push_context`
- `draw_rect_infinite`
- `draw_rect_negative`
- `draw_rect_null`
- `draw_rect_zero`
- `draw_without_context_at`
- `draw_without_context_in`
- `drawing_context_at`
- `drawing_context_at_long`
- `drawing_context_in`
- `drawing_context_in_long`
- `empty_draw`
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
- `orientation_draw_at`
- `orientation_draw_in_double`
- `orientation_draw_in_skew`
- `plain_renderer`
- `renderer_format_wide` (requires the Display P3 CGColorSpace)
- `rendering_mode_drawing`
- `transformed_clip`

### Resizing and tinting

These probes need resizable or tinted image copies and rendering of those copies.

- `cap_insets_values`
- `caps_draw`
- `caps_enlarged_draw`
- `caps_narrow_centers`
- `caps_native_draw`
- `caps_one_pixel`
- `caps_one_pixel_interiors`
- `caps_partial_tiles`
- `caps_scaled_axes`
- `caps_transformed`
- `caps_undersized_cells`
- `derived_attributes`
- `equality_attributes`
- `small_cap_rectangle`
- `tint_backing_left`
- `tint_explicit_modes`
- `tint_original_modes`
- `tint_twice`
- `zero_caps_drawing`

### Encoding

These probes need PNG or JPEG encoding, and in some cases additional pixel formats or drawing.

- `empty_attributes`
- `encode_format_alpha_only`
- `encode_format_cmyk`
- `encode_format_float_gray`
- `encode_format_gray_eight`
- `encode_format_gray_one`
- `encode_format_gray_sixteen`
- `encode_format_mask`
- `encode_format_wide_sixteen`
- `encode_orientation_jpeg`
- `encode_orientation_png`
- `jpeg_quality`
- `jpeg_quality_negative_infinity`
- `jpeg_quality_positive_infinity`
- `jpeg_transparency`
- `png_header`
- `png_roundtrip_gray_eight`
- `png_roundtrip_gray_sixteen`
- `png_roundtrip_wide_sixteen`
- `png_scale_density`
- `png_template_tint_caps`
