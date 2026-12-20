<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Stroke

- 2026-12-18 (baseline): `make conform FILTER=CoreGraphics/Stroke` reported
  `public 0/184 PASS (184 FAIL)`. The area now has 200 public probes, including
  the 16 added for U42 and U43 after that run. All await CoreGraphics on
  Linux (`build_error`, `no such module 'CoreGraphics'` in the recorded run).
  The affected probes are:

  `compile_CGContext_drawPath_using`, `compile_CGContext_setLineCap`, `compile_CGContext_setLineDash_phase_lengths`, `compile_CGContext_setLineJoin`,
  `compile_CGContext_setLineWidth`, `compile_CGContext_setMiterLimit`, `compile_CGContext_setStrokeColor_color`, `compile_CGContext_setStrokeColor_gray_alpha`,
  `compile_CGContext_setStrokeColor_red_green_blue_alpha`, `compile_CGContext_strokeEllipse_in`, `compile_CGContext_strokeLineSegments_between`, `compile_CGContext_strokePath`,
  `compile_CGContext_stroke_rect`, `compile_CGContext_stroke_rect_width`, `compile_CGLineCap_butt`, `compile_CGLineCap_init_rawValue`,
  `compile_CGLineCap_rawValue`, `compile_CGLineCap_round`, `compile_CGLineCap_square`, `compile_CGLineJoin_bevel`,
  `compile_CGLineJoin_init_rawValue`, `compile_CGLineJoin_miter`, `compile_CGLineJoin_rawValue`, `compile_CGLineJoin_round`,
  `compile_CGPathDrawingMode_eoFill`, `compile_CGPathDrawingMode_eoFillStroke`, `compile_CGPathDrawingMode_fill`, `compile_CGPathDrawingMode_fillStroke`,
  `compile_CGPathDrawingMode_init_rawValue`, `compile_CGPathDrawingMode_rawValue`, `compile_CGPathDrawingMode_stroke`, `compile_conformances_CGLineCap`,
  `compile_conformances_CGLineJoin`, `compile_conformances_CGPathDrawingMode`, `compile_type_CGLineCap`, `compile_type_CGLineJoin`,
  `compile_type_CGPathDrawingMode`, `gray_clamped`, `gray_negative`, `gray_negative_alpha`,
  `gray_normal`, `gray_over_ground`, `u01_defaults`, `u02_rect_width_negative`,
  `u02_rect_width_positive`, `u02_rect_width_zero`, `u02_width_larger_negative`, `u02_width_negative`,
  `u02_width_positive`, `u02_width_zero`, `u03_width_one`, `u03_width_quarter`,
  `u04_restoration`, `u05_late_attributes`, `u06_rgb_half`, `u06_rgb_opaque`,
  `u07_color_gray`, `u07_color_srgb`, `u08_alpha_copy`, `u08_alpha_product`,
  `u09_overlap_opposite`, `u09_overlap_pairs`, `u09_overlap_self_crossing`, `u09_overlap_subpaths`,
  `u10_combined_global`, `u10_combined_ink`, `u11_cap_butt`, `u11_cap_round`,
  `u11_cap_square`, `u11_slanted_butt`, `u11_slanted_round`, `u11_slanted_square`,
  `u12_join_bevel`, `u12_join_miter`, `u12_join_round`, `u13_limit_above`,
  `u13_limit_below`, `u13_limit_equal`, `u14_default_limit_10`, `u14_default_limit_10_01`,
  `u14_default_limit_10_5`, `u14_default_limit_12`,
  `u14_default_limit_16`, `u14_default_limit_2`, `u14_default_limit_4`, `u14_default_limit_8`,
  `u14_default_limit_9_5`, `u14_default_limit_9_99`, `u15_limit_negative`, `u15_limit_small`, `u15_limit_zero`,
  `u16_reversal_bevel`, `u16_reversal_miter`, `u16_reversal_round`, `u17_seam_both`,
  `u17_seam_closed`, `u17_seam_explicit`, `u18_close_butt`, `u18_close_round`,
  `u18_close_square`, `u18_equal_butt`, `u18_equal_round`, `u18_equal_square`,
  `u18_move_butt`, `u18_move_round`, `u18_move_square`, `u18_pair_butt`,
  `u18_pair_round`, `u18_pair_square`, `u19_empty_eofill`, `u19_empty_eofillstroke`,
  `u19_empty_fill`, `u19_empty_fillstroke`, `u19_empty_stroke`, `u19_empty_strokepath`,
  `u20_segments_five`, `u20_segments_four`, `u20_segments_none`, `u20_segments_one`,
  `u20_segments_three`, `u21_stroke_flat`, `u21_stroke_negative`, `u21_stroke_null`,
  `u21_stroke_ordinary`, `u21_stroke_point`, `u21_strokeellipse_flat`, `u21_strokeellipse_negative`,
  `u21_strokeellipse_null`, `u21_strokeellipse_ordinary`, `u21_strokeellipse_point`, `u22_stroke_small`,
  `u22_strokeellipse_small`, `u23_dash_cleared`, `u23_dash_even`, `u23_dash_single`,
  `u23_dash_triple`, `u24_phase_0`, `u24_phase_40`, `u24_phase_8`,
  `u24_phase_minus_8`, `u25_all_zero`, `u25_zero_first_butt`, `u25_zero_first_round`,
  `u25_zero_first_square`, `u25_zero_second`, `u26_negative`, `u26_positive`,
  `u27_dash_ends_butt`, `u27_dash_ends_round`, `u27_dash_ends_square`, `u28_restart_pairs`,
  `u28_restart_subpaths`, `u29_corner_gap`, `u29_corner_paint`, `u30_dashed_seam`,
  `u31_origin_ellipse_direct`, `u31_origin_ellipse_path`, `u31_origin_rect_direct`, `u31_origin_rect_path`,
  `u32_late_scale`, `u33_late_dash_scale`, `u34_nonuniform`, `u35_miter_scaled`,
  `u36_mirrored`, `u36_rotated`, `u37_singular`, `u38_clip_ellipse`,
  `u38_clip_ellipse_round`, `u38_clip_ellipse_square`, `u38_clip_rect`,
  `u38_clip_rect_round`, `u38_clip_rect_square`, `u39_open_fillstroke`, `u40_mode_eofill`, `u40_mode_eofillstroke`,
  `u40_mode_fill`, `u40_mode_fillstroke`, `u40_mode_stroke`, `u40_reference_eofill`,
  `u40_reference_fill`, `u40_reference_stroke`, `u41_values_cglinecap`, `u41_values_cglinejoin`,
  `u41_values_cgpathdrawingmode`,
  `u42_rect_state_miter`, `u42_rect_state_round`, `u42_rect_state_bevel`, `u42_rect_state_low_limit`,
  `u42_rect_explicit_miter`, `u42_rect_explicit_round`, `u42_rect_explicit_bevel`, `u42_rect_explicit_low_limit`,
  `u43_rect_explicit_flat_horizontal`, `u43_rect_explicit_flat_vertical`, `u43_rect_explicit_negative_size`, `u43_rect_explicit_negative_width`,
  `u43_rect_explicit_null`, `u43_rect_explicit_ordinary`, `u43_rect_explicit_point`, `u43_rect_explicit_zero_width`.

