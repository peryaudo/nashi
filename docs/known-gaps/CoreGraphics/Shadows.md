<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Shadows

- 2026-12-19 (baseline): `make conform FILTER=CoreGraphics/Shadows` reported
  `public 0/116 PASS (116 FAIL)` (exit 2 from make; no TRAP results).
  All 116 public probes listed below have result FAIL and await CoreGraphics
  on Linux (build_error, `no such module 'CoreGraphics'`). They require
  the bitmap CGContext and the two setShadow overloads; the drawing cases
  additionally require their respective fill, stroke, image, blend, clip
  and transparency-layer APIs. The blurred probes are measurements, as
  described in the spec memo.

  `compile_CGContext_setShadow_offset_blur`, `compile_CGContext_setShadow_offset_blur_color`, `m1_blur_0`,
  `m1_blur_1`, `m1_blur_10`, `m1_blur_100`,
  `m1_blur_1000`, `m1_blur_16`, `m1_blur_2`,
  `m1_blur_3`, `m1_blur_4`, `m1_blur_5`,
  `m1_blur_500`, `m1_blur_64`, `m1_blur_8`,
  `m1_blur_negative_4`, `m2_impulse_2`, `m2_impulse_4`,
  `m2_impulse_8`, `m3_corner_10`, `m3_corner_4`,
  `m4_scale_4_36`, `m4_scale_4_72`, `m4_scale_8_36`,
  `m4_scale_8_72`, `m5_colored`, `m5_half`,
  `m5_plain`, `m6_fractional_0`, `m6_fractional_4`,
  `m7_line`, `m8_image`, `m8_rect`,
  `u10_nested`, `u10_restore_initial`, `u10_restore_plain`,
  `u10_unmatched`, `u11_nil`, `u11_nil_then_colored`,
  `u11_nil_then_plain`, `u11_plain`, `u11_transparent`,
  `u12_gray`, `u12_opaque`, `u12_srgb`,
  `u13_array_forward`, `u13_array_reverse`, `u13_separate_forward`,
  `u13_separate_reverse`, `u14_hole`, `u15_crossing`,
  `u15_line`, `u15_rect`, `u15_scaled_line`,
  `u16_half`, `u16_opaque`, `u17_enlarged`,
  `u17_global`, `u17_half_alpha`, `u17_half_mask`,
  `u17_opaque`, `u17_plain`, `u17_scaled`,
  `u18_clear`, `u18_empty_path`, `u18_zero_width`,
  `u19_alpha`, `u19_clipped_layer`, `u19_inside_shadow`,
  `u19_layer`, `u19_restored`, `u19_scale_inside`,
  `u19_scale_outside`, `u19_separate`, `u1_initial`,
  `u1_plain`, `u1_plain_ground`, `u26_replacement`,
  `u27_infinite_blur`, `u27_infinite_offset`, `u27_nan_blur`,
  `u27_nan_offset`, `u2_left_down`, `u2_left_up`,
  `u2_right_down`, `u2_right_up`, `u3_colored_mirrored`,
  `u3_colored_rotated`, `u3_colored_scaled`, `u3_colored_translated`,
  `u3_plain_mirrored`, `u3_plain_rotated`, `u3_plain_scaled`,
  `u3_plain_translated`, `u4_colored_before_scale`, `u4_colored_undo_scale`,
  `u4_plain_before_scale`, `u4_plain_undo_scale`, `u5_alpha_before`,
  `u5_object_half_global_half`, `u5_object_half_global_opaque`, `u5_object_opaque_global_half`,
  `u5_object_opaque_global_opaque`, `u7_coincident`, `u7_reference`,
  `u8_clear`, `u8_copy`, `u8_destinationOver`,
  `u8_multiply`, `u8_normal`, `u8_sourceIn`,
  `u8_xor`, `u9_clip_before`, `u9_clip_left`,
  `u9_clip_right`, `u9_outside_bitmap`.
