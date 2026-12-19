# Known gaps

Things Nashi does not do, with the reason. Entries are added by the decision rules of PROMPT.md §3.

| Gap | Reason | Since |
|---|---|---|
| HEIC / HEVC image decoding | Patent-royalty codec; never bundled. Available only as an optional external library when one is installed (PROMPT.md §2.3a, ADR-0012); absent otherwise. Not yet implemented. | 2026-11-23 |
| `String.LocalizationValue.StringInterpolation` interpolation members (`appendInterpolation` overloads) | No documentation page gives a declaration. Checked 2026-12-14: the type page and both member pages that Apple's old numeric URLs redirect to (`appendInterpolation(_:options:)`, `appendInterpolation(_:format:)`) answer HTTP 404, and swift-foundation does not declare the type. The Swift compiler requires at least one public, non-static `appendInterpolation` for the documented `StringInterpolationProtocol` conformance. Under ADR-0225 (corrected 2026-12-14) the type carries only the compiler's witness `appendInterpolation(_ values: Never...)`, `@available(*, unavailable)`, with a `nashiUnimplemented` body and an api-docs entry that cites the `StringInterpolationProtocol` page; it is not Apple's API. So `String(localized: "…\(x)…")` and interpolated `LocalizedStringResource` literals are unsupported until a documented declaration is available (docs/spec/Foundation/LocalizedStrings.md, "The interpolation type"). | 2026-12-14 |

## Combine/FuzzVirtualTime

- Time-based `Publisher.collect(_:options:)` is absent from the Linux Combine declarations
  and `api-docs/Combine.json`. [The Timing memo](spec/Combine/Timing.md) now records
  the oracle observations. The fuzzer and these seven public probes await the strategy
  type, publisher and operator declarations from the spec author:
  `collect_by_time_deadline_demand`, `collect_by_time_completion_order`,
  `collect_by_time_cancel_pending`, `collect_by_time_empty_windows`,
  `collect_by_time_failure_pending`, `collect_by_time_completion_exhausted`,
  `collect_by_time_returned_demand`.
  The Timing judge in `Combine/fuzz-trial-time` reported 246/253 public probes passing and 10/10 regression cases
  passing. These seven fail to build because the compiler resolves collect to
  the existing integer-count overload. None is listed in PASSING.txt.

## CoreGraphics/BlendModes

- 2026-12-18 (baseline): `make conform FILTER=CoreGraphics/BlendModes` reported
  `public 0/293 PASS (293 FAIL)`, with no TRAP. All public probes fail to
  build on Linux because CoreGraphics is absent from the baseline toolchain.
  The [complete failing set](known-gaps/CoreGraphics/BlendModes.md) is owed
  by the later target implementation of blend modes and transparency layers.

## CoreGraphics/Shading

- 2026-12-19 (baseline): `make conform FILTER=CoreGraphics/Shading` reported
  `public 0/198 PASS (198 FAIL)`. The Linux baseline has no CoreGraphics
  module (`build_error`, no such module 'CoreGraphics'). All public probes
  await CoreGraphics declarations and implementation of CGFunction,
  CGFunctionCallbacks, CGShading, and CGContext drawing, including the
  color-space and bitmap-context dependencies. The public golden observations
  are in [the memo](spec/CoreGraphics/Shading.md). The affected probes are:

  `absent_domain`, `alpha_interpolation`, `axial_clip_disjoint`, `axial_clip_ellipse`,
  `axial_clip_empty`, `axial_clip_rect`, `axial_extended_paint_1`, `axial_extended_paint_2`,
  `axial_extended_paint_none`, `axial_headroom_device_none`, `axial_headroom_extended_0`, `axial_headroom_extended_0p5`,
  `axial_headroom_extended_1`, `axial_headroom_extended_2`, `axial_headroom_extended_negative1`, `axial_headroom_extended_none`,
  `axial_headroom_srgb_0`, `axial_headroom_srgb_0p5`, `axial_headroom_srgb_1`, `axial_headroom_srgb_2`,
  `axial_headroom_srgb_negative1`, `axial_headroom_srgb_none`, `axial_identity`, `axial_mirror`,
  `axial_rotation`, `axial_scale`, `axial_shear`, `axial_srgb`,
  `blend_copy_0_false`, `blend_copy_0_true`, `blend_copy_0p5_false`, `blend_copy_0p5_true`,
  `blend_copy_1_false`, `blend_copy_1_true`, `blend_normal_0_false`, `blend_normal_0_true`,
  `blend_normal_0p5_false`, `blend_normal_0p5_true`, `blend_normal_1_false`, `blend_normal_1_true`,
  `callback_owned_read_changed`, `callback_owned_read_unchanged`, `callback_owned_unread_unchanged`, `callback_stages`,
  `callback_supplied_accessor_changed`, `callback_supplied_accessor_unchanged`, `callback_supplied_read_changed`, `callback_supplied_read_unchanged`,
  `callback_supplied_reused_changed`, `callback_supplied_reused_unchanged`, `callback_supplied_sequential_changed`, `callback_supplied_sequential_unchanged`,
  `callback_supplied_unread_unchanged`, `callback_version_max`, `callback_version_one`, `callbacks_defaults`,
  `callbacks_members`, `calling_thread`, `changed_callback_state`, `clipped_domain`,
  `coincident_flags_0`, `coincident_flags_1`, `coincident_flags_2`, `coincident_flags_3`,
  `compile_CGContext_drawShading`, `compile_CGFunctionCallbacks_evaluate`, `compile_CGFunctionCallbacks_init`, `compile_CGFunctionCallbacks_init_version_evaluate_releaseInfo`,
  `compile_CGFunctionCallbacks_releaseInfo`, `compile_CGFunctionCallbacks_version`, `compile_CGFunction_init_info_domainDimension_domain_rangeDimension_range_callbacks`, `compile_CGFunction_typeID`,
  `compile_CGShading_contentHeadroom`, `compile_CGShading_init_axialHeadroom_space_start_end_function_extendStart_extendEnd`, `compile_CGShading_init_axialSpace_start_end_function_extendStart_extendEnd`, `compile_CGShading_init_radialHeadroom_space_start_startRadius_end_endRadius_function_extendStart_extendEnd`,
  `compile_CGShading_init_radialSpace_start_startRadius_end_endRadius_function_extendStart_extendEnd`, `compile_CGShading_typeID`, `compile_conformances_CGFunction`, `compile_conformances_CGFunctionCallbacks`,
  `compile_conformances_CGShading`, `compile_type_CGFunction`, `compile_type_CGFunctionCallbacks`, `compile_type_CGShading`,
  `compile_typealias_CGFunctionEvaluateCallback`, `compile_typealias_CGFunctionReleaseInfoCallback`, `concentric_flags_0`, `concentric_flags_1`,
  `concentric_flags_2`, `concentric_flags_3`, `cone_flags_0`, `cone_flags_1`,
  `cone_flags_2`, `cone_flags_3`, `contracting_flags_0`, `contracting_flags_1`,
  `contracting_flags_2`, `contracting_flags_3`, `copied_table`, `cylinder_flags_0`,
  `cylinder_flags_1`, `cylinder_flags_2`, `cylinder_flags_3`, `diagonal_flags_0`,
  `diagonal_flags_1`, `diagonal_flags_2`, `diagonal_flags_3`, `dimensions_0_4`,
  `dimensions_1_0`, `dimensions_1_negative1`, `dimensions_2_3`, `dimensions_negative1_4`,
  `distinct_points_flags_0`, `distinct_points_flags_1`, `distinct_points_flags_2`, `distinct_points_flags_3`,
  `eccentric_flags_0`, `eccentric_flags_1`, `eccentric_flags_2`, `eccentric_flags_3`,
  `function_identity`, `global_alpha_opaque`, `global_alpha_varying`, `gray_ramp`,
  `horizontal_flags_0`, `horizontal_flags_1`, `horizontal_flags_2`, `horizontal_flags_3`,
  `input_extrema_false`, `input_extrema_true`, `narrow_band`, `negative_end`,
  `negative_start`, `nil_evaluator`, `outside_device_false`, `outside_device_true`,
  `outside_extended_false`, `outside_extended_true`, `outside_srgb_false`, `outside_srgb_true`,
  `preserved_path_and_fill`, `quadratic`, `radial_clip_disjoint`, `radial_clip_ellipse`,
  `radial_clip_empty`, `radial_clip_rect`, `radial_extended_paint_1`, `radial_extended_paint_2`,
  `radial_extended_paint_none`, `radial_headroom_device_none`, `radial_headroom_extended_0`, `radial_headroom_extended_0p5`,
  `radial_headroom_extended_1`, `radial_headroom_extended_2`, `radial_headroom_extended_negative1`, `radial_headroom_extended_none`,
  `radial_headroom_srgb_0`, `radial_headroom_srgb_0p5`, `radial_headroom_srgb_1`, `radial_headroom_srgb_2`,
  `radial_headroom_srgb_negative1`, `radial_headroom_srgb_none`, `radial_identity`, `radial_mirror`,
  `radial_rotation`, `radial_scale`, `radial_shear`, `radial_srgb`,
  `release_function`, `release_refused_reversed_bounds`, `release_refused_zero_dimension`, `release_retained_drawn`,
  `release_retained_undrawn`, `restricted_range`, `reuse_transform`, `reversed_domain`,
  `reversed_range`, `same_circle_flags_0`, `same_circle_flags_1`, `same_circle_flags_2`,
  `same_circle_flags_3`, `same_point_flags_0`, `same_point_flags_1`, `same_point_flags_2`,
  `same_point_flags_3`, `shading_dimensions_1_3_device`, `shading_dimensions_1_4_gray`, `shading_dimensions_1_5_device`,
  `shading_dimensions_2_4_device`, `shifted_domain`, `sine`, `step`,
  `type_identifiers`, `vertical_flags_0`, `vertical_flags_1`, `vertical_flags_2`,
  `vertical_flags_3`, `wide_domain`.

## CoreGraphics/EdgeCoverage

- 2026-12-18 (baseline): `make conform FILTER=CoreGraphics/EdgeCoverage` reported
  `public 0/56 PASS (56 FAIL)`. All public probes failed with `build_error`
  (`no such module 'CoreGraphics'`). They await the later bitmap drawing area
  supplying `CGContext` and, where used, `CGPath`. The affected public probes
  are B1–B17, A1–A10, the 27 follow-up probes and both compile probes in
  [the memo](spec/CoreGraphics/EdgeCoverage.md):

  - `b1_rect_quarters_opaque`, `b2_rect_quarters_half`, `b3_rect_tenths_opaque`,
    `b4_rect_tenths_path`, `b5_rotated_rect_opaque`, `b6_rotated_rect_half`,
    `b7_rounded_rect_opaque`, `b8_rounded_rect_half`, `b9_circle_opaque`,
    `b10_circle_half`, `b11_rounded_clip_opaque`, `b12_rounded_clip_half`,
    `b13_rounded_clip_shared_edge`, `b14_half_circle_over_rect`,
    `b15_half_over_same_circle`, `b16_half_circle_over_full`,
    `b17_rounded_clip_reference`.
  - `a1_default`, `a2_should_true`, `a3_should_false`, `a4_allows_true`,
    `a5_allows_false`, `a6_allows_false_should_true`, `a7_should_restored`,
    `a8_allows_not_restored`, `a9_should_false_tie`, `a10_should_false_clip`.
  - `compile_CGContext_setShouldAntialias`, `compile_CGContext_setAllowsAntialiasing`.
  - `u10_color_opaque_reference`, `u12_shared_edge_wide_clip`, `u12_shared_edge_wide_shape`,
    `u13_circle_over_opaque_three_quarters`, `u13_circle_over_opaque_three_tenths`, `u14_repeated_translucent_three_quarters`,
    `u14_repeated_translucent_three_tenths`, `u17_clip_false_fill_true`, `u17_clip_true_fill_false`,
    `u4_rect_direct_minus_1`, `u4_rect_direct_minus_2`, `u4_rect_direct_plus_1`,
    `u4_rect_direct_plus_2`, `u4_rect_path_minus_1`, `u4_rect_path_minus_2`,
    `u4_rect_path_plus_1`, `u4_rect_path_plus_2`, `u6_rotated_translation_1`,
    `u6_rotated_translation_2`, `u6_rotated_translation_3`, `u6_rotated_translation_4`,
    `u7_rounded_radii_2_4`, `u7_rounded_radii_4_2`, `u8_circle_explicit_path`,
    `u9_color_quarter`, `u9_color_three_quarters`, `u9_color_three_tenths`.

## Foundation/KVC

Resolved: the target now exports `CGPoint`, `CGSize` and `CGRect` through
Foundation and supports their Objective-C accessor encodings. The KVC judge
reported all 300 public probes passing, including the 39 former geometry gaps
and three geometry getter boxing probes.

## Foundation (baseline areas, before M4)

Public probes whose golden the toolchain's Foundation does not match on Linux (FAIL or TRAP at the baseline gate, PROMPT.md §7.6). They stay out of `PASSING.txt` and are queued under M4 in `BACKLOG.md`.

