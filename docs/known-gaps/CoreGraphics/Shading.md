<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Shading

2026-12-19 (baseline): `make conform FILTER=CoreGraphics/Shading` reported
`public 0/207 PASS (207 FAIL)`. The Linux baseline lacks CoreGraphics
(`build_error`, no such module 'CoreGraphics'). All public probes await
CoreGraphics declarations and implementation of CGFunction, CGFunctionCallbacks,
CGShading, and CGContext drawing, including color-space and bitmap-context
dependencies. The public golden observations are in
[the memo](../../spec/CoreGraphics/Shading.md). The affected probes are:

- `absent_domain`, `alpha_interpolation`, `axial_clip_disjoint`, `axial_clip_ellipse`
- `axial_clip_empty`, `axial_clip_rect`, `axial_extended_paint_1`, `axial_extended_paint_2`
- `axial_extended_paint_none`, `axial_headroom_device_none`, `axial_headroom_extended_0`, `axial_headroom_extended_0p5`
- `axial_headroom_extended_1`, `axial_headroom_extended_2`, `axial_headroom_extended_negative1`, `axial_headroom_extended_none`
- `axial_headroom_srgb_0`, `axial_headroom_srgb_0p5`, `axial_headroom_srgb_1`, `axial_headroom_srgb_2`
- `axial_headroom_srgb_negative1`, `axial_headroom_srgb_none`, `axial_identity`, `axial_mirror`
- `axial_rotation`, `axial_scale`, `axial_shear`, `axial_srgb`
- `blend_copy_0_false`, `blend_copy_0_true`, `blend_copy_0p5_false`, `blend_copy_0p5_true`
- `blend_copy_1_false`, `blend_copy_1_true`, `blend_normal_0_false`, `blend_normal_0_true`
- `blend_normal_0p5_false`, `blend_normal_0p5_true`, `blend_normal_1_false`, `blend_normal_1_true`
- `callback_live_display_p3`, `callback_live_scaled`, `callback_live_srgb`, `callback_live_translated`
- `callback_owned_read_changed`, `callback_owned_read_unchanged`, `callback_owned_unread_unchanged`, `callback_stages`
- `callback_supplied_accessor_changed`, `callback_supplied_accessor_unchanged`, `callback_supplied_read_changed`, `callback_supplied_read_unchanged`
- `callback_supplied_reused_changed`, `callback_supplied_reused_unchanged`, `callback_supplied_sequential_changed`, `callback_supplied_sequential_unchanged`
- `callback_supplied_unread_unchanged`, `callback_version_max`, `callback_version_one`, `callbacks_defaults`
- `callbacks_members`, `calling_thread`, `changed_callback_state`, `clipped_domain`
- `coincident_flags_0`, `coincident_flags_1`, `coincident_flags_2`, `coincident_flags_3`
- `compile_CGContext_drawShading`, `compile_CGFunctionCallbacks_evaluate`, `compile_CGFunctionCallbacks_init`, `compile_CGFunctionCallbacks_init_version_evaluate_releaseInfo`
- `compile_CGFunctionCallbacks_releaseInfo`, `compile_CGFunctionCallbacks_version`, `compile_CGFunction_init_info_domainDimension_domain_rangeDimension_range_callbacks`, `compile_CGFunction_typeID`
- `compile_CGShading_contentHeadroom`, `compile_CGShading_init_axialHeadroom_space_start_end_function_extendStart_extendEnd`, `compile_CGShading_init_axialSpace_start_end_function_extendStart_extendEnd`, `compile_CGShading_init_radialHeadroom_space_start_startRadius_end_endRadius_function_extendStart_extendEnd`
- `compile_CGShading_init_radialSpace_start_startRadius_end_endRadius_function_extendStart_extendEnd`, `compile_CGShading_typeID`, `compile_conformances_CGFunction`, `compile_conformances_CGFunctionCallbacks`
- `compile_conformances_CGShading`, `compile_type_CGFunction`, `compile_type_CGFunctionCallbacks`, `compile_type_CGShading`
- `compile_typealias_CGFunctionEvaluateCallback`, `compile_typealias_CGFunctionReleaseInfoCallback`, `concentric_flags_0`, `concentric_flags_1`
- `concentric_flags_2`, `concentric_flags_3`, `cone_flags_0`, `cone_flags_1`
- `cone_flags_2`, `cone_flags_3`, `contracting_flags_0`, `contracting_flags_1`
- `contracting_flags_2`, `contracting_flags_3`, `copied_table`, `cylinder_flags_0`
- `cylinder_flags_1`, `cylinder_flags_2`, `cylinder_flags_3`, `diagonal_flags_0`
- `diagonal_flags_1`, `diagonal_flags_2`, `diagonal_flags_3`, `dimensions_0_4`
- `dimensions_1_0`, `dimensions_1_negative1`, `dimensions_2_3`, `dimensions_negative1_4`
- `distinct_points_flags_0`, `distinct_points_flags_1`, `distinct_points_flags_2`, `distinct_points_flags_3`
- `eccentric_flags_0`, `eccentric_flags_1`, `eccentric_flags_2`, `eccentric_flags_3`
- `extended_float_fill_control`, `extended_float_range_nil`, `extended_float_range_unit`, `function_identity`
- `global_alpha_opaque`, `global_alpha_varying`, `gray_ramp`, `horizontal_flags_0`
- `horizontal_flags_1`, `horizontal_flags_2`, `horizontal_flags_3`, `input_extrema_false`
- `input_extrema_true`, `narrow_band`, `negative_end`, `negative_start`
- `nil_evaluator`, `outside_device_false`, `outside_device_true`, `outside_extended_false`
- `outside_extended_true`, `outside_srgb_false`, `outside_srgb_true`, `preserved_path_and_fill`
- `quadratic`, `radial_clip_disjoint`, `radial_clip_ellipse`, `radial_clip_empty`
- `radial_clip_rect`, `radial_extended_paint_1`, `radial_extended_paint_2`, `radial_extended_paint_none`
- `radial_headroom_device_none`, `radial_headroom_extended_0`, `radial_headroom_extended_0p5`, `radial_headroom_extended_1`
- `radial_headroom_extended_2`, `radial_headroom_extended_negative1`, `radial_headroom_extended_none`, `radial_headroom_srgb_0`
- `radial_headroom_srgb_0p5`, `radial_headroom_srgb_1`, `radial_headroom_srgb_2`, `radial_headroom_srgb_negative1`
- `radial_headroom_srgb_none`, `radial_identity`, `radial_mirror`, `radial_rotation`
- `radial_scale`, `radial_shear`, `radial_srgb`, `release_function`
- `release_refused_reversed_bounds`, `release_refused_zero_dimension`, `release_retained_drawn`, `release_retained_undrawn`
- `restricted_range`, `reuse_transform`, `reversed_domain`, `reversed_domain_drawing`
- `reversed_range`, `reversed_range_drawing`, `same_circle_flags_0`, `same_circle_flags_1`
- `same_circle_flags_2`, `same_circle_flags_3`, `same_point_flags_0`, `same_point_flags_1`
- `same_point_flags_2`, `same_point_flags_3`, `shading_dimensions_1_3_device`, `shading_dimensions_1_4_gray`
- `shading_dimensions_1_5_device`, `shading_dimensions_2_4_device`, `shifted_domain`, `sine`
- `step`, `type_identifiers`, `vertical_flags_0`, `vertical_flags_1`
- `vertical_flags_2`, `vertical_flags_3`, `wide_domain`