- 2026-12-18 (spec): these members of `CGContext` are not covered by the area, so nothing of their behavior is specified; since 2026-12-19 their `api-docs` entries are in `CoreGraphics/CGContext` (`docs/spec/CoreGraphics/Stroke.md`, "Scope"): `setStrokeColor(_:)` with a pointer to components (https://developer.apple.com/documentation/coregraphics/cgcontext/setstrokecolor(_:)-4pd8p), `setStrokeColor(cyan:magenta:yellow:black:alpha:)` (https://developer.apple.com/documentation/coregraphics/cgcontext/setstrokecolor(cyan:magenta:yellow:black:alpha:)), `replacePathWithStrokedPath()` (https://developer.apple.com/documentation/coregraphics/cgcontext/replacepathwithstrokedpath()) and `setFlatness(_:)` (https://developer.apple.com/documentation/coregraphics/cgcontext/setflatness(_:)).

- First-app build: `CGLineCap` and `CGLineJoin` now exist in the Nashi target,
  using the open signed raw domains recorded by U41. The focused public runs
  of `u41_values_cglinecap` and `u41_values_cglinejoin` each reported 0/1 PASS
  at `import CoreGraphics` on the host runner. They await target routing for
  this area. A separate target-compiled executable checked the named raw values
  and the U41 unnamed inputs for both types successfully.
