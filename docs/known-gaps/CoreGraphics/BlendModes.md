<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BlendModes baseline gaps

2026-12-18: `make conform FILTER=CoreGraphics/BlendModes` reported
`public 0/293 PASS (293 FAIL)`, with no TRAP. All public probes of this
area fail on the Linux baseline because the toolchain lacks CoreGraphics.
They remain unskipped and are owed by the later BlendModes implementation
on the target, after bitmap context declarations, fills and paths.

The failing set is every public probe in
`conformance/probes/CoreGraphics/BlendModes/`:

- All 31 `compile_*` probes for the blend-mode cases, raw-value members
  and transparency-layer members.
- All six probes per mode for each of the 28 modes named in the
  [spec memo](../../spec/CoreGraphics/BlendModes.md#oracle-answers):
  `*_opaque`, `*_alpha_grid`, `*_limits`, `*_global_alpha`,
  `*_group` and `*_group_alpha` (168).
- `*_group_reach` and `*_group_reach_alpha` for clear, copy, sourceIn,
  sourceOut, destinationIn, destinationAtop (12).
- `clear_no_alpha`, `copy_no_alpha`, `sourceOut_no_alpha`,
  `destinationOver_no_alpha`, `xor_no_alpha` (5).
- The 37 original individual behavior probes:
  `raw_values`, `raw_domain`, `raw_round_trip`, `raw_invalid`,
  `inner_mode_reset`, `group_end_inner_mode`, `outer_group_alpha`,
  `inner_and_outer_alpha`, `isolated_multiply`, `isolated_destinationOver`,
  `isolated_clear`, `isolated_clear_rect`, `data_during_layer`,
  `restored_alpha`, `restored_clip`, `restored_fill`, `restored_mode`,
  `restored_transform`, `path_across_layer`, `clip_before_layer`,
  `clip_inside_layer`, `clip_without_layer`, `layer_clip_box_bounded`,
  `layer_clip_box_unbounded`, `layer_rect_bounded`, `layer_rect_infinite`,
  `layer_rect_negative`, `layer_rect_null`, `layer_rect_outside`,
  `layer_rect_translated`, `layer_rect_zero_width`, `nested_alpha`,
  `nested_multiply`, `end_without_begin`, `begin_without_end`,
  `restore_inside_layer`, `save_inside_layer`.
- All 28 `*_byte_ramp` probes, one for each mode in the spec memo.
- `hue_luminance_bytes`, `saturation_luminance_bytes`,
  `color_luminance_bytes`, `luminosity_luminance_bytes` (4).
- `invalid_mode_negative`, `invalid_mode_next`, `invalid_mode_large`,
  `normal_nan_alpha`, `copy_nan_alpha`,
  `restore_inside_layer_further_restore`, `save_inside_layer_further_restore` (7).
- `bounded_group_composite`, which awaits the CoreGraphics bitmap context
  and rectangle-bounded transparency-layer compositing implementation (1).
