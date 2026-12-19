<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIImage

`UIKit/UIImage` covers images made at run time from a `CGImage` or from PNG and JPEG data. The
members and conformances below are named on
https://developer.apple.com/documentation/uikit/uiimage (read 2026-12-19) and have no `api-docs` entry
and no probe. The class entry therefore has `membersTranscribed: false`.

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
- Second spellings listed under "Initializers": `init(CGImage:)`, `init(CGImage:scale:orientation:)`,
  `init(CIImage:)`, `init(CIImage:scale:orientation:)` (two pages each),
  `init(named:inBundle:compatibleWithTraitCollection:)`, `init(named:inBundle:withConfiguration:)`.
- Archives and item providers: `init(coder:)` and the conformances `NSCoding`, `NSSecureCoding`,
  `NSItemProviderReading`, `NSItemProviderWriting`, `UIItemProviderPresentationSizeProviding`.
- Other conformances: `UIAccessibilityIdentification`, `AttachableAsImage`, `JournalingSuggestionAsset`,
  `SendableMetatype`, `Copyable`, `Escapable`.

`UIEdgeInsets` (https://developer.apple.com/documentation/uikit/uiedgeinsets), the type of `capInsets` and
`alignmentRectInsets`, has no entries in any area yet. The target item of this area needs an area that
owns it.

## Linux baseline (2026-12-19)

`make conform FILTER=UIKit/UIImage` exited unsuccessfully with
`public 0/185 PASS (185 FAIL)` and no TRAP results. The reported Linux status is
`build_error` (`no such module 'UIKit'`). All 185 public probes await the Linux
UIKit module and UIImage APIs. The failing probe IDs below are relative to
`UIKit/UIImage/`.

- `alignment_insets`
- `blend_modes_0_5_false`
- `blend_modes_0_5_true`
- `blend_modes_1_false`
- `blend_modes_1_true`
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
- `cg_scale_fraction`
- `cg_scale_infinite`
- `cg_scale_nan`
- `cg_scale_negative`
- `cg_scale_zero`
- `cgimage_default`
- `cgimage_scaled`
- `compile_UIImage_Orientation_down`
- `compile_UIImage_Orientation_downMirrored`
- `compile_UIImage_Orientation_init_rawValue`
- `compile_UIImage_Orientation_left`
- `compile_UIImage_Orientation_leftMirrored`
- `compile_UIImage_Orientation_right`
- `compile_UIImage_Orientation_rightMirrored`
- `compile_UIImage_Orientation_up`
- `compile_UIImage_Orientation_upMirrored`
- `compile_UIImage_RenderingMode_alwaysOriginal`
- `compile_UIImage_RenderingMode_alwaysTemplate`
- `compile_UIImage_RenderingMode_automatic`
- `compile_UIImage_RenderingMode_init_rawValue`
- `compile_UIImage_ResizingMode_init_rawValue`
- `compile_UIImage_ResizingMode_stretch`
- `compile_UIImage_ResizingMode_tile`
- `compile_UIImage_alignmentRectInsets`
- `compile_UIImage_baselineOffsetFromBottom`
- `compile_UIImage_capInsets`
- `compile_UIImage_cgImage`
- `compile_UIImage_drawAsPattern`
- `compile_UIImage_draw_at`
- `compile_UIImage_draw_at_blendMode_alpha`
- `compile_UIImage_draw_in`
- `compile_UIImage_draw_in_blendMode_alpha`
- `compile_UIImage_duration`
- `compile_UIImage_flipsForRightToLeftLayoutDirection`
- `compile_UIImage_hash`
- `compile_UIImage_imageOrientation`
- `compile_UIImage_imageRendererFormat`
- `compile_UIImage_images`
- `compile_UIImage_init`
- `compile_UIImage_init_cgImage`
- `compile_UIImage_init_cgImage_scale_orientation`
- `compile_UIImage_init_data`
- `compile_UIImage_init_data_scale`
- `compile_UIImage_isEqual`
- `compile_UIImage_isHighDynamicRange`
- `compile_UIImage_isSymbolImage`
- `compile_UIImage_jpegData`
- `compile_UIImage_pngData`
- `compile_UIImage_renderingMode`
- `compile_UIImage_resizableImage`
- `compile_UIImage_resizableImage_resizingMode`
- `compile_UIImage_resizingMode`
- `compile_UIImage_scale`
- `compile_UIImage_size`
- `compile_UIImage_withAlignmentRectInsets`
- `compile_UIImage_withHorizontallyFlippedOrientation`
- `compile_UIImage_withRenderingMode`
- `compile_UIImage_withTintColor`
- `compile_UIImage_withTintColor_renderingMode`
- `compile_conformances_UIImage`
- `compile_conformances_UIImage_Orientation`
- `compile_conformances_UIImage_RenderingMode`
- `compile_conformances_UIImage_ResizingMode`
- `compile_type_UIImage`
- `compile_type_UIImage_Orientation`
- `compile_type_UIImage_RenderingMode`
- `compile_type_UIImage_ResizingMode`
- `data_scale_fraction`
- `data_scale_infinite`
- `data_scale_nan`
- `data_scale_negative`
- `data_scale_positive`
- `data_scale_zero`
- `decode_jpeg_l`
- `decode_jpeg_rgb`
- `decode_png_l`
- `decode_png_p`
- `decode_png_rgb`
- `decode_png_rgba`
- `density_jpeg`
- `density_png`
- `derived_attributes`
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
- `empty_attributes`
- `empty_draw`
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
- `equality_attributes`
- `equality_backing`
- `equality_data`
- `flip_orientation`
- `invalid_data_cut_jpeg`
- `invalid_data_cut_png`
- `invalid_data_empty`
- `invalid_data_junk`
- `invalid_data_signature`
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
- `jpeg_quality`
- `jpeg_quality_negative_infinity`
- `jpeg_quality_positive_infinity`
- `jpeg_transparency`
- `orientation_draw_at`
- `orientation_draw_in_double`
- `orientation_draw_in_skew`
- `orientation_raw_values`
- `plain_bitmap`
- `plain_data`
- `plain_renderer`
- `png_exif`
- `png_header`
- `png_roundtrip_gray_eight`
- `png_roundtrip_gray_sixteen`
- `png_roundtrip_wide_sixteen`
- `png_scale_density`
- `png_template_tint_caps`
- `renderer_format`
- `renderer_format_gray`
- `renderer_format_opaque`
- `renderer_format_wide`
- `rendering_mode_copies`
- `rendering_mode_drawing`
- `rendering_raw_values`
- `resizing_raw_values`
- `size_40_24`
- `size_7_5`
- `small_cap_rectangle`
- `tint_backing_left`
- `tint_explicit_modes`
- `tint_original_modes`
- `tint_twice`
- `transformed_clip`
- `zero_caps_drawing`