- 2026-11-25 403 public probes in thirteen areas: IndexSet 11, URLComponents 3, Measurement 1, String 26, Data 14, Date 22, Calendar 23, NumberFormatter 144, JSONDecoder 10, JSONEncoder 2, URL 41, DateFormatter 98, ISO8601DateFormatter 8. In each area they are the probes `conformance/PASSING.txt` does not list (`tools/conform --filter Foundation/<Area>` prints each).
- 2026-12-01 `Foundation/NotificationCenter` (baseline, cycle 46; 151 public and 38 holdout probes with goldens): 35 public probes are FAIL or TRAP on Linux against the toolchain's Foundation, by the first letter of the memo item: b 3, compile 8, l 1, m 2, n 1, o 4, p 4, r 5, v 7 (`b` `NSNotification` as a class; `v` equality and hash of `Notification`; `r` removal; `o` the order of delivery; `p` senders that are not objects). The ids are in the cycle's merge of `conformance/STATUS.json`; queued as the second line of `Foundation/NotificationCenter` under `## M4`. Open from its review (14, 2 must-fix fixed: two goldens rested on the reuse of a freed address): the memo does not yet state what the goldens answered (R4 and D16, L1, L2); `addObserver(_:selector:name:object:)` has only a compile probe; `Int` and `String` senders are probed with small values only; `n4_empty_name`, `v8_hash`, `b6_description_contains` and `p11_default_identity` do not tell their open answers apart; `b9_post_nsnotification` checks two behaviors; the holdout has no probe of the queue, lifetime, order and change-during-delivery items.
- 2026-12-04 `Foundation/Threading` (baseline, cycle 55; 350 public and 79 holdout probes with goldens): 51 public probes are FAIL or TRAP on Linux against the toolchain's Foundation, by the first letter of the memo item: compile 10, e 5, g 2, k 1, m 2, o 6, t 25 (`t` `Thread`; `o` `Operation`; `e` the priority and quality-of-service types; `compile` among others `BlockOperation.executionBlocks`, `Operation.isConcurrent` and `threadPriority`, the `BitwiseCopyable` conformances). They are the probes of the area `conformance/PASSING.txt` does not list (`tools/conform --filter Foundation/Threading` prints each); queued as the implementing line `Foundation/Threading`.
- 2026-12-04 `Foundation/NSDictionary` (baseline, cycle 57; 452 public and 117 holdout probe files with goldens): 254 public probes are FAIL or TRAP on Linux against the toolchain's Foundation, by the first letter of the memo item: compile 38, a 12, b 16, c 10, e 16, f 50, k 6, l 14, m 9, q 19, r 4, s 10, t 41, v 2, x 2, y 5 (`f` mostly the sixteen file-attribute accessors, `t` the descriptions). They are the probes of the area `conformance/PASSING.txt` does not list (`tools/conform --filter Foundation/NSDictionary` prints each); queued as the implementing line `Foundation/NSDictionary`.
- 2026-12-05 `Foundation/NSDictionary`: 1 holdout probe left the holdout passing list under ADR-0056 (b) (a chance pass of the unpinned hash seed; FAIL under the pin) at main `05b5f9f9`; it returns when the area is judged on the target.
- 2026-12-05 `Foundation/NSArray` (baseline, cycle 59, main `282f9ebb`): 116 public probes are FAIL or TRAP on Linux against the toolchain's Foundation, by the first letter of the memo item: compile 10, b 5, c 4, e 5, f 12, g 4, i 6, k 10, m 11, q 3, r 1, s 13, t 22, v 8, x 2; the list is the area's lines of `conformance/STATUS.json`; they are queued in `M4/target-carries-nsarray-sources` and the listing line `Foundation/NSArray`.
- 2026-12-08 `Foundation/NSSet` (baseline; counts of that date, 630 public probe files, 629 of them with goldens, and 174 holdout files as the memo counts them; the next entry has the present ones): after the oracle answered the twelve probes of the kept branch `item/Foundation_NSSetSources` and the thirteen the review added, `make conform FILTER=Foundation/NSSet` on the item branch printed in two runs 123 and 125 public probes FAIL on Linux against the toolchain's Foundation (none TRAP) and one NO_GOLDEN, `n12_isequal_removes_member`, which has had a golden since 2026-12-11 (next entry). By the first letter of the memo item: compile 11, a 6, b 2, c 11, e 4, k 14, l 5, m 2 or 3, n 2, q 5, t 36, v 14, w 3 or 4, x 1, z 6 or 8 (`v` the key-value members, which the toolchain's `NSSet` does not declare; `t` the descriptions, all 21 `t2_control_` probes among them). Of the twenty-five added probes, every one fails or has no golden on Linux: the 21 `t2_control_*`, `n12_hash_calls_per_insert`, `n12_hash_calls_every_insert`, `z3_swift_set_repeated`, and `n12_isequal_removes_member` (NO_GOLDEN then, FAIL now). Four probes, each with `NSNull` members, changed between the two runs (their Linux results vary per process; none is on a passing list): `m1_add_null`, `w1_adding_null`, `z3_swift_set` and `z6_set_of_three_null`. Queued as the implementing line `Foundation/NSSetCarrier`, then `Foundation/NSSetListing`.
- 2026-12-11 `Foundation/NSSet` (baseline; 741 public probe files, all with goldens): `make conform FILTER=Foundation/NSSet` on the item branch printed in three runs 230, 231 and 230 public probes FAIL on Linux against the toolchain's Foundation (no TRAP, no NO_GOLDEN). The probes this item corrected or added, the same in all three runs: `n12_isequal_removes_member` FAIL and `n12_isequal_reads_count` FAIL (both status `crash`: signal 6, Swift's exclusive-access check), `n12_isequal_removes_member_short` PASS, and `a2_counted_added12_removed_to7_mutablecopy_order`, `a2_counted_added13_removed_to3_mutablecopy_order` and `a2_counted_added21_removed_to4_mutablecopy_order` FAIL (another order). By the first letter of the memo item, in the first run: compile 11, a 95, b 2, c 11, e 4, k 14, l 4, m 3, n 20, q 5, t 36, v 14, w 3, x 1, z 7. Five probes with `NSNull` members changed between the three runs (`c4_two_null`, `m1_add_null`, `r6_set_with_null`, `w1_adding_null`, `z3_swift_set`), and `l3_null_null` between two earlier ones; their results vary per process. `conformance/PASSING.txt` lists no probe of the area; the command above prints each failing one. The area is not in `conformance/TARGET_AREAS.txt`, so the sets under `Sources/Foundation/` are not what these runs judge; that is `Foundation/NSSetListing`.
- 2026-12-08 `Foundation/NSIndexSet` (baseline; 282 public probe files, 281 with goldens, `s6_concurrent_indexes` quarantined): 27 public probes are FAIL on Linux against the toolchain's Foundation, three of them ending the process with signal 4 (`e4_enumerate_in_7_1`, `s5_in_5_1`, `x4_count_equals_enumerated_7_1`), as `make conform FILTER=Foundation/NSIndexSet` printed on the item branch after the oracle's second run (and again after the getIndexes compile probe was respelled, which made that probe NO_GOLDEN until the next oracle run), by the first letter of the memo item: b 7, c 1, e 1, h 1, i 2, n 1, p 1, s 1, t 11, x 1 (`t` the descriptions; `b` the bridge). The ids: `b11_indexes_result_bridged`, `b1_bridge_contents`, `b2_bridge_after_mutation`, `b3_bridge_inserted_mutable_kind`, `b3_bridge_then_change`, `b6_any_indexset_to_ns`, `b9_empty_identity`, `c5_copy_range_mutable`, `e4_enumerate_in_7_1`, `h6_negative_argument`, `i4_underestimated_one`, `i4_underestimated_three`, `n2_less_than_index_intmin`, `p3_copy_mutable`, `s5_in_5_1`, the eight `t1_description_*`, `t2_debug_description`, `t3_description_top`, `t4_description_bridged`, `x4_count_equals_enumerated_7_1`. They are the probes of the area `conformance/PASSING.txt` does not list; queued as the implementing line `Foundation/NSIndexSetImplementation`.
- 2026-12-08 `Foundation/NSURL` (baseline; 632 public probe files with goldens after the oracle's fourth run): 180 public probes are FAIL on Linux against the toolchain's Foundation (89 do not build, 9 end the host by a signal, 82 record other values), by the first letter of the memo item: compile 11, a 26, b 17, c 46, e 6, f 32, g 5, k 1, p 4, q 2, t 3, x 27 (`a` among them the A4 domain and the bidirectional controls, where the toolchain's `URL.appendingPathExtension(_:)` gives the receiver unchanged; `b` the B9 empty `Data`, which ends the host without a base; `c` creating from a string, among them `init(string:encodingInvalidCharacters:)`; `x` `init(scheme:host:path:)`, which the toolchain's Foundation does not declare with these labels; `f` file URLs, among them the empty path, the class methods `fileURL(withPath:)` and `fileURL(withFileSystemRepresentation:isDirectory:relativeTo:)`, `;` in `fileURL(withPathComponents:)`, which the toolchain keeps, and bytes 0x80 to 0xFF from a C string, which the toolchain's initializer replaces by U+FFFD; `c` also U+0000 in `NSURL(string:)`, which the toolchain answers with `nil`). They are the probes of the area `conformance/PASSING.txt` does not list (`tools/conform --filter Foundation/NSURL` prints each); queued as the line `Foundation/NSURLImplementation`.
- 2026-12-04 `Foundation/NSCoding` (baseline, cycle 56). On 2026-12-12, `make conform FILTER=Foundation/NSCoding` reported `public 251/479 PASS (228 FAIL)` with no TRAP against the toolchain's Foundation on Linux. The line that lists the area on the target is `Foundation/NSCodingListing`. The 160 failures among the 388 probes already on main include 158 from the original baseline and two later compile probes, `compile_NSExceptionName_invalidArgumentException` and `compile_NSExceptionName_rangeException`. All 91 new public probes have goldens. Of these, 23 passed and 68 failed.
  - The 39 that did not build were `f7_forkey_missing`, `f7_forkey_node`, `p12_cint_absent`, `p12_cint_as_int64`, `p12_cint_roundtrip`, `r12_nested_a`, `r12_nested_b`, `r12_nested_c`, `r12_nested_d`, `r12_nested_e`, `r12_nested_f`, `r12_nested_g`, `s10_a_leaf_outside_list`, `s10_b_node_beside_string`, `s10_c_number_key`, `s10_d_node_key`, `s10_e_leaf_value`, `s10_f_node_value`, `s10_g_value_class_on_key_list`, `s10_h_onecall_array_leaf`, `s10_i_onecall_array_node`, `s10_j_onecall_dictionary_number_key`, `s10_k_onecall_dictionary_node_value`, `s10_l_onecall_dictionary_value_class_on_key_list`, `s10_m_onecall_dictionary_node_key`, `s10_n_onecall_dictionary_number_value`, `u7_keyless_first`, `u7_keyless_past_end`, `u7_keyless_secure`, `y10b_archive_scalar`, `y10b_archive_scalar_negative`, `y10b_calls_scalar`, `y12_d_failing_twice`, `y13_exception_names`, `y13_objc_named_class`, `y15_mutable_string_archive`, `y15_mutable_string_decode`, `y15_string_archive`, `y15_string_decode`.
  - The nine probes that crashed the Linux host were `p12_cint_from_int64`, `x8_version_archiver`, `x8_version_archiver_classes`, `x8_version_unarchiver`, `x8_version_unarchiver_classes`, `y10_archive_error`, `y13_class_names`, `y15_error_archive`, `y15_error_decode`.
  - The 20 probes with differences in their records were `y10_archive_measurement`, `y10_archive_measurement_mass`, `y10_archive_mutable_string`, `y10_archive_value_range`, `y10a_calls_array`, `y10a_calls_error`, `y10a_calls_mutable_string`, `y10a_calls_string`, `y10a_calls_string_nonascii`, `y10a_calls_value_range`, `y12_a_unlisted_node`, `y12_b_second_class`, `y12_c_remapped_class`, `y12_e_null_replaced`, `y12_e_objects_replaced`, `y12_e_root_integer`, `y15_array_archive`, `y15_array_decode`, `y15_dictionary_archive`, `y15_dictionary_decode`.
  - In X8 the Linux host reports that subclasses must override `version(forClassName:)` on both keyed coders. The probe with its own override, `x8_version_coder_short`, passed.
  - In Y10 the Linux archive for grams omits `NS.specifier`. The non-ASCII string archive passed, but the recording coder saw `encode(_:)` with an `NSString` on Linux and `encodeBytes` under `NS.bytes` on the simulator.
  - All three Y12(e) probes recorded only `read: false` on Linux. They stopped at the mutable property list read before editing the archive or calling the unarchiver.
  - In Y15 the Linux dictionary archive names the application subclass and lists three classes. The simulator records `$classname` as `NSDictionary` and `$classes` as `["NSDictionary", "NSObject"]`. The Linux decode records fields for a nonnil object where the simulator returns `nil` with `NSCocoaErrorDomain` 4864. Both `NSError` subclass probes ended on signal 11 on Linux. The four string subclass probes failed to build on Linux because the compiler required `init(coder:)`.
  - An earlier landing attempt reported `OVERFIT Foundation/NSCoding` in `make check` (PROMPT.md §7.4). The baseline includes 161 public `compile_` probes and 318 other public probes. All 91 additions are in the latter group. A coverage review should distinguish probes that fail to build from those that reach the coder. Until `Foundation/NSCodingListing`, the official toolchain's Foundation determines both groups' results (§6.3).
  - 2026-12-12 All 35 additional public probes in Y16–Y19 have goldens. With the area temporarily listed in the worktree (ADR-0055), individual `tools/conform --no-write --filter Foundation/NSCoding/<name>` runs on the Nashi target reported 4 PASS, 31 FAIL and no TRAP across Y16–Y19. `Foundation/NSCodingListing` owns all 31 failures.
    - `y16_set`, `y16_mutable_set`, `y16_counted_set`, `y16_null`, `y16_data` and `y16_mutable_data` failed to build because the compiler could not find `JSONSerialization`.
    - `y17_dictionary_archive`, `y17_dictionary_decode` and `y17_dictionary_decode_with_base` ended the host with signal 11. The three mutable-array probes passed.
    - The Y18 recording coders failed to build because the compiler could not find `NSGetSizeAndAlignment`. This affected all 13 probes below.
      - Sets — `y18_set_keyed`, `y18_mutable_set_keyed` and `y18_counted_set_keyed`.
      - Data — `y18_data_empty_keyed`, `y18_data_empty_unkeyed`, `y18_data_keyed`, `y18_data_unkeyed`, `y18_mutable_data_keyed` and `y18_mutable_data_unkeyed`.
      - Dates — `y18_date_zero_keyed`, `y18_date_zero_unkeyed`, `y18_date_fraction_keyed` and `y18_date_fraction_unkeyed`.
    - With the revised recorder, `y18_set_unkeyed_short_array` failed on the Nashi target. The host ended on signal 4 in `NSCoder.encode` before returning the array’s call log. `y18_set_unkeyed_short_precondition` passed.
    - All eight Y19 probes ran and failed on the target.
      - `y19_a_set_null_member` gave 4864 (incorrect format) instead of 4865 (missing data).
      - `y19_b_dict_fewer_keys` and `y19_b_dict_more_keys` gave the generic 4864 description in place of the object and key counts.
      - `y19_c_counted_duplicate_member` returned `nil` where the simulator returned a set. `y19_c_counted_int_max` returned a value where the simulator threw error 4864.
      - `y19_c_counted_negative_distinct`, `y19_c_counted_zero` and `y19_c_counted_negative` gave 4865 (missing data) instead of 4864 with the counted-set diagnostics in the memo.
  - 2026-12-13 `Foundation/NSCoding` is listed on the target. With the
    optimized Foundation build and the public ProbeHost results,
    `tools/conform --filter Foundation/NSCoding --results .build/coding-opt/results --no-write`
    reported `public 553/553 PASS`, including Y16–Y19 and the new unit specifiers.
  - 2026-12-13 The flow's `harness/limited make conform FILTER=Foundation/NSCoding`
    reported `public 558/558 PASS` on the Nashi target. [Y19](spec/Foundation/NSCoding.md#y19-reading-edited-xml-archives)
    still lacks a boundary for a single archived multiplicity. At that point
    Nashi could merge duplicates to a total above `UInt32.max` but rejected that
    total as a single field on reread.
  - 2026-12-13 With the rebuilt target Foundation module and the public ProbeHost,
    `tools/conform --filter Foundation/NSCoding --results .build/coding-review/results2 --no-write`
    reported `public 562/562 PASS`. Both secure subclass probes and both bounded
    multiplicity probes pass. The target now reads back merged counts above
    `UInt32.max` in binary and XML. The upper limit remains open in
    [Y19](spec/Foundation/NSCoding.md#not-probed). The later
    [Y15 observations](spec/Foundation/NSCoding.md#y-what-the-archives-of-other-classes-hold-class-names-and-exception-names)
    compare inherited and explicit secure-coding support.
- 2026-12-08 `Foundation/PropertyList` (baseline; 697 public and 177 holdout probe files, goldens of item commit e8c400a3c): 248 public probes are FAIL or TRAP on Linux against the toolchain's Foundation, by the first letter of the memo item: compile 7, b 4, e 3, l 17, m 21, o 23, p 70, q 30, r 23, s 17, t 8, v 1, w 23, x 1 (`compile` the stream writer, the two obsolete methods, `NSPropertyListErrorMinimum` and `NSPropertyListErrorMaximum`, the `BitwiseCopyable` conformances; 133 differ from the golden only in the error's `localizedDescription`). The target run in `Foundation/PropertyListListing` below resolves these baseline failures.
- 2026-12-12 `Foundation/ValueClasses` (listed on the target).
  `harness/limited make conform FILTER=Foundation/ValueClasses` reported
  `public 779/779 PASS` against the Nashi target. The two new K12 probes check the
  trailing slash of `NSTemporaryDirectory()` and compare the directory URL with
  `FileManager.default.temporaryDirectory`. The run also covers the declaration,
  the 69 file probes, `c10_inherited_contents_of_file`, `x3_chain`, the four archive
  round trips and the four Base64 line break cases.
  The earlier `Foundation/ValueClassesSources` run reported 697/776 PASS (79 FAIL).
- 2026-12-11 `Foundation/ValueClasses` (baseline): the Linux result of the whole area (count failing, by item letter, with causes) is not yet recorded; the full run exceeds one tool call, so the runner owes it, in runs split by name filter (`tools/conform --no-write --filter Foundation/ValueClasses/<letter>`); the lines below cover only the probes they name. The oracle's seventh run gave a golden to eighteen of the nineteen probes `c4_bytes_no_copy_*`, `c4_free_when_done_true_*`, `f4_url_*`, `f5_url_*` and `f7_url_*`, whose Linux result is owed too; the eighth run gave `f7_url_write_then_read` its golden, which the probe passes on Linux against the toolchain's Foundation, as `tools/conform --no-write --filter Foundation/ValueClasses/f7_url_write_then_read` printed on the branch `item/Foundation_ValueClassesSources` (1/1 PASS).
- 2026-12-08 `Foundation/ValueClasses` (baseline, after the oracle's sixth run): the four H3 probes `h3_empty_vs_one_zero`, `h3_empty_vs_two_zeros`, `h3_one_zero_vs_two_zeros` and `h3_mutable_zero_append_nonempty` all PASS on Linux against the toolchain's Foundation, as `tools/conform --no-write --filter Foundation/ValueClasses/<name>` printed for each on the item branch; the run adds no failing public probe to the area.
- 2026-12-08 `Foundation/ValueClasses` (baseline, after the oracle's fifth run): the fifteen `s5_bound_` probes (`s5_bound_{1e13,1e14,1e15,1e16,1e17,6e16,7e16}` and `s5_bound_minus_{1e12,1e13,1e14,1e15,1e16,1e17,6e16,7e16}`) all PASS on Linux against the toolchain's Foundation, as `tools/conform --no-write --filter Foundation/ValueClasses/<name>` printed for each on the item branch; the run adds no failing public probe to the area.
- 2026-12-08 `Foundation/ValueClasses` (baseline, after the oracle's fourth run): of the ten `g12_` `debugDescription` probes, seven are FAIL on Linux against the toolchain's Foundation (`g12_debug_description_{0,5,8,9,24,25,1024}`: there `debugDescription` equals `description`, where the oracle's differ), and `g12_mutable_debug_description_4`, `g12_bridged_debug_description_4` and `g12_bridged_debug_description_100` pass, as `tools/conform --no-write --filter Foundation/ValueClasses/<name>` printed for each on the item branch. The count over the whole area is for the full run of `make conform FILTER=Foundation/ValueClasses`, which takes longer than one tool call.
- 2026-12-07 `Foundation/ValueClasses` (baseline): not transcribed into `api-docs` and without probes: `NSData.compressed(using:)`, `decompressed(using:)`, `NSMutableData.compress(using:)`, `decompress(using:)`, `NSData.CompressionAlgorithm` and the four compression error constants (four codecs, each needing a dependency decision; an area of its own), and the two `Base64EncodingOptions` constants of iOS 26.4 (`docs/spec/Foundation/ValueClasses.md`, "Not in this area").
- 2026-11-24 `Foundation/IndexSet`: the 17 conformance-requirement members added to api-docs in review point at the conformance compile probes; no compile probe binds each member to its documented type (out-of-scope part of a must-fix finding, cycle 11).
- 2026-12-07 `Foundation/IndexSet` (declarations for the target; the conformance part is settled by the 2026-12-08 line below): `IndexSet: ReferenceConvertible` and `IndexSet.ReferenceType` are in `api-docs` and not declared, since both need the class `NSIndexSet` (`Foundation/NSIndexSet`, queued after this area); the public probe `compile_conformances_IndexSet` requires that conformance, is listed in `conformance/PASSING.txt`, and cannot build on the target until the class exists, so `Foundation/IndexSet` is not listed in `conformance/TARGET_AREAS.txt` until then and its probes are still judged against the toolchain's Foundation. The members are implemented (`Foundation/IndexSet`, 2026-12-07); what no golden settles is under "Not probed" of the memo. On the target, the public probe `codable_decode_negative_location` would fail: the oracle decodes location -1, length 3 as 63..<64, one datum that gives no rule for negative locations, and the implementation holds -1..<2 (memo, "Not probed").
- 2026-12-08 `Foundation/IndexSet` (on the target): `IndexSet: ReferenceConvertible`, `IndexSet.ReferenceType` and the bridge to `NSIndexSet` are declared (`Sources/Foundation/IndexSets/`), the area is listed in `conformance/TARGET_AREAS.txt` again, and every public probe `conformance/PASSING.txt` lists passes on the target, `compile_conformances_IndexSet` among them (`make conform FILTER=Foundation/IndexSet`, 290 of 294 PASS). Still open: `codable_decode_negative_location` FAILs on the target (not listed; memo, "Not probed"), `codable_decode_negative_length` and `codable_decode_overflowing_end` have no golden, `codable_json_key_order` is quarantined. Settled by 2026-12-11: the first passes, the two without a golden are replaced by probes that have one and pass (memo, "Corrections of the probes that end the process"); the quarantined one stays.
- 2026-12-08 `Foundation/IndexSet` (negative locations): the open point of the two lines above, `codable_decode_negative_location`, is settled: the oracle run of 2026-12-08 recorded the decode and `insert(integersIn:)` of location -1 with lengths 0 to 65 (a range from -1 adds 63 alone) and ended the process for locations -2 and -64, and the implementation follows that rule (memo, "Negative locations and lengths" and "Ended the process"); the later oracle runs of 2026-12-08 recorded ranges from -1 that end past 64, ranges from below -1 that end at 0 or above, and `insert(-1)` (memo, "Negative locations and lengths"); with the goldens of the fourth run, `make conform FILTER=Foundation/IndexSet` on the target, 335 of 348 PASS (12 NO_GOLDEN, the probes of "Ended the process"; 1 QUARANTINED, `codable_json_key_order`), as the memo records. Still open, with no golden (memo, "Not probed"): the bridged `NSIndexSet` of a set that holds a negative integer; which of the five inputs that ended the process with no precondition bounding them (a range inserted into a set holding a negative integer, touching it or apart from it, and `remove(integersIn:)` and `shift(startingAt:by:)` on a set of one negative range) is the cause, so the implementation does not trap on them; `integerLessThan(-5)` and `integerGreaterThanOrEqualTo(-5)` on a set of non-negative members; `integerGreaterThan(Int.max - 1)`; `remove(integersIn: Int.min..<1)`; and the key order of the encoded form without `.sortedKeys`. Since 2026-12-11 no probe of the area is without a golden but the quarantined one: the 12 are removed, and so are the four replacements that had no golden either, which add four inputs to the five above that the implementation does not trap on (memo, "Corrections of the probes that end the process"); 342 of 343 public probes PASS (1 QUARANTINED). Seven public probes of `==` and the hash of sets holding -1 were added the same day and have goldens; the implementation follows them (349 of 350 PASS, 1 QUARANTINED), and the pairs of sets they do not settle are in the memo under "Equality and hash of sets holding a negative integer".
- The oracle's three simulator runs disagreed on the full JSON string from the default encoder in `Foundation/IndexSet/codable_json_key_order`. The probe was discarded under §7.2. Its replacement, `codable_json_default_encoding`, records object keys, range values in array order, and byte count on the original input. The oracle recorded a golden for the replacement. See the [IndexSet memo](spec/Foundation/IndexSet.md#not-probed).
- 2026-12-08 `Foundation/NSIndexSet` (implemented, not listed): `NSIndexSet`, `NSMutableIndexSet`, `NSIndexSetIterator` and the bridge are implemented under `Sources/Foundation/IndexSets/`; the area is not in `conformance/TARGET_AREAS.txt`, so its probes are still judged against the toolchain's Foundation (the 27 FAILs above). `init(coder:)` and `encode(with:)` are declared and trap with `nashiUnimplemented` (their type `NSCoder` is declared as the class alone, without members, until `Foundation/NSCoding`). Built for the target with the line added in the worktree only, 277 of 283 public probes pass (2026-12-08): `b6_any_array_to_indexset`, `b8_array_to_indexsets`, `b8_indexset_in_array`, `p2_vs_array` do not build there (`NSArray(array:)` and `NSArray.firstObject`, `Foundation/NSArray`), `compile_NSIndexSet_getIndexes_maxCount_inIndexRange` does not build there (it spells `NSRangePointer`, an alias with no `api-docs` entry, so the target does not declare it), and `s6_concurrent_indexes` is quarantined. The choices no golden settles are under "Not probed" of the memo; listing the area is the line `Foundation/NSIndexSetImplementation`.
- 2026-12-12 `Foundation/NSIndexSet` (on the target). The coding members are implemented and the area is listed in `conformance/TARGET_AREAS.txt`. With `NSArray` and `NSRangePointer` available, `make conform FILTER=Foundation/NSIndexSet` reported 283/284 PASS (1 QUARANTINED). The earlier build failures are resolved. The later coding baseline discarded the quarantined `s6_concurrent_indexes`. See the [memo](spec/Foundation/NSIndexSet.md#on-the-target) for the limits of the archive observations.
- 2026-12-08 `Foundation/NSOrderedSet` (baseline; 453 public probe files, all with goldens, after the oracle's second run; its third run changed no public golden and the Linux results below held): every public probe has a golden, and 58 public probes are FAIL or TRAP on Linux against the toolchain's Foundation, as `make conform FILTER=Foundation/NSOrderedSet` printed on the item branch (395 of 453 PASS; one of the 58, `v6_swift_set_of_both`, passed 3 of 6 single runs, because the `hash` of an `NSOrderedSet` and of an equal `NSMutableOrderedSet` differ on Linux (`v5_hash_immutable_mutable`) and Swift's per-process hash seed then decides whether the `Set` keeps both), by the first letter of the memo item: compile 5, b 2, c 2, e 3, m 11, p 2, q 5, s 2, t 19, v 4, w 3 (`t` the descriptions; `compile` the five that do not build: `NSFastEnumeration` and `NSFastEnumerationIterator` are not declared, and `description(withLocale:)` takes `Locale?` where the page has `Any?`). Two are TRAP (signal 4): `m15_subscript_set_append` and `w4_minus_self`; three more do not finish: `m13_replace_in_1_2_delete` (signal 11), `w3_intersect` and `w4_intersect_empty` (past the 10-second limit); the other 53 are FAIL. The ids: `b2_tens_insertion_only`, `b2_tens_no_options`, `c2_array_duplicates`, `c2_array_which_object_kept`, `compile_NSMutableOrderedSet_conforms_nsfastenumeration`, `compile_NSOrderedSet_conforms_nsfastenumeration`, `compile_NSOrderedSet_description_withLocale`, `compile_NSOrderedSet_description_withLocale_indent`, `compile_NSOrderedSet_makeIterator`, `e5_underestimated_count_1`, `e5_underestimated_count_3`, `e6_add_inside_enumerate`, `m11_replace_with_equal_mutable_string`, `m11_replace_with_member_elsewhere`, `m12_replace_objects_at_member_elsewhere`, `m13_replace_in_0_1_member_elsewhere`, `m13_replace_in_1_1_grows`, `m13_replace_in_1_2_delete`, `m13_replace_in_4_0_append`, `m14_set_object_member_elsewhere`, `m15_subscript_set_append`, `m15_subscript_set_member_elsewhere`, `m1_add_equal_mutable_string`, `p3_copy_members_identity`, `p3_mutablecopy_members_identity`, `q2_index_of_equal_mutable_string`, `q3_first_last_one_identity`, `q4_object_at_identity`, `q6_mutated_member_contains_new_text`, `q6_mutated_member_index_of_new_text`, `s2_reverse_two_pass`, `s2_seen_reverse`, `t1_description_immutable_empty`, `t1_description_immutable_nested`, `t1_description_immutable_numbers`, `t1_description_immutable_one`, `t1_description_immutable_two`, `t1_description_mutable_empty`, `t1_description_mutable_nested`, `t1_description_mutable_numbers`, `t1_description_mutable_one`, `t1_description_mutable_two`, `t2_description_locale_german`, `t2_description_locale_nil`, `t2_description_locale_posix`, `t3_description_indent_0`, `t3_description_indent_1`, `t3_description_indent_2`, `t4_debug_description_equal`, `t5_empty_string_member`, `t5_non_ascii_member`, `v5_hash_changes_after_add`, `v5_hash_immutable_mutable`, `v5_hash_other_order`, `v6_swift_set_of_both`, `w3_intersect`, `w4_intersect_empty`, `w4_minus_self`. They are the probes of the area `conformance/PASSING.txt` does not list; queued as the implementing line `Foundation/NSOrderedSetImplementation`.
- 2026-11-24 `Foundation/IndexSet`, `Foundation/URLComponents`: probes that record several values under one id, and compile probes that cannot tell a `Range<Int>` overload from the generic one or verify `@discardableResult`, were kept as they are (cycle 11).

- 2026-11-24 `Foundation/NumberFormatter`, `Foundation/JSONDecoder`: behaviors only a holdout probe observes, reported out of scope by the fixers and left open (R60): `multiplier` under a per mille pattern; assigning nil to `perMillSymbol`, `currencyGroupingSeparator`, `positiveSuffix`.
- 2026-12-08 `Foundation/JSONEncoder` (on the target): listed in `conformance/TARGET_AREAS.txt`; the two public probes of the 2026-11-25 count, `date_set_and_read_back` and `date_read_back_formatter`, build and pass on the target, where `DateEncodingStrategy.formatted(_:)` is declared (ADR-0091); `make conform FILTER=Foundation/JSONEncoder` printed `public 332/332 PASS`. `DateFormatter` answered then only what `docs/spec/Foundation/JSONEncoder.md` ("Implementation on the target") states; since `Foundation/DateFormatter` merged its class onto that one (ADR-0092) it is that area's implementation.
- 2026-12-08 `Foundation/CGFloat` (on the target): listed in `conformance/TARGET_AREAS.txt`; `make conform FILTER=Foundation/CGFloat` printed `public 201/203 PASS (2 FAIL)`. The two public probes `type_reflecting_name` and `type_reflecting_values` fail: the oracle records the module `CoreGraphics` in the qualified name (`CoreGraphics.CGFloat`, `Swift.Array<CoreGraphics.CGFloat>`), and Nashi declares the type in its module `Foundation` (`Foundation.CGFloat`). Matching it needs a module `CoreGraphics` that `Foundation` re-exports, with its own `api-docs` file (`docs/spec/Foundation/CGFloat.md`, "Implementation on the target"); reported for queuing as an item of its own. Settled 2026-12-18: the module declares `CoreGraphics.CGFloat` and Foundation re-exports it. `make conform FILTER=Foundation/CGFloat` reported 209/209 public probes and 10/10 regression cases passing.
- 2026-11-24 `Foundation/JSONEncoder`: `encode_struct_key_order_unsorted` was discarded after a quarantine (2026-11-25); no probe observes the order of unsorted keys, and the implementation may order them in any way the documentation permits.
- 2026-12-07 `Foundation/NSAttributedString` (baseline; 321 public probe files with goldens): 15 public probes FAIL on Linux against the toolchain's Foundation (`make conform FILTER=Foundation/NSAttributedString`, 306/321 PASS, none TRAP), by the first letter of the memo item: compile 2, m 1, u 10, x 2. They are `compile_NSAttributedString_EnumerationOptions_conforms_bitwisecopyable`, `compile_NSMutableAttributedString_addAttributes_range` (the toolchain declares no default for the dictionary), `m9_mutable_string_keeps_attributes`, `u11_equal_structs` (the host ended by signal 4), `u24_hash_equal_strings`, `u24_hash_with_without_attribute`, `u35_mutable_string_delete`, `u35_mutable_string_identity`, `u35_mutable_string_insert` and `u35_mutable_string_replace` (both ended by signal 11), `u39_describing`, `u39_interpolation`, `u39_reflecting` (the text of a key), `x1_attributes_empty_index0` (ended by signal 11) and `x2_limit_empty_at_end`. Owed by the later implementing line `Foundation/NSAttributedString`.
- 2026-12-07 `Foundation/NSAttributedString`: the type alias `NSAttributedStringKey` has no documentation page (only Apple's OSS swift-corelibs-foundation declares it), so it has no `api-docs` entry and no probe; `docs/spec/Foundation/NSAttributedString.md`, "Out of scope".
- `Foundation/NSAttributedString` archive key order (`docs/spec/Foundation/NSAttributedString.md`, W16). Three simulator runs disagreed on the emitted object table and reference order for each original public probe. The original quarantined probes were discarded. The four public replacement probes have oracle goldens for the resolved key–value associations, and emitted order remains unspecified.

## Combine

- 2026-12-14 `Combine/FoundationIntegration`: `run_loop_immediate_common_mode`, `run_loop_dated_common_mode` and `run_loop_repeating_common_mode` register a custom common run-loop mode through `CFRunLoopAddCommonMode` of the `CoreFoundation` module, which the target lacks; Foundation has no public API that adds a mode to the common set, so the three probes fail to compile on the target and stay unskipped and unedited (memo R25). They are a known gap of the missing module, not a finding to raise again.
- 2026-12-14 `Combine/FoundationIntegration`: members with no documentation page, declared from Apple's OSS (the Darwin overlays at `swift-5.2-RELEASE`) as the only source: `DispatchQueue.SchedulerTimeType.Stride` with all its members, `DispatchQueue.now`, `minimumTolerance` and the three `schedule` methods, the `Output`, `Failure`, `receive(subscriber:)` and `connect()` of `Timer.TimerPublisher`, `receive(subscriber:)` and `==` of `NotificationCenter.Publisher`, `Output`, `Failure`, `receive(subscriber:)` and `==` of `NSObject.KeyValueObservingPublisher`, the protocol `_KeyValueCodingAndObservingPublishing`, and the stride conversions and operators of `OperationQueue.SchedulerTimeType.Stride`. See the runtime results in `docs/spec/Combine/FoundationIntegration.md` for the behavior the simulator recorded.
- 2026-11-29 `Combine/AsyncValues` (cycles 38 and 39, 9 open): no golden decides an element beyond the demand of the throwing iterator (Nashi traps), a kept failure after a task's cancel (memo C3 to C5, R63).
- 2026-11-29 `Combine/Sequence` (cycle 41, 6 open): the trap of `Optional.Publisher.output(in:)` from an end of `Int.max - 1` is the edge of the crashed inputs; no golden bounds it from below.
- 2026-11-29 `Combine/Buffering` (cycle 37, 7 open): no golden decides a completion after a cancel inside `receive(_:)` or a failure inside the buffer's first request; `dropOldest` trap queued (R64).
- 2026-11-29 `Combine/Debugging` (cycle 36, five open): no golden decides a subscription handed to `handleEvents` or `print` after a completion or a cancel, a completion before any subscription, or the description of `Subscriptions.empty` (Nashi answers "Empty"); the oracle's diagnostic for `HandleEvents.init` without `receiveRequest:` is not on record.
- 2026-11-29 `Combine/Future` (cycle 35, seven open): no golden decides a settled future's hold on a waiting subscriber without demand, a promise called inside `receive(subscription:)`, or `request(.none)` after a cancel or a delivery (Nashi traps); memo items D5, F34 (R63).
- 2026-11-29 `Combine/Connectable` (cycle 34, seven open): no golden decides a cancel during `connect()` of `autoconnect()`, a `multicast` closure reaching its publisher, the mirror children of a `PassthroughSubject` subscription, or that `Autoconnect` cannot be subclassed; the memo keeps "Unspecified" items as worded before the run (R63).
- 2026-11-28 `Combine/Timing` (cycle 33, four open): the five subscriptions answer made-up descriptions; no golden separates subscription from first element in `throttle`, or decides a request or cancel between an upstream's completion and its delivery.
- 2026-11-28 `Combine/Schedulers` (cycle 31, five open): no golden observes `Stride.seconds(_:)` of a non-finite `Double`, or a completion before the subscription through `receive(on:)`.
- 2026-11-28 `Combine/ErrorHandling` (cycle 31, eight open): the traps of `catch`, `tryCatch` and `retry` hold in states no golden observes (after `cancel()`, after the end, a second failure before the handover).
- 2026-11-29 `flatMap` (cycle 40, s234): the simulator's order among inner publishers under `request(.unlimited)` varied between runs; Nashi takes creation order.
- 2026-11-28 `Combine/Flattening` (cycle 29, six open): no probe settles a finite-to-unlimited request of `flatMap` with inner publishers active, a late hand-over in `switchToLatest` after a failure or cancel, or `request(.none)` after the end; the memo says how holdout probes derive from public ones (R56).
- 2026-11-28 `Combine/Combining` (cycle 28, five open): no golden decides an element of `combineLatest` or `zip` after its own `.finished`, a `.finished` of `merge` after a failure, or an early end in `zip`; `combine_latest_same_subject` was discarded (cycle 34).
- 2026-11-27 `Combine/SequenceOperators` (cycle 27, four open): no golden decides `drop(untilOutputFrom:)` whose second publisher ends inside its subscription, `output` after a cancel or with an empty range above zero, or the identities of `prefix(untilOutputFrom:)` (three discarded, cycle 34).
- 2026-11-27 `Combine/Reducing` (cycle 26, five open): no golden decides a `try` closure that throws after it made the upstream finish, a cancel inside a deciding closure, or an overflowing request of `collect(_:)`.
- 2026-11-27 `Combine/Filtering` (cycle 24, five open): Nashi traps on a memo line alone where the simulator crashed (an element before the subscription to the `try` and `removeDuplicates` operators, `replaceError` without demand).
- 2026-11-26 `Combine/Mapping` (cycle 23): two `scan` probes were discarded (cycle 34), so no golden shows a second subscriber of `scan` that arrives after elements; `Just(x).map(\.name).upstream.output[keyPath:]` builds on Nashi and not with Xcode.
- 2026-11-26 `Combine/Published` (cycle 22, open): the publisher of an `ObservableObject` without published properties is kept in a table that is pruned only at 64 entries, so its subscribers outlive the deallocated object for an undetermined time.
- 2026-11-26 `Combine/Subjects` (cycle 21, open): no golden decides whether a subject asks a subscription sent after `.finished`, or after its only subscriber cancelled, for values, what `request(.none)` on a subject's subscription does.
- `docs/spec/Combine/Subjects.md` (cycle 22): eight wording findings open.
- 2026-11-26 `Combine/Sink` (cycle 20, open): `request(.none)` on the subscription of `Just` has no golden and Nashi traps there in every state (queued, R64); mirrors, release after the end and a racing `cancel()` are unprobed.
- 2026-11-25 `Combine/Protocols` (cycle 19, open): no probe observes `Subscribers.Demand` below zero and Nashi traps there, against the pages that say `max(0)`; queued (R64).


## Foundation/String

`make conform FILTER=Foundation/String` reported **1010/1132 PASS (122 FAIL)** on the Nashi target. None of the 496 probes listed for this area in `conformance/PASSING.txt` appeared among the failures. The enabled failures below are general text differences under ADR-0155 and ADR-0156.

- `canBeConverted(to:)`. Legacy encoding repertoire and decomposed inputs.

  - `canBeConverted_boundaries_variant`
  - `canBeConverted_euc_jp_kana`
  - `canBeConverted_japanese_euc_symbols`
  - `canBeConverted_japanese_euc_values`

- `caseInsensitiveCompare(_:)`. Vendored unlocalized ordering of an umlaut relative to Z.

  - `caseInsensitiveCompare_umlaut_before_z`

- `String.init(bytes:encoding:)`. Vendored Mac Roman byte mappings.

  - `macOSRoman_decode_single_bytes`

- `String.init(data:encoding:)` and `String.init(bytes:encoding:)`. ICU EUC-JP byte mappings and code sets.

  - `data_euc_mixed_sequence`
  - `euc_jp_decode_code_set_3_lead_a1_cf`
  - `euc_jp_decode_code_set_3_lead_d0_fe`
  - `euc_jp_decode_pairs_full_00_1f`
  - `euc_jp_decode_pairs_full_20_3f`
  - `euc_jp_decode_pairs_full_40_5f`
  - `euc_jp_decode_pairs_full_60_7f`
  - `euc_jp_decode_pairs_full_80_9f`
  - `euc_jp_decode_pairs_full_a0_bf`
  - `euc_jp_decode_pairs_full_c0_df`
  - `euc_jp_decode_pairs_full_e0_ff`
  - `euc_jp_decode_pairs_lead_8e`
  - `euc_jp_decode_pairs_lead_a1_cf`
  - `euc_jp_decode_pairs_lead_d0_fe`
  - `euc_jp_decode_single_bytes`
  - `euc_jp_decode_slices_alternate_trails`
  - `init_data_euc_jp_code_set_3`

- `data(using:allowLossyConversion:)`. ICU Japanese encoding mappings, mark handling, and lossy substitutions.

  - `data_japanese_euc_spacing_voicing_slices`
  - `data_japanese_hiragana_voicing_runs`
  - `data_japanese_lossy_long_leading_mark_runs`
  - `data_japanese_lossy_mark_boundaries`
  - `data_japanese_lossy_starter_mark_collapse`
  - `data_lossy_euc_jp`
  - `data_lossy_shift_jis`
  - `data_shift_jis_lossy_halfwidth_mark_receivers`
  - `data_shift_jis_lossy_repeated_halfwidth_mark_receivers`
  - `data_shift_jis_lossy_standalone_fullwidth_mark_receivers`
  - `data_shift_jis_lossy_unvoiceable_halfwidth_mark_receivers`
  - `data_slice_japanese_encodings`
  - `euc_jp_encode_scalars_0000_00ff`
  - `euc_jp_encode_scalars_0100_2fff`
  - `euc_jp_encode_scalars_3000_30ff`
  - `euc_jp_encode_scalars_3100_9fff`
  - `euc_jp_encode_scalars_a000_ffff`
  - `shift_jis_encode_scalars_0000_00ff`
  - `shift_jis_encode_scalars_0100_2fff`
  - `shift_jis_encode_scalars_3000_30ff`
  - `shift_jis_encode_scalars_3100_9fff`
  - `shift_jis_encode_scalars_a000_ffff`

- `String.init(format:locale:...)` and `Locale` separator properties. ICU number symbols, grouping widths, and numbering overrides. For Swiss French, the target ICU supplies a comma and U+202F for the default and Swiss region override. The oracle records a period and U+2019. With explicit Latin numbering, the oracle records nil separator properties.

  - `format_locale_default_non_latin_override`
  - `format_locale_explicit_latin_hex_float`
  - `format_locale_explicit_latin_narrow`
  - `format_locale_explicit_latin_padding`
  - `format_locale_grouping_swiss_general`
  - `format_locale_grouping_swiss_latin_numbering`
  - `format_locale_grouping_swiss_region_override`
  - `format_locale_grouping_swiss_scientific`
  - `format_locale_grouping_swiss_unsigned`
  - `format_locale_grouping_swiss_zero_fixed`
  - `format_locale_integer_grouping_swiss`
  - `format_locale_swiss_french_separators`
  - `format_locale_swiss_separators_french`
  - `format_locale_symbols_domain_3`
  - `format_locale_symbols_explicit_latin`
  - `format_locale_symbols_numbering_systems`

- `String.init(data:encoding:)` and `String.init(bytes:encoding:)`. ICU Shift JIS byte mappings and extension repertoire.

  - `init_data_shift_jis_extensions`
  - `shift_jis_decode_pairs_full_00_1f`
  - `shift_jis_decode_pairs_full_20_3f`
  - `shift_jis_decode_pairs_full_40_5f`
  - `shift_jis_decode_pairs_full_60_7f`
  - `shift_jis_decode_pairs_full_80_9f`
  - `shift_jis_decode_pairs_full_a0_bf`
  - `shift_jis_decode_pairs_full_c0_df`
  - `shift_jis_decode_pairs_full_e0_ff`
  - `shift_jis_decode_pairs_lead_81_9f`
  - `shift_jis_decode_pairs_lead_e0_fc`
  - `shift_jis_decode_single_bytes`

- `range(of:options:range:locale:)`. ICU regex matching, grapheme boundaries, canonical equivalence, or split search ranges.

  - `range_regex_anchored_diacritic_substring`
  - `range_regex_anchored_split_grapheme_backwards`
  - `range_regex_composed_literal_vs_decomposed`
  - `range_regex_equivalent_class_case_setting_inside_grapheme`
  - `range_regex_equivalent_class_icu_only_subject`
  - `range_regex_equivalent_class_range_inside_grapheme`
  - `range_regex_equivalent_mark_order_inside_grapheme`
  - `range_regex_explicit_locale_grapheme_end`
  - `range_regex_explicit_locale_inside_grapheme_word_boundary`
  - `range_regex_folding_slice_unanchored`
  - `range_regex_icu_only_backwards_split_surrogate`
  - `range_regex_locale_turkish_i_subrange`
  - `range_regex_option_literal_numeric_forced`
  - `range_regex_set_intersection_slice`
  - `range_regex_set_intersection_split_lookahead_english`
  - `range_regex_set_intersection_split_lookahead_turkish`
  - `range_regex_substring_dot_grapheme`
  - `range_regex_substring_precomposed_pattern`
  - `range_regex_word_boundary_apostrophe_slice`

- `range(of:options:range:locale:)` and `replacingOccurrences(of:with:options:range:)`. ICU regex word boundaries in combining text and split ranges.

  - `range_regex_replacing_word_boundary_combining_adjacent`
  - `range_regex_replacing_word_boundary_split_supplementary_mark`

- `data(using:allowLossyConversion:)`. Legacy encoding repertoire, combining sequences, loss bytes and non-lossy ASCII receiver behavior. For the stacked-mark cases below, the target emits bytes where the oracle records nil. Other combining-mark cases differ in substitution count or encoded byte values. The remaining Windows-1252 sweep counts scalars accepted through strict ICU conversion or canonical composition, including scalars that ICU drops as ignorable.

  - `data_ascii_lossy_receivers`
  - `data_ascii_lossy_receivers_combining`
  - `data_lossy_composed_outside_latin_isoLatin1`
  - `data_lossy_composed_outside_latin_macRoman`
  - `data_lossy_composed_outside_latin_windows1252`
  - `data_lossy_composed_then_musical_mark_isoLatin1`
  - `data_lossy_composed_then_musical_mark_macRoman`
  - `data_lossy_composed_then_musical_mark_windows1252`
  - `data_lossy_composed_then_overline_macRoman`
  - `data_lossy_composed_then_sheva_macRoman`
  - `data_lossy_mac_roman`
  - `data_lossy_stacked_acute_isoLatin1`
  - `data_lossy_stacked_acute_macRoman`
  - `data_lossy_stacked_acute_windows1252`
  - `data_lossy_stacked_diaeresis_acute_isoLatin1`
  - `data_lossy_stacked_diaeresis_acute_macRoman`
  - `data_lossy_stacked_diaeresis_acute_windows1252`
  - `data_mac_roman`
  - `data_mac_roman_lossy_receivers`
  - `data_mac_roman_precomposed`
  - `data_non_lossy_ascii_receivers`
  - `data_non_lossy_ascii_receivers_ascii`
  - `data_non_lossy_ascii_receivers_controls_marks`
  - `data_non_lossy_ascii_receivers_latin1_marks`
  - `macOSRoman_encode_scalars_0000_02ff`
  - `macOSRoman_encode_scalars_0300_ffff`
  - `windows_1252_encode_scalars_0300_ffff`

- `data(using:allowLossyConversion:)`. Non-lossy ASCII receiver dispatch. The tested slice and generic receivers return nil in strict mode and emit fewer bytes in lossy mode.

  - `lengthOfBytes_non_lossy_ascii_receivers`

## Foundation on the target (for `M4/probe-stage-on-target`)

- 2026-12-14 `Foundation/UserDefaults`: the application storage probes establish which
  files expose the synchronized value during the writer launch. An oracle writer and fresh
  reader in the same sandbox are still needed to establish cross-launch behavior (ADR-0222).
  The full `dictionaryRepresentation()` inventory of host-supplied keys and types varied across
  three simulator runs (UserDefaults memo U18). The inventory probe was discarded after quarantine.
  The controlled domain union remains covered by `dictionary_union`. Any revised observation
  must match exactly across three simulator runs before it can supply a golden (§7.2).

- 2026-12-14 `Foundation/NSItemProvider` (on the target). The focused judge reported
  234 of 236 public probes passing, with the two payload traps below. See the oracle
  observations in `docs/spec/Foundation/NSItemProvider.md`.
  Scope (item goal): the payloads that `NSAttributedString` and `NSUserActivity` write and
  read as item-provider objects (rich text, RTFD, HTML, web archive and UIKit archive data of an
  attributed string; the archive of an activity) are document formats of those types and not
  this area's. Their type-identifier lists and `canLoadObject(ofClass:)` are implemented;
  producing or reading such a payload is `nashiUnimplemented`. The public probes
  `Foundation/NSItemProvider/attributed_protocol_round_trip` and
  `Foundation/NSItemProvider/activity_protocol_round_trip` need such a payload and stay failing,
  unskipped and unedited, until the `NSAttributedString` and `NSUserActivity` areas implement
  the formats; no further probe of these payloads is written or asked for in this area.
  Filename tags and type ancestry come from the table of system-declared types in Apple's
  documentation (ADR-0223), not from the full registry of the simulator. An identifier or
  extension outside the table is answered as the goldens show for an undeclared one: a
  dynamic identifier for the extension, and conformance only to itself. Where the simulator
  declares more than the documentation lists, the answer can differ. See the memo's
  “Type declarations and registry coverage.”

- 2026-12-14 `Foundation/Bundle` (listed in `conformance/TARGET_AREAS.txt`): the public probe `class_bundle_uikit_identifier` names `UIView`, which Nashi's UIKit declares in M5; it stays unchanged and fails to compile on the target until then, and every other public probe of the area is expected to pass there. Its golden records the identifier `com.apple.UIKitCore` (memo A-C9).
- 2026-11-30 `M4/foundation-value-types` (ADR-0041): Nashi's `Foundation` for the target now exports swift-foundation (`Data`, `Date`, `URL`, `URLComponents`, `TimeZone`, `Locale`, `Calendar`, `JSONEncoder`, `JSONDecoder`, the property-list coders, `UUID`, `Decimal`, `IndexPath`, `AttributedString`, the format styles, `FileManager`, `ProcessInfo`) and the C library. Not yet provided, each checked by compiling `import Foundation` and the name for the target:
  - used by ProbeKit, the probe host or the oracle host core: `RunLoop`, `Timer`, `FileHandle`, `NSNumber`, `NSLock` and `Thread` (both since `Foundation/Threading`, cycle 61), `NSNull`, `NSTimeZone`, `NSDictionary`, `JSONSerialization`, `NSStringFromClass`, `Bundle`, and `DispatchTime` (the target has the module `Dispatch` since `M4/target-module-dispatch`, main `791f8d61`, and `Foundation` exports it since `Foundation/Threading`, cycle 61);
  - value-type areas of M1 that swift-foundation does not hold (they are in swift-corelibs-foundation): `NumberFormatter`, `DateFormatter`, `ISO8601DateFormatter` and the other `Formatter` classes, `IndexSet`, `Measurement` and the units, `CharacterSet` and the `String` members that take one, `Notification`, `URLResourceValues`;
  - the other classes of the Objective-C layer (`NSData`, `NSDate`, `NSURL`, `NSError`, `NSValue`, `NSSet`, the mutable classes, coders, predicates, `UserDefaults`, `Process`, `URLSession`), and with them every bridge between a value type and its class (`Data as NSData`).
  - open for the planner, at the latest at the completion check of M4: `UserDefaults`, `Bundle`, `JSONSerialization`, `URLSession` and what `FileManager` and `Timer` lack have no line in `BACKLOG.md`; whether the references that M4 must cover (PROMPT.md §9.1) include them is not decided.
- `Foundation/URL` is listed for the target (see `docs/spec/Foundation/URL.md`, "State on the target"). `URL.customPlaygroundQuickLook` is declared as an unimplemented trap (`Sources/Foundation/URL/URLQuickLook.swift`). A file URL holds and hands the C library the decomposed text, as the oracle shows (`init_filePath_non_ascii`, `withUnsafeFileSystemRepresentation_file_encoded_non_ascii`), so `Data(contentsOf:)`, a move and `checkResourceIsDirectory` through a URL do not find a file whose name the Linux file system stores composed (iOS file systems compare names after normalization); so does `moveItem(atPath:toPath:)`, which upstream makes file URLs of its paths; a path string reaches it as written, `createFile(atPath:contents:attributes:)` among them (ADR-0090; the ValueTypes program of `Sources/Foundation/ValueTypes/Tests` makes, finds, reads and removes one).
- 2026-12-08 `Foundation/JSONDecoder` (ADR-0091; listed in `conformance/TARGET_AREAS.txt` and judged on the target; 462 public probes, each with a golden except one awaiting the oracle): the one `JSONDecoder` is swift-foundation's class, whose case `formatted(_:)` and its branch are compiled under `NASHI_DATE_FORMATTER` (`ThirdParty/swift-foundation/README.md`, `json-date-formatter`); its payload is the one `DateFormatter`, compiled into FoundationEssentials from `Sources/Foundation/ValueTypes/Essentials/` whose members `Foundation/DateFormatter` implements (ADR-0092); what the parse leaves open is in `docs/spec/Foundation/JSONDecoder.md`, "What Nashi implements". `Decimal` is the C structure `NSDecimal` and `CocoaError` bridges to an `NSError` of the Cocoa domain with its code and user info (README `jsondecoder-framework-build`). The probes are judged on the target, not against the toolchain's Foundation of the Linux baseline, which lacks `formatted(_:)` outside Apple's framework build, the underlying error, and `NSDecimal`; the probes that fail there are judged on the target alone.
- 2026-11-30 the same unit, differences from iOS that the build has: a type of swift-foundation describes itself with its module (`FoundationEssentials.Data`; the Linux baseline does the same; since 2026-12-08 FoundationEssentials' types say `Foundation`, see `Foundation/Data` below); `#Predicate`, `#Expression` and `#bundle` are declared and have no plugin; `URL.homeDirectory` and the current time zone take the branches upstream gives the simulator; ICU is the official toolchain's library, not built from the pinned sources; x86_64 is untried.
- 2026-12-08 `Foundation/Data` (ADR-0087; listed in `conformance/TARGET_AREAS.txt`): FoundationEssentials is compiled with the ABI name `Foundation` (the memo's N10), without its own `NotificationCenter`; the types of FoundationInternationalization still describe themselves with that module. `withUnsafeMutableBytes(_:)` on the only value made from an `NSData` of more than 14 bytes writes into the reference's bytes, as the iOS goldens record (N15); the C names of the five option sets (`NSDataReadingOptions`, ...) are visible to Swift; a write to a value read with `.alwaysMapped` or `.mappedIfSafe` from a file of more than 14 bytes ends the process (no golden decides it, N13).
- 2026-12-02 `Foundation/RunLoop` (merged in cycle 51, listed in `conformance/TARGET_AREAS.txt` and judged on the target), what the unit left open:
  - toolchain: `withVaList` and `CVaListPointer` cannot be handed to the C library on the target. The standard library lays a variable argument list out as iOS does (`os(iOS)` is true) and glibc reads it as Linux does, so `vsnprintf` and its like crash. `String(format:)` goes around it (`Sources/Foundation/Bridge/StringFormatSupport.m`); nothing else may use the two until the toolchain is changed, and no test of `toolchain/tests` holds it.
  - toolchain: the driver still does not link the Blocks runtime (`toolchain/README.md`, "Left open"); `Sources/ObjCRuntime/build-frameworks` names it for `Foundation`.
  - `RunLoop.getCFRunLoop()` and the two members of `Timer` that take an `NSInvocation` are unimplemented traps; `CFRunLoop` and `NSInvocation` are names without a member. `Port` has no members for signaling the run loop. No member that names `Date` or `RunLoop.Mode` has a selector (`docs/spec/Foundation/RunLoop.md`, "Selectors").
  - Without Foundation loaded all four `NSObject` description methods trap. `String(format:locale:)` uses the locale for numeric conversions and passes it to objects that provide a localized description for `%@` (`docs/spec/Foundation/String.md`, X4, and `docs/spec/Foundation/NSString.md`, H19 and H22–H24).
  - The six original public probes disagreed across three simulator runs and were discarded under §7.2. Their replacements record callback effects and returned dates after making the timers overdue, and check the next repeating fire date against the creation or assignment window shifted by one interval. The oracle recorded goldens for all six replacements. See [the RunLoop memo](spec/Foundation/RunLoop.md#answered-by-the-oracle-run) for the observations and the official Core Foundation source basis for Nashi's timer behavior.
- 2026-12-06 `Foundation/Threading` (cycle 61): `m1_main_properties` fails on the target in `underlying_is_main`, because the overlay of Dispatch (`DispatchQueue.main` in swift-corelibs-libdispatch `src/swift/Queue.swift`) makes a new object at every read; a change of the toolchain's overlay (one object for the main queue) settles it. No KVO of the state properties of `Operation`: a queue and `waitUntilFinished()` read the `isFinished` of an operation that finishes after its `start()` returns again at every change and at least every hundredth of a second.
- `Foundation/ThreadingQuarantined`: The oracle reported “3 runs did not agree” for both original grouped priority probes, `a4_priority_mapping_gap` and `a5_priority_instance_gap`. The quarantined originals were discarded through `tools/conform --discard`. Their replacements, `a4_priority_mapping_observed_steps` and `a5_priority_instance_observed_steps`, keep all ten inputs on each route. Public single-input probes lack 0.06 and 0.08 on both routes. The grouped replacements record the observed step for each input outside step 4, with null for a missing read, and one unexpected-result Bool per step-4 input as in [Threading memo S4](spec/Foundation/Threading.md#s-steps-4-and-5-of-the-priority-scale-cycle-63). That flag is false if the deadline passes without an unexpected result. S4 rules out recording step-4 completion or actual readback after earlier oracle disagreements ([ADR-0059](../DECISIONS.md)). Both replacements received goldens after three matching oracle runs under PROMPT.md §7.2. Step-4 completion and actual readback remain unresolved.
- 2026-12-06 `M4/target-carries-nsdictionary-sources` (cycle 60, main `752327d4`), review points not must-fix: a block or `for`-`in` enumeration of an `NSMutableDictionary` that the body mutates reads a freed or shrunk table instead of trapping; `objectsForKeys:notFoundMarker:` takes a nil marker; `init(capacity:)` allocates the full size eagerly and a failed allocation aborts without an API name; `init(coder:)`, `encode(with:)` and `supportsSecureCoding` are not declared (no `NSCoder` on the target); the Objective-C header has no class factories (an `@{}` literal does not build), no `getObjects:andKeys:count:`, and `keysSortedByValue`/`keysOfEntries` exist only in Swift; `description` sorts string keys with an insertion sort (quadratic).
- 2026-12-08 `Foundation/Calendar` (spec for the target): `NSCalendar` is declared by type only with `copy(with:)`, and `Calendar`'s conformance to `ReferenceConvertible` with its four bridging requirements, every body a trap (swift-foundation compiles them only in the framework build); the other members of `NSCalendar` and its coding conformances are not declared. The 23 public probes that fail against the toolchain's Foundation (the descriptions of a calendar in the "UTC" zone, `isRepeatedDay` of a Chinese calendar, and the components and ranges of ten of the iOS 26 identifiers) and what their goldens record are in `docs/spec/Foundation/Calendar.md`, "Answered by the oracle".
- 2026-12-08 `Foundation/Calendar` (implementation on the target, listed in `conformance/TARGET_AREAS.txt`): 928 of 949 public probes pass on the target. Three changes to swift-foundation for the toolchain's ICU (`ThirdParty/swift-foundation/README.md`, change 4): a GMT-offset zone describes itself as its identifier, ICU calendars without repeated days answer `isRepeatedDay` false, and `.vietnamese` opens ICU's Chinese calendar. The 21 probes of the nine Hindu identifiers (`bangla`, `gujarati`, `kannada`, `malayalam`, `marathi`, `odia`, `tamil`, `telugu`, `vikram`) still fail: the toolchain's ICU computes one generic lunisolar and one generic solar calendar for them, with no repeated-day field and no limits, and a Nashi implementation of each region's calendar is needed (memo, "Left open on the target"); the five lunisolar ones answer `isRepeatedDay` nil. `NSCalendar` and the bridge are still traps.
- 2026-12-08 `Foundation/Calendar` (Hindu calendars, ADR-0083): 988 of 989 public probes pass on the target. The nine Hindu identifiers are computed by Nashi's adaptation of the ICU of iOS (apple-oss-distributions/ICU ICU-76142.2: `hinducal.cpp`, `astro.cpp`, `calendar.cpp`), driven through `_CalendarICU` (change 5 of `ThirdParty/swift-foundation/README.md`); a fixed-offset zone made from seconds describes itself as `GMT (<offset>)`; `.vietnamese` formats with the Chinese symbols. Update 2026-12-13 (`Foundation/CalendarVietnamese`) — `.vietnamese` now uses the same engine with the astronomy and calendar rules of Apple's ICU (`vietnamesecal.cpp`, `chnsecal.cpp`, `astro.cpp`, memo "Left open on the target"). `DateFormatter` still formats the Hindu calendars with the toolchain's ICU.
- 2026-12-08 `Foundation/DateFormatter` (implementation on the target, listed in `conformance/TARGET_AREAS.txt`): the formatter makes an ICU date format of the toolchain's ICU as swift-corelibs-foundation's CFDateFormatter does (memo, "Implementation"); the class is the one `DateFormatter` of the target, compiled into FoundationEssentials beside `JSONEncoder` and `JSONDecoder` (ADR-0092). On 2026-12-14, `make conform FILTER=Foundation/DateFormatter` reported 496 of 496 public probes passing, including the normalized archive layout. Keyed archives use the observed `NS.attributes` dictionary. Non-keyed coding ends the process, as observed on the oracle. The object `getObjectValue(_:for:range:)` stores is the `Date` bridged to the target's `NSDate`. A calendar the toolchain's ICU does not list (`.vietnamese`) traps, and the Hindu calendars are formatted by the toolchain's ICU, not by the adaptation Foundation/Calendar uses.
- 2026-12-07 `Foundation/URLComponents` (spec for the target): `NSURLComponents` is declared as a type with `copy(with:)` only; its documented initializers and properties are not transcribed into `api-docs` (`membersTranscribed: false`). `NSURLQueryItem` lacks the documented `NSSecureCoding` conformance and `init(coder:)`. The bridging members of `URLComponents` and `URLQueryItem` have no probe, and the conversions between value and object have no behavior probe (`docs/spec/Foundation/URLComponents.md`, T1, N6); the new entries of the two classes have compile and behavior probes without goldens yet (U26), as have the full tables of the characters the decoded setters keep (U22).
- 2026-12-08 `Foundation/URLComponents` (listed in `conformance/TARGET_AREAS.txt`): `NSURLComponents` and `NSURLQueryItem` hold their value and declare only what `api-docs` transcribes (`init()`, `copy(with:)`, the item's initializer, `name` and `value`), plus `NSStringFromClass(_:)`, which reads the runtime's mangled name of a top-level Swift class as `Module.Class` and keeps every other mangled name, as the oracle does (memo A30). `NSURLComponents.init()` and `NSURLQueryItem.init(name:value:)` are the designated initializers, as `api-docs` declares them; an object made for exactly `NSURLComponents` or `NSURLQueryItem` gets the class `_NSSwiftURLComponents` (the Objective-C head allocates it, memo A33) or `_NSSwiftURLQueryItem` (`object_setClass`, the subclass adds no storage), as the oracle answers (memo A28); a program's own subclass keeps its class and its stored properties, by the inherited initializer or a designated one of its own that calls `super.init()` (memo N10, no golden). The copy of an object of a program's own subclass of `NSURLComponents` is `nashiUnimplemented`: the oracle answers an object that is no `NSURLComponents` and the golden does not say which, so `NSURLComponents_subclass_copy_type` traps (memo N9). The vendored table of the user and the password holds `:`, and the parser of `URL(string:)` ends the user at the first `:` (`ThirdParty/swift-foundation/README.md`, changes 7 and 8; memo A29). `NSURLQueryItem` still lacks `NSSecureCoding`.
- 2026-12-08 `Foundation/URLComponents` (`make conform FILTER=Foundation/URLComponents`: 313/321 PASS, 1 FAIL, 6 NO_GOLDEN, 1 TRAP): the FAIL is `NSURLQueryItem_subclass_copy_class_name`, whose golden holds the oracle host's module name `OracleHost` where the Linux host's is `ProbeStage`, so it passes only once the probe masks the module (memo N11); the TRAP is `NSURLComponents_subclass_copy_type`, the copy of a program's own subclass of `NSURLComponents`, which no golden says the class of (memo N9); the six without a golden are the subclass probes of memo N9 and N10.
- 2026-12-08 `Foundation/URLComponents` after the oracle's fifth run (`make conform FILTER=Foundation/URLComponents`: 314/321 PASS, 6 NO_GOLDEN, 1 TRAP): `NSURLQueryItem_subclass_copy_class_name` passes against its rewritten, masked golden; the TRAP `NSURLComponents_subclass_copy_type` (memo N9) and the six subclass probes without a golden (memo N9, N10) are as before, waiting for the oracle job's report of how they stop or their §7.2 quarantine.
- 2026-12-08 `Foundation/URLComponents` after the oracle's sixth run (`make conform FILTER=Foundation/URLComponents` before this change: 318/321 PASS, 1 FAIL, 1 NO_GOLDEN, 1 TRAP): the FAIL `NSURLQueryItem_subclass_override_convert` is answered by converting through the object's `name` and `value` (memo N13; not re-run here, the build passed the four-minute cap); the TRAP `NSURLComponents_subclass_copy_type` stays (memo N9), and `NSURLComponents_subclass_copy_null_reference` has no golden.
- 2026-12-08 `Foundation/URLComponents` after the conversion through `name` and `value` (`tools/conform --filter Foundation/URLComponents`: 319/321 PASS, 1 NO_GOLDEN, 1 TRAP): `NSURLQueryItem_subclass_override_convert` passes; the TRAP `NSURLComponents_subclass_copy_type` (memo N9: its golden records only what the copy is not) and `NSURLComponents_subclass_copy_null_reference` without a golden remain, each waiting for a golden that records what the copy of a program's own subclass of `NSURLComponents` is, or for the probe's §7.2 quarantine.
- 2026-12-08 `Foundation/URLComponents` (spec, T4): the initializers and properties of `NSURLComponents` are now transcribed into `api-docs` (32 entries, `compileProbe` null) and declared in an extension, every body `nashiUnimplemented`; they have no compile or behavior probe yet, and what no page states of them is U31 of `docs/spec/Foundation/URLComponents.md`. Being in an extension, they cannot be overridden by a program's subclass. `NSURLQueryItem` still lacks `NSSecureCoding` and `init(coder:)` (`membersTranscribed: false`).
- 2026-12-08 `Foundation/URLComponents` after the oracle's answer of the payload and nil-cast probes (`make conform FILTER=Foundation/URLComponents`: 326/327 PASS, 1 NO_GOLDEN): `NSURLComponents` is a class of Objective-C whose `copyWithZone:` returns nil for a program's own subclass (memo A33), and `StringProtocol.range(of:options:range:locale:)` takes `.backwards`; `NSURLComponents_subclass_copy_null_reference` has no golden, and which object `as? AnyObject` gives for the copy held as `Any` is not recorded (the target's is `NSNull`, memo N9).
- 2026-12-12 `Foundation/URLComponents` (rebased target implementation, ADR-0099). The concrete classes and value conversions are in `ThirdParty/swift-foundation/Sources/Foundation/URLComponentsBridging.swift`. The `url-userinfo-colon` change keeps colons in URL components while preserving the separate character sets used by `String`. Of 327 public probes, `NSURLComponents_subclass_copy_null_reference` still lacks a golden. The zero payload and type checks are consistent with returning nil from Objective-C (memo A33). The direct `AnyObject` bit pattern remains open (N9).
- 2026-12-12 `Foundation/URLComponents` (conditional cast to `NSURLComponents`). The revised `NSURLComponents_subclass_copy_null_reference` now has a golden. The copy held as `Any` fails a conditional cast to `NSURLComponents` (memo A33). That probe leaves both the class obtained by casting that value to `AnyObject` and the bits of a direct `AnyObject` result open (N9).
- 2026-12-12 `make conform FILTER=Foundation/URLComponents` reported **327/327 PASS** on the Nashi target. This closes the three toolchain gaps from 2026-11-25 (`compile_URLQueryItem_reference_type`, `user_set_encodes`, `password_set_encodes`) and includes the revised subclass copy probe. The additional `NSURLComponents` members and the conversion of a caller's subclass to `URLComponents` remain unimplemented and outside public probe coverage (memo U31 and N10).
- 2026-12-12 `make conform FILTER=Foundation/URLComponents` reported **329/329 PASS** on the Nashi target. The two new goldens show that storing an `NSURLComponents` subclass copy as `Any` and then casting with `as? AnyObject` yields an `NSNull` object with nonzero optional reference bits (memo A33). The reference bits of a direct `copy(with: nil) as AnyObject` remain unobserved (N9).
- 2026-12-12 `make conform FILTER=Foundation/URLComponents` reported **335/335 PASS** on the Nashi target. The six new goldens cover `NSURLQueryItem.description` for direct and bridged items, including the distinction between nil and empty values (memo A34). Only the target tests check the unmasked address and a copied item's description (N14).
- 2026-12-12 `make conform FILTER=Foundation/URLComponents` reported **371/371 PASS** on the Nashi target, including compilation and behavior of the additional `NSURLComponents` members (memo T4 and A31). The simulator recorded no values for two subclass conversions or the direct copy's reference bits (N9 and N10). The three probes were discarded.
- 2026-12-12 `make conform FILTER=Foundation/URLComponents` reported **391/391 PASS** on the Nashi target, including identity of an assigned integer port (memo A31). Both public URL initializer compile probes use `url:`. The oracle compiler's response to `URL:` remains open (N15).
- 2026-12-12 `make conform FILTER=Foundation/URLComponents` reported **393/393 PASS** on the Nashi target. The two additional probes check repeated reads of a Boolean assignment and a parsed port (memo A31 f). Port conversion for a caller's `NSNumber` subclass remains open (N15).
- 2026-12-12 `make conform FILTER=Foundation/URLComponents` reported **397/397 PASS** on the Nashi target. The four additional probes check the encoded and decoded fields and the URL string after setting and clearing the host, fragment and credentials (memo A31 g).

- 2026-12-07 `Foundation/Date` (spec for the target): `NSDate` and `NSTimeZone` are declared by type, with `NSDate.copy(with:)`, `NSTimeZone.default` and the bridging of `Date` to `NSDate` and back alone (`docs/spec/Foundation/Date.md`, "Declarations"); their other members and conformances wait for their areas. Not declared: the conformance of `Date` to the standard library's deprecated `_CustomPlaygroundQuickLookable`, which swift-foundation states for Apple's framework build only (no documentation page; no probe observes it). Not probed (the memo's "Not probed" names the inputs): where `description` turns to the empty string between 252423993600 and 1e18 and between -200000000000 and -1e18; `description(with:)` with a locale beyond the seven recorded texts, whose words are locale data of the simulator's ICU; the bridging members.
- 2026-12-08 `Foundation/Date` (listed in `conformance/TARGET_AREAS.txt`; 294 of 294 public probes pass on the target): `<=`, `>=`, `description` and `description(with:)` are changed in swift-foundation (`ThirdParty/swift-foundation/README.md`, item 6) and format through the toolchain's ICU, whose locale data may differ from the simulator's for rows no probe records. `Formatter` and `DateFormatter` were then declared with `DateFormatter.timeZone` alone, for the three probes of the area that make a formatter; `DateFormatter` is now the class of `Foundation/DateFormatter` (`Sources/Foundation/ValueTypes/Essentials/DateFormatter.swift`). `Date` bridges to `NSDate` and back (`Sources/Foundation/Date/DateBridging.swift`), and `NSDate` has `isEqual(_:)` and `hash` of its instant alone. The choices taken where no golden decides are under the memo's "Not probed" (the tie of millisecond rounding, `description(with:)` rounding, locales beyond the recorded rows).

- 2026-12-13 `Foundation/NSIndexSet` ([coding](spec/Foundation/NSIndexSet.md#on-the-target)). On the saved target results, `tools/conform --results` reported 340/340 PASS and 1/1 PASS for each of the ten new `Foundation/ValueClasses` coder probes. [Open cases](spec/Foundation/NSIndexSet.md#not-probed) include a coder leaving an unkeyed field unwritten, packed negative lengths outside the first word, membership after a wrapping insertion and round trips with stored negative locations. Archive interchange with iOS remains unverified.
- 2026-12-14 `Foundation/FileManager` ([package classification](spec/Foundation/FileManager.md#package-classification)): `URLResourceValues.isPackage` and `FileManager.DirectoryEnumerationOptions.skipsPackageDescendants` use the package extensions recorded in the area's oracle goldens. The simulator may declare package types that Apple's documentation does not list and the goldens do not record. For those extensions, Nashi reports false and visits directory children. The Nashi target also lacks the running app's `Info.plist` package declarations.
- 2026-12-14 `Foundation/FileManager` ([scope](spec/Foundation/FileManager.md#scope)): the entries of `URLResourceKey` and `URLResourceValues` (the types, `isPackageKey`, `isPackage`, the key's conformances) carry the area `Foundation/URLResourceValues`. No line of `BACKLOG.md` names that area, and it is not listed. The two types' other documented members are not transcribed (`membersTranscribed` false), and the target lacks them.

- `Foundation/SandboxDirectories`: `replacement_from_documents` and
  `replacement_from_temporary` have stable same-volume oracle records and supersede
  the discarded `replacement_documents` and `replacement_tmp`. Non-file URLs and
  cross-volume references still need oracle coverage.
- `Foundation/SandboxDirectories`: a configured `NASHI_DATA_CONTAINER` is
  preserved across process exits. Automatic allocation and reuse by the app
  launcher, including `nashi fs path`, is queued as `Foundation/PersistentSandbox`.
  Standalone processes without a configured container use disposable storage.
- `Foundation/SandboxDirectories`: unrecorded directories and combined domain
  masks outside the recorded table trap as unimplemented. The memo lists the
  coverage and the observations needed to extend the table.

- 2026-12-14 `Foundation/URLProtocol`: `URLAuthenticationChallenge` is an empty
  `NSObject` subclass in `Foundation/TypeIndex`. The URLSession loader supports task-based
  admission and initialization for custom protocols. Authentication challenge callbacks
  still require challenge handling. See [the URLProtocol memo](spec/Foundation/URLProtocol.md).

## Foundation/ProcessInfo

- `Foundation/ProcessInfo/compile_isDeviceCertified` and
  `Foundation/ProcessInfo/compile_hasPerformanceProfile` wait for Metal's
  `NSDeviceCertification` and `NSProcessPerformanceProfile`, respectively. The method signatures
  require these types from Metal, a module absent from the target. The methods remain undeclared
  until it supplies them. `Foundation/ProcessInfo/compile_async_PowerStateDidChangeMessage` and
  `Foundation/ProcessInfo/compile_async_ThermalStateDidChangeMessage` wait for
  `NotificationCenter.AsyncMessage` from `Foundation/NotificationCenter`. The message types and
  their other documented members and conformances belong to `Foundation/ProcessInfo`. These
  four public compile probes record compilation success on the oracle and fail to compile on
  the target under the missing-module and missing-type rules. The six other added compile
  probes pass on the target.
  See the [ProcessInfo memo](spec/Foundation/ProcessInfo.md#compile-probes-and-target-dependencies).

- 2026-12-18 `Foundation/FileManager` ([declarations](spec/Foundation/FileManager.md#what-nashi-declares)): `compile_conformances_UbiquityIdentityDidChangeMessage` waits for the conformance of `FileManager.UbiquityIdentityDidChangeMessage` to `NotificationCenter.MainActorMessage`. The protocol belongs to the message API of `Foundation/NotificationCenter`, which landed without it, and has no `api-docs` type entry. By ADR-0203 (2) the probe stays unchanged and failing until that protocol is declared. `Foundation/TypeIndex` now supplies `NSXPCConnection`, so `NSFileProviderService.getFileProviderConnection(completionHandler:)` is declared. Every other public probe of `Foundation/FileManager` is to pass on the target.

- 2026-12-13 `Foundation/URLResponse` (spec): `URLError.failureURLPeerTrust` is in `api-docs` but not declared, since its type `SecTrust` belongs to the Security framework, which Nashi lacks. No documentation page covers three things the Foundation overlay provides through underscored protocols ([Ovl] of the memo): matching a `URLError.Code` against a thrown error (`catch URLError.cancelled`), bridging an `NSError` of `NSURLErrorDomain` to `URLError` (`as? URLError`), and building a `URLError` from an `NSError`. They have no `api-docs` entry and are U23 to U25 of `docs/spec/Foundation/URLResponse.md`. No page lists every `NSURLError…` integer constant. The 49 declared ones are the names of `URLError.Code` plus `NSURLErrorFileOutsideSafeArea` (U22).
- 2026-12-14 `Foundation/URLResponse` (target blocker): the public probe `compile_URLError_failureURLPeerTrust` imports `Security` and spells `SecTrust`; it compiled on the oracle, but the target has no module `Security`, so the probe stays unchanged and fails to compile on the target, and `URLError.failureURLPeerTrust` stays undeclared, until that module exists (memo N3). It is the one public probe of the area that does not pass on the target and does not hold the area back.
- 2026-12-14 `Foundation/URLResponse/plain_secure_coding_fixture_capture` remains quarantined under §7.2. The three simulator runs produced different serialized archive bytes (memo N10). The probe captures an unchanged simulator archive for use as fixed input to a cross-platform decoding test. The stable class and key sets and the property round trips recorded by the other public probes cover archive structure and local decoding. Cross-platform decoding of an original simulator archive remains unverified because normalizing the capture would change the bytes used as input.
- 2026-12-14 `Foundation/URLCache/directory_visibility_first_lookup` was discarded
  after three simulator runs disagreed under §7.2. The run combined immediate lookups
  with directory existence and disk usage, so the result did not identify which observation
  varied. The golden for `directory_visibility_after_run_loop` records a reader hit
  after a run-loop turn without a writer lookup. The replacement,
  `directory_visibility_immediate_payload`, received a golden after three matching
  simulator runs. The refreshed golden confirms that the immediate reader lookup
  returned no response. Immediate disk state remains unresolved. See O16 in the
  [URLCache memo](spec/Foundation/URLCache.md#oracle-answers).
- 2026-12-14 `Foundation/URLCache`: An argument-less `URLCache()` remains unprobed.
  See `docs/spec/Foundation/URLCache.md`.
- 2026-12-14 `Foundation/URLCredential`: `compile_URLCredential_init_trust`,
  `compile_URLCredential_init_forTrust`, `compile_URLCredential_init_identity_certificates_persistence`,
  `compile_URLCredential_identity`, `compile_URLProtectionSpace_serverTrust`, and
  `c_identity_password` fail to compile on the target until a `Security` module supplies
  `SecTrust` and `SecIdentity`. The probe with the historical `forTrust` spelling in its
  ID checks the current `init(trust:)` call. The members that name the missing `Security`
  module's types stay undeclared on the target (ADR-0196). The probes stay unskipped and
  unedited, and are the stated exception to the area's target-pass goal. Once Security exists,
  the password credential's `identity` getter answers nil, as recorded by `c_identity_password`.
  `URLCredential.certificates`
  and `URLProtectionSpace.distinguishedNames` return the observed empty results
  for the supported password credentials and manually initialized spaces.
  Certificate chains and issuer lists from real TLS challenges remain unavailable. See `docs/spec/Foundation/URLCredential.md`.
- 2026-12-14 `Foundation/URLCredential`: `e_copy_credential` and `e_copy_space` stay
  failing on the target, unskipped and unedited (ADR-0142). Their `class` record is Swift's
  reflected name (`String(describing: type(of:))`), which the simulator answers with the
  Objective-C names `NSURLCredential` and `NSURLProtectionSpace` and the target's Swift
  runtime with the Swift names `URLCredential` and `URLProtectionSpace`. Their identity,
  equality and `NSStringFromClass` records match. The area judge passes
  `e_copy_credential_class` and `e_copy_space_class`, which record those three values.
- 2026-12-14 `Foundation/URLCredential`: not observable. The simulator accepts the recording
  coder and encodes a dictionary under `__nsurlauthenticationchallenge_proto_plist`; the root
  recorders establish its fields, `response` among them for the two HTTP cases. The payload
  under `response` (HTTP 401 alone, with a credential and an error, and a plain response) and
  the slot assignment of an error `userInfo` with several entries varied across oracle runs and
  have no golden; the unstable probes were discarded. This layout is Nashi's own: the response
  is one object encoded by `URLResponse`'s own secure coding, multi-entry user info takes slots
  in sorted source-key order, and decoding restores what was archived. No further probe or
  finding asks for it. See "Nashi's own layout" in `docs/spec/Foundation/URLCredential.md`.
  The target area judge reported 284 of 292 public probes passing; the eight failures are the
  Security and Swift reflection differences listed above.
- 2026-12-14 `Foundation/URLSession` (spec): left out of the area and not declared:
  `bytes(for:delegate:)`, `bytes(from:delegate:)` and `URLSession.AsyncBytes`; stream and
  WebSocket tasks with their factories, delegates and `ResponseDisposition.becomeStream`'s
  `dataTask:didBecome:` stream overload; `URLSessionTaskMetrics` and
  `urlSession(_:task:didFinishCollecting:)`; `URLSessionTask.progress` and its `ProgressReporting`
  conformance (see "Foundation/Progress" below); `URLSessionConfiguration.urlCredentialStorage` (no
  `URLCredentialStorage` yet); the TLS-version, multipath and `proxyConfigurations` properties;
  and the deprecated members. `URLCredential` is an empty class, so its members are not
  declared either. The delegate requirements are declared only in their completion-handler form.
  A conforming type may implement only the `async` form. Whether Nashi then calls it is open.
  Nonempty resume data and authentication challenge delivery have declaration coverage.
  The offline loader runs custom protocols. Starting a background transfer reaches
  `nashiUnimplemented`. Resource timeouts, connectivity waiting, and delayed starts have
  no runtime coverage in this area.
  See [the memo](spec/Foundation/URLSession.md#scope).

## ObjC runtime (`ThirdParty/objc4`, the ELF port)

- 2026-11-28 `M2/bridge-minimal` (cycle 28, seven open; `harness/review-findings.jsonl`): four members without a documentation page, which stay (PROMPT.md §2.3a); `NSMutableArray`, `NSDictionary`, `NSSet`, `NSEnumerator` are empty classes.
- 2026-11-28 `M2/objc-headers-paraphrase` (cycle 29, nine open; ADR-0032): the lines of `OBJC_EXTERN`, the association values and the fields of `objc_super` differ from objc4 by tokens only, which the single-line judge passes; fixed underlying types warn in C++98; `nil` is `nullptr` in every C++ mode.
- 2026-12-06 `M4/objc4-x86_64` (ADR-0060): **x86_64 is ported and judged**: `elf/objc-msg-x86_64-elf.S` (every entry point of the x86_64 messenger, the struct-return and floating-point-return forms among them, with unwind information), the layout of the x86_64 simulator (raw isa, MSB tagged pointers with a 4-bit tag, outlined cache mask), `Sources/ObjCRuntime/ForwardingTrampoline-x86_64.S` with a struct-return handler, and the toolchain's tests held to each architecture's own triple and values. **aarch64 is kept and judged by no machine**: its messenger, trampoline and layout stay unchanged and `toolchain/tests/test_messengers.py` assembles them for their triple on every `make check`, but nothing has run them since main `6f5098f4`, the last main whose record was made on aarch64. Differences between the architectures found by the port, each fixed where it is computed: libobjc's 16-byte compare-and-swap needs `-mcx16` on x86_64 (`elf/build`); `maptable.mm`'s x86_64-only crash stub was Mach-O assembly; `ceil` is a call into libm on x86_64 and an instruction on aarch64, so `_FoundationCollections` names libm (`build-frameworks`); libobjc and the standard library need `ld-linux-x86-64.so.2` for `__tls_get_addr` on x86_64.
- 2026-12-06 `M4/objc4-x86_64`: on x86_64 the Swift compiler and runtime take the Nashi triple for a non-simulator one and reserve the low pointer bit for Objective-C tagged pointers (`SWIFT_ABI_X86_64_OBJC_RESERVED_BITS_MASK`), while the runtime, as the x86_64 simulator's, marks them in the top bit. Nothing of Nashi makes a tagged pointer yet (`Sources/Foundation/Bridge/StandardLibrary.m`); the first unit that does needs the simulator's mask in IRGen and the runtime (a compiler patch). aarch64 reserves the top bit on both sides.
- 2026-11-26 `M2/objc4-elf` (cycle 23), not ported (`ThirdParty/objc4/elf/README.md`): blocks as method implementations (`imp_implementationWithBlock` aborts); upstream's tests are not run.
- 2026-11-26 `M2/objc4-elf` (cycle 23, ten findings open, none must-fix; in full in `harness/review-findings.jsonl`): old method caches are never freed in a multithreaded process; the thread count needs a readable `/proc/self/stat`.
- 2026-12-13 `Foundation/BlockClasses` (from `M2/blocks-runtime`). The Swift superclass walks in N1–N5 and N8 record `__NSMallocBlock__` → `NSBlock` → `NSObject`. N9 confirms that `__NSStackBlock__` and `__NSGlobalBlock__` are registered directly under `NSBlock`. The simulator probes have yet to observe the storage kind of [an uncopied capturing Objective-C literal and a file-scope Objective-C literal](spec/Foundation/BlockClasses.md#dynamic-classes-of-objective-c-literals). The block classes have no documentation page and add no declarations to `api-docs`.

## Toolchain (the patch series of the Swift fork)

- 2026-11-28 `M2/patch-rebase` (cycle 31, acceptance test 6). From 6.4.2 to the pinned 6.4.3 `toolchain/rebase` applies all 23 patches, but upstream changed none of the files they touch, so no merge decided anything. Over a minor release the series does not move mechanically: on 6.3.3 three of 23 conflict (0004, 0021, 0022). Procedure: `toolchain/README.md`.
- 2026-12-05 `M4/target-module-dispatch` (cycle 60): the overlay built is the Linux one (`OS_OBJECT_USE_OBJC` 0): `DispatchQueue`, `DispatchGroup`, `DispatchSemaphore` and `DispatchObject` are Swift classes, not `NSObject` subclasses as on iOS; a probe that observes that differs from its golden.

## Harness

Left open under PROMPT.md §4.4 (a process item is queued only when a judge is wrong, a rule of §2 is at stake, or a product item cannot run): real, but no judge gives a wrong verdict. Each is in full in `harness/review-findings.jsonl` under its unit.

- 2026-12-06 `Combine/Buffering` (cycle 62, 7 open, none must-fix): the B65 answer generalizes one byRequest golden to direct hand-on (no keepFull variant; the `Not probed` entry for a completion sent inside a delivery was deleted with no probe); no probe keeps `buffer` + `removeDuplicates` on the s14256 chain when the precondition is not met; the rest are boundary cases of `PublishersBuffer.swift` in `harness/review-findings.jsonl`
- 2026-12-06 `Combine/Protocols` (cycle 62, 6 open, none must-fix): the memo keeps stale lines from before the run (B14-B18 "no golden yet", six operator forms, old conform figures) and omits the Int.min input of N7; B18 calls Int.min - 2 "one step below Int.min" (also its probe header); no public probe stands one step short of the Int overflow of Demand `-`/`-=`, nor at the Int.min edge of `*=`
- 2026-12-06 `M4/helpers-without-waiting` (cycle 62, 8 open, none must-fix): `harness/merge-daemon` can lose its only spawn to a concurrent `--status` (it takes the daemon lock), writes `lost` for a `.running` request whose orphaned `merge-request` may still merge, dies on every later start when the head request file is malformed (the queue stops), and reuses an id whose old result file exists if the counter is reset; `harness/step` returns before committing goldens and quarantine in three oracle cases, restarts a run whose pid is not seen alive, and cuts commit subjects at 72 characters mid-word; the fuzz-loop tests reach the merged path only through a mocked burndown status
- 2026-12-06 `M4/dispatch-main-identity` (cycle 61, 4 open, none must-fix): the target test reads `DispatchQueue.main` from no second thread and its first term compares two temporaries; `DispatchQueue.global()` still makes a new wrapper at every read (no golden decides it).
- 2026-12-06 `M4/seed-sensitivity-sweep` (cycle 61, 7 open, none must-fix): a probe whose result differs between unpinned runs is labelled `SEED-SENSITIVE` without separating host flakiness (timeouts, R65/R67 effects) from the seed; it leaves its last unpinned results in the shared results directories, as `--retract-chance-passes` does; `runner.py:422`, `ProbeKit/Linux/README.md` and `tools/comparator/README.md` do not mention it; its tests do not reach the `MISSING` branch or the real target path of `AreaRunner(on_target=True, pinned_hashing=False)`, and `NotAGate` checks a substring.
- 2026-12-04 `M4/oracle-moved-holdout-golden` (cycle 55, 5 open, none must-fix): the daemon removes the holdout golden of a moved probe also when the agreed outcome is replayed from its cache, against point (5) of the task as written; a link or another letter case on the holdout's directories of an area now makes every public probe of that area `error`; the daemon's `NOT_REMOVED` detail is one line where `run.py` gives two and leaves the golden unnamed; the test of a failed removal is skipped as root; the leftover instruction of the oracle stage does not say what to do with a deletion it may not commit.
- 2026-12-04 `M4/notices-ported-algorithms` (cycle 55, 5 open, none must-fix): the CFNumber.c source is recorded by branch and date, not by commit; `NOTICE` gives UCD 15.0.0 where `THIRD_PARTY_NOTICES.md` gives the unversioned URL; `NOTICE` does not list swift-foundation's `String+Path.swift` among the adapted sources; other files under `Sources/Foundation/` whose headers name official OSS (Error, Bridge, Root, RunLoop, `NSRange.swift`; one names xnu's `error.h`, APSL 2.0) have no entry, which `M4/license-check-adapted-kind` is to make a failing check; the swift-5.4 path of the overlay's `NSNumber.swift` was not fetched.
- 2026-12-01 `M4/conform-reads-probes-once` (cycle 49, 9 open, none must-fix): bytes kept for a run are trusted by file times on a local disk with nothing that turns the keeping off elsewhere; a forked verification command differs from a fresh process in `sys.argv`, dropped `subprocess.run` options and odd exit statuses, none reachable today; the same-lines test compares the new code with its keeping off, not with the old code, and no test runs the forked ratchet without `--root`; one test depends on wall time.
- 2026-12-01 `M4/baseline-holdout-gap` (cycle 49, 8 open, none must-fix): after a redraw the oracle is asked only for the ids the probe author lists; a set with no non-quarantined probe reports no gap; `holdoutRedraws` counts a redraw that changed nothing; the agent definition and the workflow prompt word the move of a holdout probe differently.
- 2026-12-01 `M4/status-records-build` (cycle 49, 4 open, none must-fix): a reused session sets the build mark though nothing was written in that run; `judge.run` empties a one-shot iterable of target areas; `harness/tests/test_ratchet_on_main.py` line 539 still says `status` 1; the test that ties the selftest to `--target-areas` proves only the missing-file case.
- 2026-12-01 `M4/probekit-on-target` (review, cycle 47, not must-fix): the probe host sets the zone with `setenv("TZ")` and the pin is UTC, so the self-check passes whether or not the target's Foundation reads `TZ` (a Foundation that falls back to GMT prints the same); `target.py` empties its output only after its first checks, so a step that fails early leaves the earlier host and libraries, and its compiler timeout stops only the direct child.

- `Combine/fuzzer`, `fuzz-exclusions`, `fuzz-2` (cycles 40 to 42): 24 open; five cases of `fuzz-2` have no golden (queued).
- `Combine/fuzz-exclusions` (cycle 43, 6 open): the rules X12 to X14 are as narrow as the one recorded case each, so nearby shapes not tried in the simulator are still generated (a `prepend` before the `tryMap`, two passing operators between `replaceEmpty` and `retry`, a counted `flatMap`) and may end the host or run unstable in `fuzz-3` to `fuzz-5`; `check.py` does not pin what an excluded seed now gives; the comment of `mutate` on kind 1 is out of date; s14256 differs on Linux (queued with `Combine/Buffering`).
- `M3/area-loop-no-implementation` (cycle 43, 7 open): an implementer that left files uncommitted or gave up now reaches the gate and a `sendback` that reverts the memo and goldens, where the run was `lost` before; a dead branch and dead assertions of the earlier behavior remain in `area-loop.js` and `test_workflow_merge.py`; a workflow changed during a cycle is launched by `scriptPath`, since the name gives the script the session loaded at its start.
- 2026-11-28 `tools/api-coverage` (cycle 33, nine open): traps outside `Sources/<Module>/` or inside comments are misread; the fewer-than-three list counts by name, skips types and requirements and never reads the holdout; `--verdicts` and `PASSING.txt` are trusted unchecked; any version counts as current iOS.
- 2026-11-28 `M3/coverage-audit`: `make check` does not run `tools/tests/test_api_coverage.py`. A step of the Makefile must be entered in `MakeCheck.BY_GROUP` of `harness/tests/test_check_scope.py`, which lay outside the unit; with the line `$(call reached,harness)python3 tools/tests/test_api_coverage.py` alone that test fails 28 times. Queue both lines as one task.
- 2026-11-28 `M2/build-with-nashi-toolchain` (cycle 32; eight open, none must-fix): the probes of an area not listed in `conformance/TARGET_AREAS.txt` are built with the official toolchain only (PROMPT.md §6.3), so until the area is listed a difference on the Nashi target alone is caught by compilation and the acceptance tests, not by a probe.
- 2026-11-28 open from cycle 28 (`M2/oracle-daemon-start`, eleven): a run job left queued after exit 6 gets no daemon and each retry queues another (R57); exit 6 also means a busy Mac; `oracle/README.md` lacks `--area` and `--unreachable`.
- 2026-11-28 open from cycle 27 (`M2/root-class`, ten open): a program linked with `libobjc.so` alone still gets the port's `description` that answers nil and no forward handler.
- 2026-11-27 open from cycle 27 (`M2/libdispatch-notice`, five): the notices name libdispatch but not the `libBlocksRuntime.so` copied beside it, and give it the kind `toolchain` ("not bundled") although it ships.
- 2026-11-27 `M2/stdlib-overlays` (cycle 26, six open, none must-fix): a Swift program that passes a closure to ObjC as a block links only with `-lBlocksRuntime` by hand; the libraries are built for one iOS version, so a few later declarations are accepted unguarded.
- 2026-11-28 open from cycle 25 (`M2/conform-build-memory`): the line of `harness/limited` that names the memory limit may reach the build log late or glued to a cut line; smaller points of `NASHI_MEM_MAX` and of the bound of a part.
- 2026-11-27 open from cycle 25 (`M2/stdlib-objc-interop`): `-[SwiftObject zone]` answers nil and the runtime presents patch version 0, neither observed on the simulator; `__isPlatformVersionAtLeast` answers 0 for every platform id but iOS; smaller points on `toolchain/build`.
- 2026-11-27 open from cycle 24 (`M2/conform-pending-cost`): two cases in which a kept `build_error` entry is not tried again (`conformance/ProbeKit/Linux/README.md`; remove `excluded.json`).
- 2026-11-27 open from cycle 24 (`M2/conform-filtered-build`): a public-only build under a filter decides for the wider `--holdout` build; `--record --filter` records verdicts of the narrower build.
- 2026-11-27 open from cycle 24 (`M2/clang-objc-default`): clang gets the Apple runtime and `objcrt.o` from a configuration file found by the triple's name, with four edge cases (`-r`, `-nostartfiles`, a one-component OS version, x86_64) that a patched clang driver would remove.
- 2026-11-26 open from cycle 22 (`M2/target-availability`): patch 0004 falls back to the pinned iOS 26.2 only for an all-zero triple version, so a kernel-style version in the triple is read as an iOS version; smaller points of the README and the tests.
- 2026-11-26 open from cycle 21 (`M2/judges-by-change`): when `tools/check-scope` answers the queue and then fails inside the Makefile's own call (a transient `swift package dump-package` failure), the unit is reported as a sendback though no judge ran (record such a result as lost, not as a failure).
- 2026-11-26 open from cycle 20 (`M2/acceptance-in-check`): `NASHI_TOOLCHAIN_DIR` means two different directories in `harness/env.sh` and `toolchain/acceptance/README.md`; `test_run.py` has no test that changes what test 5 prints and reads `make -n` only.
- 2026-11-26 open from cycle 20 (`M2/check-during-build`): two short `toolchain/build` jobs during one `make check` can remove the kept compiler copy under the running tests; a read error on a good record when a job begins removes it.
- 2026-11-25 `tools/license-check`: it reads `harness/review-findings.jsonl` like source, so a finding that quotes an Apple license header marker or an APSL SPDX line fails `make check` (reword the marker when appending).
- 2026-11-25 open from cycle 18, none must-fix: a `toolchain/build` job killed with SIGKILL leaves the build running and holding the lock; `tools/license-check` searches `NOTICE` by substring.
- 2026-11-25 `tools/conform --discard`, `harness/oracle-daemon --forget`: left open from `M1/quarantine-discard`: removing the last line of a `quarantine.txt` without a final newline also drops the newline of the line before; a cache entry with status `golden` is forgotten without a refusal.
- 2026-11-25 `conformance/ProbeKit/Linux/runner.py`: open from `M1/runner-exclusion-reuse` and `M1/area-loop-long-commands`: an exclusion kept under an equal signature is not confirmed by a build; the long-judge pid file is never removed and distinct ids can map to one run directory; `burndown` still runs `make conform` in the foreground.
- 2026-11-24 `tools/build`: a probe build that includes the holdout leaves diagnostics and probe names in `.harness/build/` and `.build/out`, which no hook closes to implementers; needs a sealed build mode or a hook rule (from `M1/linux-probe-runner`).
- 2026-11-24 holdout names outside holdout-named paths (in full in `harness/review-findings.jsonl`): the job file `oracle/queue/<id>.json`, the oracle report, and the Mac's `<work>/shots/<id>/`. The quarantine line of a holdout probe is no longer one of them: since `harness/quarantine-holdout-path` (2026-12-08) the oracle writes it to `conformance/goldens/_holdout/quarantine.txt`, and `tools/conform --move-quarantine` moved the lines an earlier oracle had left in `conformance/quarantine.txt`; the public list's history still holds them.
- 2026-11-24 `tools/gen-registry`: the JSON table on standard output includes holdout rows, and `oracle/OracleHost/run.py` and `conformance/ProbeKit/Linux/runner.py` read it that way (from `M1/gen-registry`).
- 2026-11-24 shard worktrees: `tools/conform` leaves untracked `conformance/STATUS.json` and `PASSING.txt` in a shard, and `make check` run there then stops at `tools/readme-check` (status block out of date); the merge queue's worktree is not affected (from `M1/target-apps`, `M1/baseline-gate`).
- 2026-11-24 `tools/api-usage`: `docs/api-usage.md` holds the 300 most referenced types and members without totals or module attribution, so a cumulative top-95% list cannot be read from it; `--check` compares only names where the clones are absent.
- 2026-11-29 `fuzz-loop`, `M3/regressions-in-gate` (cycle 41, 13 open): with several groups' cases in a shard, `make check` and `make conform` fail for each fixer until every group is fixed; a sent-back unit of cases is dropped; a unit that deletes a case or rewrites its `expected` passes the judges; `NASHI_CONFORM_SELFTEST` skips the cases without saying so.
- `M4/oracle-build-blame` (cycle 43, 7 open, none must-fix): the number of builds is still linear in the number of failing probes after the alone stage; a probe that compiles only beside another requested probe is `build_error` when the joint build fails; a worker that raises leaves `<work>/build/alone`; details quote paths that no longer exist.
- `M4/foundation-value-types` (cycle 43, 7 open, none must-fix): `import Foundation` exports every public declaration of swift-foundation's modules and of `Glibc`; the non-Darwin branches (`FileManager.urls(for:in:)` and others) are not in the list of differences; the cache key and the entry check are weaker than their docstrings say.
- `Combine/fuzz-exclusions` (cycle 43, second run, 5 open): X13 is widened from one host exit with no bounding case run; `first`, `firstWhere` and `outputAt` are not in `handingOn`; four entries of the list can never decide the rule.
- `Combine/fuzz-exclusions` (cycle 44, 7 open, none must-fix): X14's new clause is fitted to s83169 (initial demand 0, `flatMap` first), so s25786 without its `replaceEmpty` is still generated; the value of a `CurrentValueSubject` is not counted among the elements held, and sends after a finish are; X15 keeps out `replaceError` with `zip` only, not `catch` or `combineLatest`; the README gives the host exit a cause no observation supports.
- `M4/oracle-stage-commits-quarantine` (cycle 53, 6 findings, 2 must-fix fixed in the unit, 4 open): two units of one shard that both hold uncommitted lines in `conformance/quarantine.txt` each end `lost` at the quarantine check until the lines are committed apart, which no agent can do; the oracle agents' prompt does not except a missing list from "commit that file"; `leftCommitted` infers a commit from a clean status; no test replays a unit with a list commit through `harness/merge-request`.
- `M4/area-loop-probe-findings-return` (cycle 53, 10 findings, 4 must-fix fixed in the unit, 6 open): a must-fix finding in a probe of another area reaches only this area's probe author and not `outOfScope`; one memo fix can cover an unanswered probe finding in the count; the oracle repair after a probe return may still delete a probe that had a golden; a reviewer's must-fix finding in a golden of another area ends the unit as a counted sendback before a judge ran; the fixer's judge status is taken before the fuzz cases and the commit.
- 2026-12-03 `Foundation/NSError` (cycle 54, review): Mach system 56, subsystem 4094 answers "unknown error code" for numbers 256 to 16382 without a golden; whether the order of two `userInfo` entries in `description` is fixed is unobserved (`q5_description_several_entries`, memo N18); `StringProtocol.range(of:options:range:locale:)` of the bridge matches whole characters.
- 2026-12-03 `Foundation/NSString` (cycle 54, review): which characters count as digits for the numeric members beyond the sampled scripts, U+200D in `rangeOfComposedCharacterSequence(at:)` beyond one recorded text, and `NSUnionRange`/`NSIntersectionRange` past `Int.max` are answered without a golden; a `.regularExpression` option traps.
- 2026-12-03 `harness/critical-paths.txt` line 2 still says a critical change gets Fable 5.2 for every role and two reviewers (PROMPT.md §4.4 reads otherwise); `tools/usage-log` holds the cycles around the move of every role but review and adjudication to Opus 5.5 as constants.
- 2026-12-05 `M4/target-module-dispatch` (cycle 60, review, not must-fix): `toolchain/tests/test_target.py` `unusable()` compares only swift's recorded base with its pin, not libdispatch's; `toolchain/rebase --out` writes no `swift-corelibs-libdispatch` series, which `toolchain/build --patches` now requires; no test removes the patched copy's `dispatch/generic/module.modulemap` or makes a header a link; `toolchain/tests/test_dispatch.py` never compiles a client from the installed `.swiftinterface`.
- `IMPL_RULES` (`M3/retrospective`, ADR-0063) is copied into `.claude/workflows/area-loop.js` and `burndown.js` with no test in `harness/tests/test_workflow_merge.py` that holds the two copies and the rule numbers R64, R69 and R70 they cite in step, and it is also given to burndown groups that have no area (review of cycle 66, not must-fix).
- 2026-12-12 `Foundation/PropertyListSources` (the codec, `PropertyListSerialization` and the file members of `NSArray` and `NSDictionary`; not listed, ADR-0055): with the area's line added in the worktree, 643 of 701 public probes of `Foundation/PropertyList` pass on the target, and every `f` probe of `Foundation/NSArray` and `Foundation/NSDictionary` that does not need `NSKeyedArchiver`. At this stage the other 58 failed to build. They needed `InputStream` or `OutputStream` (26, two of them for `propertyList(with:options:format:)` and `writePropertyList(_:to:format:options:error:)`, which are therefore not declared), `NSKeyedArchiver` (20), `NSURL` (6), `NSDecimalNumber` (4) or `CocoaError.userInfo` (2). XML in an encoding known by its name that `NSString` does not convert (`Shift_JIS`, `windows-1252`, ...) traps; of the names that upstream finds through ICU only the registered aliases of US-ASCII and ISO-8859-1 and spellings without separators are known, so another alias gets the error for an unknown encoding. Without a golden: the year of a date beyond the range of 32 bits, how many times one container may be met in XML (385, from upstream's source with the depth of iOS), and that an `NSData` read without options is no `NSMutableData` by its class, which the simulator's is. `PropertyListDecoder.PropertyListFormat` of swift-foundation stays a type of its own beside `PropertyListSerialization.PropertyListFormat`.
- 2026-12-13 `Foundation/PropertyListListing` (ADR-0055) lists the area on the Nashi target. After the DOS and Windows code page changes in `6ae3e353a`, the flow reported `Foundation/PropertyList: public 911/911 PASS`. The API inventory and target now include `Stream.PropertyKey.init(rawValue:)` and `OutputStream.hasSpaceAvailable`, and all three previously blocked stream probes pass. Recognized XML encodings without a converter, such as x-nextstep, still trap. See `docs/spec/Foundation/PropertyList.md` N13–N15, N19 and N23 for remaining stream and encoding coverage.
- 2026-12-12 `Foundation/NSSet` (judged against the toolchain's Foundation; found while landing `Foundation/PropertyListSources`, which does not touch it): five public probes with `NSNull` members change between PASS and FAIL from run to run of one tree under the pinned hash seed. Of six runs of `make conform FILTER=Foundation/NSSet` (230 to 234 FAIL), `c4_two_null` and `r6_set_with_null` failed in three, `l3_null_null`, `m1_add_null` and `w1_adding_null` in four. `c4_two_null`, `l3_null_null` and `m1_add_null` are listed in `conformance/PASSING.txt` since the nightly record of f0d4fc6a0, a pass by chance, so any landing that runs the area can fail on them (`RATCHET Foundation/NSSet/c4_two_null`, 2026-12-12) until the lines leave the list by a nightly record or by `tools/conform --retract-chance-passes` in an item that changes nothing under `Sources/` (ADR-0056 (b)). The goldens stand; no probe is to be changed for this.
- 2026-12-13 `Foundation/UUID` (spec): `UUID.random(using:)` (iOS 26.4) is not declared by the SDK of the iOS 26.2 oracle, so neither its signature nor its behavior is observed; its compile probe `compile_random_using_guarded` names it on Darwin only when built by Swift 6.3 or later (Xcode 26.4), so the golden of Xcode 26.3 attests nothing about the signature; only an oracle pinned to the iOS 26.4 SDK or later can (`docs/spec/Foundation/UUID.md`, "Not probed").
- 2026-12-13 `Foundation/KVO` (spec): the observer overrides of the collections (`NSArray.addObserver(_:toObjectsAt:forKeyPath:options:context:)` and its removal and plain-observer members, and the corresponding members of `NSOrderedSet` and `NSSet`) are not in `api-docs` or declared; they belong to the collection areas. The methods `willChange(_:valuesAt:forKey:)`/`didChange(_:valuesAt:forKey:)` cannot be overridden while `IndexSet` has no Objective-C bridge.
- 2026-12-18 `Foundation/DateComponentsFormatter`: `make conform
  FILTER=Foundation/DateComponentsFormatter` reported 871/871 public probes
  passing and all 10 regression cases passing. Apple locale resources supply the list patterns, decimal patterns,
  default numbering systems, regional grouping symbols and short plural unit
  labels. Brief uses the locale/unit spacing rule in the
  [memo](spec/Foundation/DateComponentsFormatter.md), preserving grouping and
  non-ASCII spacing. All previously failing brief probes pass, as does the additional
  `names_brief_spacing_inherited_locales` probe for `es_AU` and `en_Latn_US`.
  The spell-out script fallback in the memo resolves the 21 previously
  failing inventory shards (`lists_locale_inventory_spellOut_01` through
  `_07` and `_15` through `_28`). The four additional script fallback probes
  for zero, compound amounts and numbering-system overrides also pass.
  No public failures remain.
- 2026-12-14 `Foundation/URLProtocol`: `canonical_accept_language_fresh_ja_pair`, `canonical_accept_language_fresh_ja_single`, `canonical_accept_language_ja_single`, `canonical_accept_language_long`, `canonical_accept_language_short_ja` and `canonical_accept_language_switch_fr_to_ja` fail on the target. Their goldens depend on probe order in the oracle's shared process (ADR-0227). The target computes the header from the effective preferred languages at each call. See U3 of [the memo](spec/Foundation/URLProtocol.md).

- 2026-12-14 `Foundation/AttributedString` (spec): the nine Markdown initializers of `AttributedString` and the initializers and properties of `AttributedString.MarkdownParsingOptions` are declared with `nashiUnimplemented` bodies; the vendored swift-foundation has no Markdown parser and leaves the presentation-intent, source-position and list-delimiter attributes it would produce out of its build (`docs/spec/Foundation/AttributedString.md`, "Markdown").
- 2026-12-14 `Foundation/AttributedString` (spec): the `Codable` form of `AttributedString` and `AttributeContainer` and their coding with `AttributeScopeCodableConfiguration` are undocumented beyond the requirements; the configured `encode(to:configuration:)` and `init(from:configuration:)` entry points on both types are unimplemented traps, and no probe of the area records encoded output (`docs/spec/Foundation/AttributedString.md`, "Encoding").
- 2026-12-14 `Foundation/AttributedString` (spec): `NSRange.init(_:in:)` from a range of `AttributedString.Index` has no documentation page (only swift-foundation's framework build declares it), so it has no `api-docs` entry, no declaration and no probe.
- `Foundation/AttributedString`: `u1_string_description_all_types` and `u1_string_description_multiple_keys` were discarded after their oracle runs disagreed. The public replacements, `u1_description_lines_five_keys` and `u1_description_lines_two_keys`, compare the description lines without assuming attribute order.

- 2026-12-14 `Foundation/NSPredicate`:
  `format_block` was discarded after three oracle runs disagreed.
  The raw-value types preserve unrecognized words with frozen Swift structs.
  Client switches over those types require a default branch.

## Foundation/CharacterSet

- 2026-12-14 `UTF32Char`, the parameter type of `NSCharacterSet.longCharacterIsMember(_:)`, has no documentation page (`foundation/utf32char`, `kernel/utf32char` and `corefoundation/utf32char` answered 404), so it is not declared (R6). The method is declared with `UInt32`, so a client that spells the type `UTF32Char` does not compile.
- 2026-12-14 `NSCharacterSet.init(charactersInString:)` is documented and the simulator compiler diagnoses it as obsoleted in Swift 3. The supported spelling is `init(charactersIn:)` (`docs/spec/Foundation/CharacterSet.md` Q16).
- 2026-12-14 The simulator compiler rejects `NSMutableCharacterSet` instance `Sendable` conformance. The metatype compiles as `SendableMetatype` (`docs/spec/Foundation/CharacterSet.md` D15).

## Foundation/NSUbiquitousKeyValueStore

- 2026-12-18 The store of an entitled app is in memory only: nothing survives a relaunch and nothing is sent to iCloud, so the server, first-download and account changes are never posted. Its behavior follows the documentation and Nashi's own choices, since no oracle run had the entitlement (`docs/spec/Foundation/NSUbiquitousKeyValueStore.md`, "Target model").
- 2026-12-18 An app's entitlements are read from `<executable>.entitlements` at the top of its bundle, because a Nashi app has no code signature. No build step copies a target's `.entitlements` file there yet, so an app has to carry it as a resource.

## Foundation/Progress

- 2026-12-18 (spec): `OperationQueue.progress` (https://developer.apple.com/documentation/foundation/operationqueue/progress), `URLSessionTask.progress` (https://developer.apple.com/documentation/foundation/urlsessiontask/progress) and the conformances of `OperationQueue`, the `URLSession` tasks and `NSBundleResourceRequest` to `ProgressReporting` are not declared; they are members of those classes, and `Progress` itself no longer blocks them.
- 2026-12-18 (spec): `Progress.addChild(_:withPendingUnitCount:)` with a `ProgressReporter` and `Progress.subprogress(assigningCount:)` (both iOS 27.0, above the oracle's iOS version) have no entry and no declaration; they name `ProgressReporter` and `Subprogress`, which no area declares.

- 2026-12-18 (unresolved oracle arithmetic, ADR-0245; taken by `fix Foundation/ProgressWeightedFraction`):
  the fraction of a parent whose weighted children, one pending unit each with totals 1000003,
  1000005, ..., were advanced to half and then finished. These probes stay unchanged and failing;
  no further probe is added for the condition in the area item.
  - Judged failing on the target: `weighted_many_children_finish_forward`,
    `weighted_many_children_parent_override_forward`, `weighted_many_children_rewind_last_forward`,
    `weighted_completion_4_children_forward`, `weighted_completion_5_children_reverse`,
    `weighted_completion_6_children_forward`, `weighted_completion_6_children_reverse`,
    `weighted_completion_alternating_ends`, `weighted_completion_reverse_swap_final_pair`.
  - Also judged failing: `weighted_last_child_zero_4_forward`,
    `weighted_last_child_zero_5_reverse`, `weighted_last_child_zero_6_forward`,
    `weighted_last_child_zero_6_reverse`, `weighted_last_child_zero_7_forward`,
    `weighted_last_child_zero_7_alternating`, `weighted_last_child_zero_7_reverse_final_swap`,
    `weighted_last_child_almost_full_4_forward`, `weighted_last_child_almost_full_5_reverse`,
    `weighted_last_child_almost_full_6_forward`, `weighted_last_child_almost_full_6_reverse`,
    `weighted_last_child_almost_full_7_forward`, `weighted_last_child_almost_full_7_alternating`,
    `weighted_last_child_almost_full_7_reverse_final_swap` and
    `weighted_completed_parent_recovery_forward`.
  - The oracle records fraction bits 0 from the last child's first change after its half-total, with
    the parent's counts and flags still following the children. The zero lasts through direct count
    assignments, rewinding and refinishing, a changed total and a new child.
  - The target gives a nonzero fraction just under one: 3fefffffffc00001 at the last finish of the
    three `weighted_many_children_*_forward` probes. The judge reports the following target
    fraction bits, with oracle bits zero in every table cell. Each row identifies the suffix
    of `weighted_last_child_zero_*`, `weighted_last_child_almost_full_*` and the corresponding
    completion-order probe. The records before the last child's change agree.

    | Configuration | Last child set to zero | Last child set to total minus one | Direct final completion |
    | --- | --- | --- | --- |
    | 4_forward | 3fe7ffffffe00000 | 3fefffff79a89224 | 3fefffffffe00000 |
    | 5_reverse | 3fe9999999799999 | 3fefffff94804ab1 | 3fefffffffe00000 |
    | 6_forward | 3feaaaaaaa8aaaaa | 3fefffffa665ce37 | 3fefffffffdfffff |
    | 6_reverse | 3feaaaaaaa8aaaab | 3fefffffa6659394 | 3fefffffffe00001 |
    | 7_forward | 3feb6db6db2db6dc | 3fefffffb30e2887 | 3fefffffffc00001 |
    | 7_alternating | 3feb6db6db2db6db | 3fefffffb30e0a5d | 3fefffffffbfffff |
    | 7_reverse_final_swap | 3feb6db6db2db6db | 3fefffffb30df642 | 3fefffffffbfffff |

    The recovery-forward probe gives 3fefffffffc00001 at completion,
    3febffffffc80000 when the total increases to eight, 3fefffffffc00000 when the total
    returns to seven and after the new child is added, and 3ff1249249049249 at its half-total.
  - Tried: partial sums reduced after every step (wrong last bits at the first and third finishes
    also); a retained common denominator with each update as remove, add, remove, reduced and then put
    on a 2^-32 grid when it does not fit (the present rule; matches every nonzero case judged
    after retaining the denominator of zero contributions as well); the rules
    of swift-corelibs-foundation, whose overflow marker and zero for a negative ratio do not separate
    the finish orders that fail from those that do not.
  - Observations, sources and what they leave open: `docs/spec/Foundation/Progress.md`, from
    "Many-child oracle answers and remaining precision question" on.
  - Fix investigation: the independent integer calculation described under
    "Weighted-fraction fix investigation" in the memo tested whether signed or unsigned
    64-bit overflow at the last removal, wrapping the common denominator, wrapping
    the unreduced denominator product, or quantizing operands separately could
    identify the invalid state. The four-child forward and reverse completion probes
    overflow in both orders and give wrapped denominators of the same sign; the
    seven-child forward and reverse cases also overflow in both orders. The
    independent grid truncation and rounding candidates give the same differences
    within each pair, despite the oracle recording persistent zero in forward order
    and nonzero fractions in reverse order. None holds across these public probes.
    No supported condition for making the accumulator permanently invalid was found.
    The fix item's public judge reported 336/360 PASS (24 FAIL) and 10/10 regression
    cases PASS, with the 24 persistent-zero failures named above.

## CoreGraphics/BitmapContext

- 2026-12-19 (oracle, closed): the pinned Xcode 26.3 declares
  `CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:)` with
  `CGBitmapInfo`. The golden
  `conformance/goldens/CoreGraphics/CGContext/compile_CGContext_init_data_bitmapInfo.json`
  records `compiles: true`, resolving U1 of `docs/spec/CoreGraphics/CGContext.md` for this
  initializer.

- 2026-12-18 (baseline): `make conform FILTER=CoreGraphics/BitmapContext` reported public
  0/160 PASS (160 FAIL, zero TRAP). The Linux diagnostics report `build_error`, including
  `no such module 'CoreGraphics'`. All 78 compile probes and all 82 behavior probes are owed
  by the later BitmapContext implementation item. They are grouped below by the missing
  types and drawing machinery (probe names relative to `CoreGraphics/BitmapContext`):
  - API declarations: all `compile_*` probes for `CGContext`, `CGPath`, `CGMutablePath`,
    `CGPathFillRule`, `CGBlendMode`, `CGImageAlphaInfo` and `CGBitmapInfo`, including their
    type and conformance probes. The corresponding declarations are absent on Linux.
  - Bitmap initialization, memory and formats: `automatic_stride`, `caller_memory`,
    `initial_memory`, `row_order`, `enum_values`, `format_big_endian`, `format_first`,
    `format_skip_last`, `create_five_bits`, `create_gray_space`, `create_negative_width`,
    `create_odd_stride`, `create_short_stride`, `create_straight_alpha`, `create_zero_height`,
    `create_zero_width` require the missing context and format APIs.
  - Color, alpha and blending: `alpha_clamp`, `alpha_product`, `alpha_replacement`,
    `color_device_to_srgb`, `color_spaces`, `copy_blend`, `default_fill`, `gray_alpha_clamp`,
    `gray_fill`, `normal_blend`, `rgb_clamp`, `rgb_fill` require context fill and blend state.
  - Rectangle and ellipse drawing: `clear_negative_rect`, `clear_rect`, `clear_state`,
    `ellipse_discards_path`, `ellipse_negative`, `empty_rect`, `empty_rect_array`,
    `fill_discards_path`, `fill_ellipse`, `infinite_rect`, `negative_rect`, `null_rect`,
    `overlapping_rects` require context rasterization.
  - Graphics state and transforms: `concatenate`, `mirror`, `nested_state`, `rotate`,
    `scale`, `singular_scale`, `translate`, `unmatched_restore` require the context state stack
    and CTM operations.
  - Clipping: `clip_bounds_transformed`, `clip_discards_path`, `clip_empty_array`,
    `clip_empty_path`, `clip_even_odd`, `clip_intersection`, `clip_negative_rect`, `clip_path`,
    `clip_rect`, `clip_rect_union`, `reset_clip` require context clipping.
  - Paths: `begin_path`, `closed_triangle`, `ellipse_path`, `empty_fill_path`,
    `line_without_point`, `nested_ellipse_evenOdd`, `nested_ellipse_winding`,
    `nested_rect_evenOdd`, `nested_rect_winding`, `open_triangle`, `path_fixed_at_add`,
    `path_survives_state`, `path_transform_order`, `rect_path_init`, `rect_path_transform`,
    `rounded_above_half`, `rounded_half`, `rounded_mutable`, `rounded_negative`,
    `rounded_radii`, `rounded_unequal`, `rounded_zero` require the missing path construction and
    fill APIs.
  - Added after that run, and owed likewise (177 public probes in all):
    - `clear_normal_alpha`, `empty_rect_height`, `empty_ellipse` require context rasterization.
    - `clip_empty_array_restricted`, `clip_empty_path_restricted`, `clip_empty_rect` require
      context clipping.
    - `rounded_one_dimension_above_half`, `rounded_both_dimensions_above_half`,
      `rounded_equal_radii_oblong` require rounded rectangle path construction and radius clamping.
    - `mutable_ellipse_absolute_winding`, `mutable_rect_absolute_winding`,
      `context_rect_absolute_winding`, `context_ellipse_absolute_winding`,
      `rect_initializer_absolute_winding`, `ellipse_initializer_absolute_winding`,
      `rounded_initializer_absolute_winding`, `mutable_rounded_absolute_winding` require the
      missing path construction and nonzero winding fill APIs.

## Foundation/TypeIndex

- After rebasing onto the dedicated Progress area, `make conform FILTER=Foundation/TypeIndex`
  reports 335/355 PASS (20 FAIL) and 10/10 regression cases PASS. The Progress-area judge
  reports its existing 336/360 PASS (24 FAIL) and 10/10 regression cases PASS.
  `compile_CFBridgingRetain` waits for CoreFoundation's `CFTypeRef`, which has no target
  declaration. Its documented signature is `CFBridgingRetain(_:) -> CFTypeRef?`.
- The reflected Objective-C class names differ from the target's Swift type names in
  `compile_Bundle_name`, `compile_ByteCountFormatter_name`,
  `compile_DateComponentsFormatter_name`, `compile_FileManager_name`,
  `compile_FileWrapper_name`, `compile_HTTPCookieStorage_name`,
  `compile_OutputStream_name`, `compile_Pipe_name`, `compile_ProcessInfo_name`,
  `compile_Progress_name`, `compile_Scanner_name`, `compile_URLCache_name`,
  `compile_URLSession_name`, `compile_UndoManager_name`, `compile_UnitAngle_name`,
  `compile_UnitEnergy_name`, `compile_UnitLength_name`, `compile_UnitSpeed_name` and
  `compile_UserDefaults_name`. The target prints the Swift names even for classes that
  carry an Objective-C runtime name.
- The obsolete runtime-presence probes and all thirty-eight `Progress` behavior probes now pass.
  The supported Swift declaration forms of `NSArchiver`, `NSUnarchiver` and
  `NSRealMemoryAvailable()` are still unestablished because the original oracle compiler
  diagnostics are unavailable. The full Progress member inventory and remaining behavior
  belong to `Foundation/Progress`, as recorded in the TypeIndex memo.
- `ProgressManager`, `ProgressReporter` and `Subprogress` require iOS 27, above the oracle SDK.
  Their similarly named TypeIndex probes exercise the older `Progress` class and do not establish
  declarations for the new types. They retain null compile-probe references and require no
  target declarations for the current oracle. `tools/api-docs-check --check` passes and lists
  the three entries as later than the oracle (iOS 27.0 > 26.2). The TypeIndex memo records
  the original failed compile uses and the documented declaration forms.

## CoreGraphics/CGColor

Members with a documentation page that the area of solid colors does not declare (`docs/spec/CoreGraphics/CGColor.md`, "Scope"); none has an `api-docs` entry:

- 2026-12-18 `CGColor`: `init(genericCMYKCyan:magenta:yellow:black:alpha:)`, `init(patternSpace:pattern:components:)`, `init(headroom:colorSpace:red:green:blue:alpha:)`, `pattern`, `contentHeadroom`, `conversionTRCSize`, `conversionBlackPointCompensation`, `typeID`.
- 2026-12-18 `CGColorSpace`: every initializer but `init(name:)`, every name constant but `sRGB`, `extendedSRGB`, `genericGrayGamma2_2` and `extendedGray`, `baseColorSpace`, `colorTable`, `copyICCData()`, `iccData`, `copyPropertyList()`, `supportsOutput`, `isWideGamutRGB`, `isHDR()`, `typeID`; and the function `CGColorSpaceCreateDeviceCMYK()`.
- 2026-12-18 The `Encodable` and `Decodable` conformances the pages of both classes list, and `CVAttachmentValueRepresentable` of `CGColorSpace` (CoreVideo).
- 2026-12-18 `CGColor.black`, `white` and `clear` are macOS-only in Swift: the oracle compiler finds no such members on iOS. Their `api-docs` entries stay without an iOS version and the target declares none; probes of the same values use the component initializers.
- 2026-12-18 `CFDictionary` is a name without members or conformances; the functions of `CFString` and `CFDictionary` belong to a module `CoreFoundation`, which the target lacks.

The color enumerations use C declarations and Swift extensions
(`CoreGraphics/CGColorCTypes`). Named spaces use one immutable object per supported
name, returned by the Swift convenience initializer through a private protocol
initializer that assigns `self`, as in Foundation's `SharedInstanceInitializable`.
The reference classes remain Swift classes. The compiler imports an `objc_bridge(id)`
pointer typedef with the expected reflected metatype name, but rejects initializers
in extensions of CF classes. Constrained public `Hashable` extension initializers
worked in the compiler and public judge; the pre-landing API inventory check rejects
all six as public `Hashable.init` members absent from `api-docs/CoreGraphics.json`.
An internal protocol cannot expose the public initializer. A C factory taking a
C string imports an `UnsafePointer<CChar>` parameter, and a factory taking a
forward-declared NSString only imports as a Swift String initializer when Foundation
is imported. The CoreGraphics API must work independently of the Foundation overlay.
The import therefore awaits a lower-layer CFString representation and bridge or
support for the constrained initializer declaration in the API inventory check.
The public target judge reports 240/335 PASS (95 FAIL), including all ten named-space
identity probes and both enum reflection probes. `tools/lint-integrity` exits successfully.

| Probe | The oracle records | The target gives and why |
|---|---|---|
| `reflect_CGColor` | `__C.CGColorRef` | `CoreGraphics.CGColor`; its component initializer needs the CGColorSpace reference type, whose string initializer cannot yet be imported with its public signature. The constrained initializer fails the API inventory check. |
| `reflect_CGColorSpace` | `__C.CGColorSpaceRef` | `CoreGraphics.CGColorSpace`; the current CFString alias cannot be a C factory parameter, and the public constrained initializer fails the API inventory check. |
| `reflect_CFString` | `__C.CFStringRef` | `Swift.String`; the alias preserves the existing casts until the CFString reference and NSString bridge exist below Foundation. |
| `reflect_CGColor_instance` | `__NSCFType` directly and through `Any` | `CoreGraphics.CGColor` in both records. It awaits the CoreFoundation object representation. |
| `reflect_CGColorSpace_instance` | `__NSCFType` directly and through `Any` | `CoreGraphics.CGColorSpace` in both records. It awaits the CoreFoundation object representation. |

A compiler experiment with an NSObject subclass and an explicit Objective-C name
reflected its Swift class name, even through `Any`, although `NSStringFromClass`
returned its Objective-C name. The instance probes stay failing under the
reflected-name exception.

Probes of `converted(to:intent:options:)` whose components the target does not reproduce exactly.
They stay unchanged and failing, and the area adds no further probe for conversion; the color
spaces of M6 take them up (ADR-0251, amendment of 2026-12-19). The public judge after the
mixed-matrix and linear-decoding correction reported 228/327 PASS (99 FAIL). After the
enum import the judge reported 230/327 PASS (97 FAIL). After the class import and
shared-name initializer the judge reported 236/327 PASS (91 FAIL). With the six
additional identity and instance-reflection probes it reported 240/333 PASS (93 FAIL).
With the two device factory identity probes the class-import implementation reported
242/335 PASS (93 FAIL). Restoring the Swift reference classes for the API inventory
check gives 240/335 PASS (95 FAIL): the five reflection probes above and the 90
conversion probes, which are of these kinds:

| Kind | The oracle records | The target gives | Arithmetic tried |
|---|---|---|---|
| Transfer curves and matrices, finite samples | `Float` components that carry the error of Apple's own arithmetic; for example gray 1 converted to extended sRGB is 1.0000001192092896 | the same numbers within the tolerance for numbers, other last bits, which the probes record as text and the comparison takes exactly | curves in `Double` and in `Float`, with offset and scale divided, multiplied or fused; a correctly rounded power; a power through a rounded logarithm and exponential, to base 2 and e; fused accumulation of the matrix terms |
| Very large and infinite components into an encoded space | finite magnitudes, for example about 6.400808e15 for infinite RGB into extended gray | finite magnitudes that differ, 6.400823e15 for that input | decoded channels, or the gray power before its scale, saturated at the largest finite `Float`; luminance weights applied after the saturation |
| Very large components into a linear space | the plateau, NaN and infinity classes of the memo's U38; 1.3937816212990853e19 for 1e8 | the same classes; four magnitudes one `Float` step lower | a `Float` logarithm and exponential; a correctly rounded exponential |

`docs/spec/CoreGraphics/CGColor.md`, "Last bits" and the answers to U30 to U38, has the details. The probes:

- `conversion_ramp_device_gray_to_extended_gray`, `conversion_ramp_device_gray_to_extended_srgb`,
  `conversion_ramp_device_rgb_to_extended_gray`, `conversion_ramp_device_rgb_to_extended_srgb`,
  `conversion_ramp_extended_gray_to_extended_srgb`, `conversion_ramp_extended_gray_to_gamma_gray`,
  `conversion_ramp_extended_gray_to_srgb`, `conversion_ramp_extended_srgb_to_extended_gray`,
  `conversion_ramp_extended_srgb_to_gamma_gray`, `conversion_ramp_extended_srgb_to_srgb`,
  `conversion_ramp_extended_srgb_to_srgb_blue`, `conversion_ramp_extended_srgb_to_srgb_green`,
  `conversion_ramp_extended_srgb_to_srgb_neutral`, `conversion_ramp_gamma_gray_to_extended_gray`,
  `conversion_ramp_gamma_gray_to_extended_srgb`, `conversion_ramp_gamma_gray_to_srgb`,
  `conversion_ramp_srgb_to_extended_gray`, `conversion_ramp_srgb_to_extended_srgb`,
  `conversion_ramp_srgb_to_extended_srgb_blue`, `conversion_ramp_srgb_to_extended_srgb_green`,
  `conversion_ramp_srgb_to_extended_srgb_neutral`, `conversion_ramp_srgb_to_gamma_gray`,
  `generic_rgb_blue_ramp`, `generic_rgb_green_ramp`, `generic_rgb_mixed_conversion`,
  `generic_rgb_neutral_ramp`, `generic_rgb_red_ramp`,
  `gray_luminance_mixed_extended_srgb_to_extended_gray`, `gray_luminance_mixed_extended_srgb_to_gamma_gray`,
  `gray_luminance_mixed_srgb_to_extended_gray`, `gray_luminance_mixed_srgb_to_gamma_gray`,
  `gray_luminance_near_neutral_extended_srgb_to_extended_gray`, `gray_luminance_near_neutral_extended_srgb_to_gamma_gray`,
  `gray_luminance_near_neutral_srgb_to_extended_gray`, `gray_luminance_near_neutral_srgb_to_gamma_gray`,
  `gray_luminance_negative_to_extended_gray`, `gray_luminance_negative_to_gamma_gray`.
  They compare Float component bits recorded as strings. The arithmetic in the memo
  reproduces numerical values within the specified tolerance for the finite ramp samples.
- `convert_device_gray_to_extended_srgb`, `convert_device_rgb_to_device_gray`,
  `convert_device_rgb_to_extended_gray`, `convert_device_rgb_to_extended_srgb`,
  `convert_device_rgb_to_gamma_gray`, `convert_extended_gray_to_extended_srgb`,
  `convert_extended_roundtrip`, `convert_extended_srgb_to_device_gray`,
  `convert_extended_srgb_to_device_rgb`, `convert_extended_srgb_to_extended_gray`,
  `convert_extended_srgb_to_gamma_gray`, `convert_extended_srgb_to_srgb`,
  `convert_gamma_gray_to_extended_srgb`, `convert_generic_gray_to_generic_rgb`,
  `convert_generic_rgb_to_generic_gray`,
  `convert_initializer_generic_rgb`, `convert_intents_extended_srgb`,
  `convert_rounding_gamma_gray`, `convert_rounding_srgb`, `convert_srgb_to_device_gray`,
  `convert_srgb_to_extended_gray`, `convert_srgb_to_extended_srgb`,
  `convert_srgb_to_gamma_gray`. Exact component bits differ. The generic RGB conversion now
  gives numerical components [0.227213, 0.480085, 0.664917, 0.7], as the oracle records.
- `extended_rgb_to_linear_gray`, `gamma_gray_to_linear_rgb`, `generic_gray_to_linear`,
  `generic_rgb_to_linear_blue`, `generic_rgb_to_linear_green`, `generic_rgb_to_linear_mixed`,
  `generic_rgb_to_linear_neutral`, `generic_rgb_to_linear_red`, `linear_gray_decode`,
  `linear_gray_encode`, `linear_gray_staged_conversion`, `linear_rgb_decode_extended`,
  `linear_rgb_encode`, `linear_rgb_staged_conversion`, `linear_srgb_decode` differ in component
  bits. The two candidate space lookups work, and `linear_gray_to_rgb` and `linear_rgb_luminance`
  pass with the measured coefficients and Float accumulation.
- `convert_large_extended_gray_to_extended_srgb`, `convert_large_extended_srgb_to_extended_gray`
  and `convert_nonfinite_extended_srgb_to_extended_gray` still disagree on finite magnitudes.
  The gray power saturation before scaling now passes `convert_nonfinite_extended_gray_to_extended_srgb`.
  The saturation and encoding arithmetic remain unresolved.

- `linear_gray_to_generic_gray`, `linear_gray_to_generic_rgb`,
  `linear_rgb_to_generic_gray_blue`, `linear_rgb_to_generic_gray_green`,
  `linear_rgb_to_generic_gray_neutral`, `linear_rgb_to_generic_gray_red`,
  `linear_rgb_to_generic_rgb_blue`, `linear_rgb_to_generic_rgb_green`,
  `linear_rgb_to_generic_rgb_neutral`, `linear_rgb_to_generic_rgb_red` still differ in
  exact component bits. The target now uses measured positive inverse matrix coefficients
  and a Float logarithm and exponential for the inverse generic power. For the 55 gray-to-gray
  inputs, 45 agree exactly and the other ten differ by one Float step. The negative inverse matrix terms are now constrained by the mixed inputs, which pass.

- `linear_decode_extended_gray_saturation` and `linear_decode_extended_srgb_saturation`
  agree on all classifications, including the six NaNs at the overflow boundary and the
  signed finite saturation of larger values and infinities. Eight finite components in
  each probe (four magnitudes and their negatives) remain one Float step below the oracle.

- The U39 direct generic RGB-to-linear-gray matrix correction passes all three
  low mixed probes. The earlier full public judge reported 231/333 PASS.
  The three primary ramps remain failing on exact nonlinear transfer rounding.
  Individual reruns confirm these representative mismatches:

  | Probe | Record and component index | Oracle bits | Target bits |
  |---|---|---|---|
  | `generic_rgb_to_linear_gray_primary_red` | `2.outputBits` [0] | `3f5af4dae0000000` | `3f5af4db00000000` |
  | `generic_rgb_to_linear_gray_primary_green` | `2.outputBits` [0] | `3f72c40660000000` | `3f72c40680000000` |
  | `generic_rgb_to_linear_gray_primary_blue` | `2.outputBits` [0] | `3f42d27f60000000` | `3f42d27f80000000` |

## CoreGraphics/Geometry

- 2026-12-18 `dictionaryRepresentation` and `init(dictionaryRepresentation:)` of `CGPoint`, `CGSize` and `CGRect` are not declared and have no `api-docs` entry: their type is `CFDictionary`, which no module of Nashi declares (`docs/spec/CoreGraphics/Geometry.md`, "Scope").
- 2026-12-18 `applying(_:)` of `CGPoint`, `CGSize` and `CGRect` is not declared and has no `api-docs` entry: it takes a `CGAffineTransform`, which belongs to the area of the transforms. Settled 2026-12-18: the area `CoreGraphics/CGAffineTransform` declares the three members and holds their entries.
- 2026-12-18 The C-style geometry functions and constants (`CGRectMake`, `CGRectUnion`, `CGRectZero` and the like) are not declared, though they have documentation pages; the structures' members cover what they do.
- 2026-12-18 The three documented `formattedDescription` properties are absent in the oracle SDK, including when CoreFoundation is imported. They await an SDK with these declarations.
- Settled 2026-12-18: the 32 representation failures recorded before
  `CoreGraphics/GeometryCTypes` are resolved by importing the four structures and
  `CGRectEdge` from the C header. The public target judge reports 548/548 PASS,
  including the layout and mirror type names, the enum text and mirrors, unknown raw
  values, and the exhaustive switch. No public geometry probe remains failing.
- `CoreGraphics/GeometryNonFinite` covered additional non-finite origins, extents,
  distances, point and size equality and hashing. The public Geometry judge reported
  565/565 PASS after correcting division of infinite stored origins and the NaN sign
  in derived values, integral and maximum-edge division. No public probe remains failing.
  The review follow-up applied the same NaN sign rule to all rectangle coordinate sums
  and differences, and the expanded public judge reported 578/578 PASS.

## QuartzCore/CALayer

The members whose behavior the memo does not specify, and the members absent on iOS, are in [the area's file](known-gaps/QuartzCore/CALayer.md). The key-value coding extensions of Core Animation are listed there too.

- 2026-12-18 (baseline): `make conform FILTER=QuartzCore/CALayer` reported
  `public 0/249 PASS (249 FAIL)`, with zero TRAP. All 249 public probes in
  `QuartzCore/CALayer` fail on Linux because the module QuartzCore is absent.
  This covers every compile probe and every behavior probe of the area,
  including the tree and nonfinite boundary probes and the supplemental
  lifetime, depth and signed-limit probes listed in the
  [memo](spec/QuartzCore/CALayer.md#oracle-answers). The rerun includes the
  17 added probes: all four each of `convert_singular_shear_*`,
  `convert_singular_translation_*`, and `convert_successive_tilts_*`,
  all three `frame_set_offset_anchor_*`, `sublayers_remove_duplicate`,
  and `sublayers_lifetime_repeated_commits`.
  They stay unskipped and are owed by `fix QuartzCore/CALayerOnTarget` after
  the declarations and CATransform3D implementation.

## UIKit/Snapshot

- `nested_views` requires UIKit and ProbeKit's UIKit snapshot API. The target
  snapshot support awaits `UIKit/SnapshotDeclarations` and
  `harness/probekit-snapshot`. See [the memo](spec/UIKit/Snapshot.md).
- `sample_offset_bounds` and `sample_translucent_child` require UIKit, the
  target's `CALayer.render(in:)` implementation and the target sampling API
  owed by `harness/probekit-view-samples` and subsequent rendering work.
  The public judge for `harness/probekit-view-samples-oracle` reports 0/3 PASS
  (3 FAIL), all build errors (`no such module 'UIKit'`).

## UIKit/SolidColorViews

- 2026-12-18 (baseline): `make conform FILTER=UIKit/SolidColorViews` reported
  `public 0/398 PASS (398 FAIL)`, with zero TRAP. Every public probe in this
  area fails to build on Linux (`no such module 'UIKit'`). This includes all
  nesting, ordering, opacity, hiding, translucent color, transform, radius,
  clipping and combined cases, including the 66 large-radius grids. The
  probes stay unskipped and are owed by `fix UIKit/SolidColorViewsOnTarget`
  after UIKit view and color support, `QuartzCore/LayerRender`, and
  `harness/probekit-view-samples`. See the [memo](spec/UIKit/SolidColorViews.md).

## CoreGraphics/CGAffineTransform

- 2026-12-18 The C-style functions and the constant of the transform (`CGAffineTransformMake`, `CGAffineTransformConcat`, `CGPointApplyAffineTransform`, `CGAffineTransformIdentity` and the like) are not declared, though they have documentation pages; the members of the structures cover what they do (`docs/spec/CoreGraphics/CGAffineTransform.md`, "Scope").
- 2026-12-18 `CGPoint.applying(_:)` for a `ProjectionTransform` is not declared and has no `api-docs` entry: the type is SwiftUI's.
- 2026-12-18 `CoreGraphics/CGAffineTransform/transform_reflected_name` and `CoreGraphics/CGAffineTransform/components_reflected_name` record importer-qualified names in `__C`. The target's Swift structures reflect their defining module, CoreGraphics. They await the imported C-type representation change described by ADR-0248. The target judge printed 297/299 public probes passing, with these two failures.

## UIKit/UIView

The members whose behavior the memo does not specify, and the entries without a compile probe, are in [the area's file](known-gaps/UIKit/UIView.md). `UIResponder` and `UIWindow` have class entries only, in areas of their own: none of their own members and none of their conformances is transcribed. `rootViewController` and `makeKeyAndVisible()` are for `UIKit/AppLaunch`.

- 2026-12-18 (baseline): `make conform FILTER=UIKit/UIView` reported
  `public 0/262 PASS (262 FAIL)`, with zero TRAP. All 262 public probes
  (every compile, value, callback, boundary and structural snapshot probe
  of the area) fail on Linux because UIKit is absent
  (`no such module 'UIKit'`). This includes the finite-neighbor and
  finite-all-components geometry probes, negative-index insertion callback
  probe, and the 32 later probes covering signed infinities, window tint
  callbacks, cross-tree rectangle conversion and window descent, as well
  as the six supplemental affine NaN and negative-infinite alpha probes
  and the extended cross-tree point conversion probe. The two supplemental
  mixed-sublayer index probes, `mixed_sublayers_at_2` and
  `mixed_sublayers_at_4`, and the three subsequent mixed-sublayer
  probes, `mixed_sublayers_below`, `mixed_sublayers_exchange_0_1` and
  `mixed_sublayers_exchange_0_2`, are also included, as are
  `viewWithTag_zero_tree` and `window_leaf_removal`.
  They remain unskipped and are owed by
  `UIKit/UIViewOnTarget`. See the [memo](spec/UIKit/UIView.md#oracle-answers)
  for the oracle observations.

## UIKit/UIColor

Probes of the area that stay unchanged and failing. The area adds no further probe for conversion
arithmetic or for the identity of instances. Keys are those of the golden of the same name.

| Probe | The oracle records | The target gives | Waits for |
|---|---|---|---|
| `reflect_UIColor` | `UIColor` | `UIKit.UIColor` | classes reflected as imported from Objective-C |
| `default_initializer` | `identical` true: two `UIColor()` are one object | `identical` false: a Swift initializer cannot return an existing object | allocation as a class cluster does it |
| `cgcolor_getRed` | for (0.2, 0.4, 0.6) the numbers 0.2, 0.4, 0.6 from device RGB (bits `3fc99999c0000000`, `3fd99999c0000000`, `3fe3333340000000`) and 0.252791, 0.480295, 0.664904 from generic RGB; for gray 0.18 the number 0.18 from device and gamma 2.2 gray (`3fc70a3d80000000`) and 0.236546 from generic gray (`3fce472280000000`) | other last bits of a converted component | conversion arithmetic |
| `cgcolor_getHue` | the hue, saturation and brightness of those components: 0.583333, 0.666667, 0.6 from device RGB and 0.57466, 0.619808, 0.664904 from generic RGB | other last bits, which follow from the components above | conversion arithmetic |
| `fixed_getWhite` | the white of the RGB colors: `red` 0.509031, `green` 0.863387, `blue` 0.273079, `cyan` 0.894975, `magenta` 0.568587, `yellow` 0.97287, `brown` 0.446891, `orange` 0.646809, `purple` 0.273048 | other last bits of a converted white | conversion arithmetic |
| `getWhite_rgb` | the same whites for the primaries and secondaries, 0.5 for (0.5, 0.5, 0.5), 0.383994 for (0.2, 0.4, 0.6), 0.446891 for (0.6, 0.4, 0.2), 0.450504 for (0.8, 0.2, 0.5) | other last bits of a converted white | conversion arithmetic |
| `conversion_device_rgb_getRed`, `conversion_extended_srgb_getRed`, `conversion_generic_rgb_getRed` | the bits of each getter equal those of the direct `CGColor` conversion to extended sRGB; the conversion through extended linear sRGB has other bits in most cases from device RGB and extended sRGB, and the same bits from generic RGB | other last bits in converted `CGColor` components, direct or by way of the linear space | conversion arithmetic |
| `conversion_device_rgb_getWhite`, `conversion_extended_srgb_getWhite`, `conversion_generic_rgb_getWhite` | the bits of each getter equal those of the direct conversion to extended gray; from generic RGB the way through linear sRGB has other bits in 8 of 21 cases | other last bits in converted `CGColor` components, direct or by way of the linear spaces | conversion arithmetic |

"Conversion arithmetic" is the rounding of Apple's transfer curves and matrices in `Float`
(`docs/spec/CoreGraphics/CGColor.md`, "Last bits"); the probes of `CoreGraphics/CGColor` that wait for
it are named in that section above. The probes record these bits as text, which is compared exactly.

The latest target judge of 207 public probes reported 195 PASS, with the same twelve failures.
Representative exact mismatches from its diagnostics are below. Each conversion
probe has at least one such mismatch. Hue and saturation are computed from the
converted RGB components, so their differences propagate from those inputs.

| Probe | Record and component index | Oracle bits | Target bits |
|---|---|---|---|
| `cgcolor_getRed` | `0.bits` [0] | `3fc99999c0000000` | `3fc99999a0000000` |
| `cgcolor_getHue` | `0.bits` [0] | `3fe2aaaaa7555556` | `3fe2aaaaac555554` |
| `fixed_getWhite` | `green.bits` [0] | `3feba0dd60000000` | `3feba0dd40000000` |
| `getWhite_rgb` | `1.bits` [0] | `3feba0dd60000000` | `3feba0dd40000000` |
| `conversion_device_rgb_getRed` | `3.directBits` [0] | `3fc99999c0000000` | `3fc99999a0000000` |
| `conversion_extended_srgb_getRed` | `0.stagedBits` [0] | `3ff0000020000000` | `3ff0000000000000` |
| `conversion_generic_rgb_getRed` | `0.directBits` [0] | `3ff02d1e60000000` | `3ff02d1e40000000` |
| `conversion_device_rgb_getWhite` | `1.getterBits` [0] | `3feba0dd60000000` | `3feba0dd40000000` |
| `conversion_extended_srgb_getWhite` | `1.getterBits` [0] | `3feba0dd60000000` | `3feba0dd40000000` |
| `conversion_generic_rgb_getWhite` | `2.directBits` [0] | `3fd4970dc0000000` | `3fd4970da0000000` |

Members and conformances with a documentation page that the area of fixed colors does not declare (`docs/spec/UIKit/UIColor.md`, "Scope"); none has an `api-docs` entry:

- 2026-12-18 `init(displayP3Red:green:blue:alpha:)`, `init(red:green:blue:alpha:exposure:)`, `init(red:green:blue:alpha:linearExposure:)`, `linearExposure`, `applyingContentHeadroom(_:)` and `standardDynamicRange`: they need spaces and headroom that `CoreGraphics` lacks.
- 2026-12-18 `init(named:)`, `init(named:in:compatibleWith:)`, `init(named:inBundle:compatibleWithTraitCollection:)` and `init(resource:)` (asset catalogs); `init(patternImage:)` (`UIImage` and patterns); `init(ciColor:)`, `init(CIColor:)` and `ciColor` (Core Image); `init(_:)` from SwiftUI's `Color`.
- 2026-12-18 `set()`, `setFill()` and `setStroke()` (the current drawing context), `accessibilityName`, `prominence`, `withProminence(_:)` and `UIColor.Prominence`.
- 2026-12-18 `init(coder:)` with the conformances `NSCoding` and `NSSecureCoding`, and the conformances `NSItemProviderReading` and `NSItemProviderWriting`.

Other gaps:

- 2026-12-18 Color literals: no documentation page was found under `UIColor`. Apple's official overlay (swift-5.0-RELEASE, `stdlib/public/SDK/UIKit/UIKit.swift`) shows the conformance to `_ExpressibleByColorLiteral`, whose initializer passes its `Float` values to `init(red:green:blue:alpha:)`, and the alias `_ColorLiteralType`. Not declared yet.
- 2026-12-18 `init(dynamicProvider:)`, `resolvedColor(with:)` and the adaptable colors are declared and trap. `UITraitCollection` is a name without members.
