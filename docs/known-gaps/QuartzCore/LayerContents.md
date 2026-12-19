<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/LayerContents

- 2026-12-19 (baseline): `make conform FILTER=QuartzCore/LayerContents` reported
  `public 0/169 PASS (169 FAIL)` (exit 2 from make; no TRAP results).
  Every probe below failed to build on Linux with a missing CoreGraphics module.
  The compile and raw-value probes await QuartzCore's CALayerContentsGravity and
  CALayerContentsFilter types and their conformances. The value storage and drawing
  probes await CALayer's contents properties, UIView hosting, CGImage construction,
  bitmap CGContext and render(in:), including the respective cropping, scaling,
  filtering, composition and backing-store drawing APIs.

  `CALayerContentsFilter_raw_values`, `CALayerContentsFilter_roundtrip`, `CALayerContentsFilter_unknown`,
  `CALayerContentsGravity_raw_values`, `CALayerContentsGravity_roundtrip`, `CALayerContentsGravity_unknown`,
  `alpha_half_false`, `alpha_half_true`, `alpha_none_false`,
  `alpha_none_true`, `alpha_solid_false`, `alpha_solid_true`,
  `aspect_overflow_false`, `aspect_overflow_true`, `axis_resize_false`,
  `axis_resize_true`, `axis_topLeft_false`, `axis_topLeft_true`,
  `compile_CALayerContentsFilter_init_rawValue`, `compile_CALayerContentsFilter_linear`, `compile_CALayerContentsFilter_nearest`,
  `compile_CALayerContentsFilter_rawValue`, `compile_CALayerContentsFilter_trilinear`, `compile_CALayerContentsGravity_bottom`,
  `compile_CALayerContentsGravity_bottomLeft`, `compile_CALayerContentsGravity_bottomRight`, `compile_CALayerContentsGravity_center`,
  `compile_CALayerContentsGravity_init_rawValue`, `compile_CALayerContentsGravity_left`, `compile_CALayerContentsGravity_rawValue`,
  `compile_CALayerContentsGravity_resize`, `compile_CALayerContentsGravity_resizeAspect`, `compile_CALayerContentsGravity_resizeAspectFill`,
  `compile_CALayerContentsGravity_right`, `compile_CALayerContentsGravity_top`, `compile_CALayerContentsGravity_topLeft`,
  `compile_CALayerContentsGravity_topRight`, `compile_conformances_CALayerContentsFilter`, `compile_conformances_CALayerContentsGravity`,
  `compile_type_CALayerContentsFilter`, `compile_type_CALayerContentsGravity`, `composition_order`,
  `contentsCenter_storage`, `contentsGravity_storage_unknown`, `contentsRect_storage`,
  `contentsScale_storage_half`, `contentsScale_storage_negative`, `contentsScale_storage_two`,
  `contentsScale_storage_zero`, `contents_identity`, `contents_storage_string`,
  `contents_storage_uiimage`, `crop_middle_columns`, `crop_middle_columns_aspect`,
  `crop_middle_columns_center`, `crop_negative_width`, `crop_outside_horizontal`,
  `crop_outside_translucent`, `crop_outside_vertical`, `crop_top_half`,
  `crop_zero_both`, `crop_zero_height`, `crop_zero_width`,
  `draw_assigned_image`, `draw_backing_false_false`, `draw_backing_false_true`,
  `draw_backing_true_false`, `draw_backing_true_true`, `empty_opaque_false_clear`,
  `empty_opaque_false_half`, `empty_opaque_true_clear`, `empty_opaque_true_half`,
  `geometry_false_true_resize`, `geometry_false_true_topLeft`, `geometry_true_false_resize`,
  `geometry_true_false_topLeft`, `geometry_true_true_resize`, `geometry_true_true_topLeft`,
  `gravity_bottom`, `gravity_bottomLeft`, `gravity_bottomRight`,
  `gravity_center`, `gravity_left`, `gravity_resize`,
  `gravity_resizeAspect`, `gravity_resizeAspectFill`, `gravity_right`,
  `gravity_top`, `gravity_topLeft`, `gravity_topRight`,
  `gravity_unknown`, `group_opacity`, `image_format_gray`,
  `image_format_skip`, `image_format_srgb`, `image_format_straight`,
  `image_mask`, `interpolation_linear_high`, `interpolation_linear_none`,
  `interpolation_nearest_high`, `interpolation_nearest_none`, `isOpaque_storage`,
  `layer_defaults`, `magnification_linear`, `magnification_nearest`,
  `magnification_trilinear`, `minification_linear`, `minification_nearest`,
  `minification_trilinear`, `nine_parts_bottom`, `nine_parts_bottomLeft`,
  `nine_parts_bottomRight`, `nine_parts_center`, `nine_parts_crop`,
  `nine_parts_horizontal`, `nine_parts_left`, `nine_parts_outside`,
  `nine_parts_point`, `nine_parts_resize`, `nine_parts_resizeAspect`,
  `nine_parts_resizeAspectFill`, `nine_parts_right`, `nine_parts_scale`,
  `nine_parts_small`, `nine_parts_top`, `nine_parts_topLeft`,
  `nine_parts_topRight`, `nine_parts_vertical`, `nonimage_nil`,
  `nonimage_string`, `nonimage_uiimage`, `offset_bounds`,
  `overflow_bottomRight_false`, `overflow_bottomRight_true`, `overflow_center_false`,
  `overflow_center_true`, `overflow_topLeft_false`, `overflow_topLeft_true`,
  `rounded_background`, `rounded_false`, `rounded_true`,
  `scale_center_half`, `scale_center_negative`, `scale_center_two`,
  `scale_center_zero`, `scale_resizeAspectFill_two`, `scale_resizeAspect_two`,
  `scale_resize_two`, `scale_topLeft_half`, `scale_topLeft_two`,
  `view_defaults`.

  The sixteen follow-up probes also have result FAIL (build_error, missing CoreGraphics).
  The individual-pixel ones await CGImage, bitmap CGContext interpolation and CALayer
  contentsCenter slicing under render(in:); the mask ones await CGImage mask construction,
  CGContext, CALayer contents and source-over composition under render(in:).

  `nine_parts_pixel_tiny_boundary_default`, `nine_parts_pixel_tiny_boundary_none`,
  `nine_parts_pixel_tiny_pixel_center_default`, `nine_parts_pixel_tiny_pixel_center_none`,
  `nine_parts_pixel_zero_boundary_default`, `nine_parts_pixel_zero_boundary_none`,
  `nine_parts_pixel_zero_height_default`, `nine_parts_pixel_zero_height_none`,
  `nine_parts_pixel_zero_pixel_center_default`, `nine_parts_pixel_zero_pixel_center_none`,
  `nine_parts_pixel_zero_width_default`, `nine_parts_pixel_zero_width_none`,
  `image_mask_black_green`, `image_mask_black_red`, `image_mask_clear_green`,
  `image_mask_clear_red`.

  The two out-of-unit center trace probes also have result FAIL (build_error, missing
  CoreGraphics). They await CGImage, bitmap CGContext with interpolation disabled,
  and CALayer contentsCenter mapping and clipping under render(in:).

  `nine_parts_outside_leading_traces`, `nine_parts_outside_trailing_traces`.

- `CALayerContentsFormat`, the type of `CALayer.contentsFormat`, has no `api-docs` entry yet. Its page
  (https://developer.apple.com/documentation/quartzcore/calayercontentsformat) lists `init(rawValue:)`,
  `RGBA8Uint`, `RGBA16Float`, `gray8Uint` and `automatic`. It chooses the storage that a layer makes for its own
  drawing, which is outside the goal of this area.
