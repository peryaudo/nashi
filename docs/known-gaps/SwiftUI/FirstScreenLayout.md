<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/FirstScreenLayout

The item requires preserving SwiftUI's passing public probes. The full public
judge before the overlay probe repair reported 1528/1644 PASS (115 FAIL, 1 TRAP),
with no failures listed in `conformance/PASSING.txt`. `toggle_initially_on_cycle`
passed in that run. After the repair, the focused Layout judge reports 157/157
PASS, including `overlay_group_modifiers`. The remaining public failures from
the full run concern existing area gaps outside the five layout rules of this item.
Existing area gaps describe the underlying limitations.

After rebasing onto the search-session changes, the Layout judge again reports
157/157 PASS, and FormControls reports 60/66 PASS, including
`toggle_initially_on_cycle`. The independent `test_swiftui_first_screen_layout`
unit test also passes. The module-wide judge reports 1548/1681 PASS,
130 FAIL, 2 QUARANTINED and 1 TRAP. Searchable and SearchableField report
19/20 and 23/23 PASS respectively, the same counts as the Searchable item.

## Open oracle coverage

The two admitted probes close this item's probe set. The following variations
of the five rules are not verified against the oracle:

- Conditional navigation lists with outer `ignoresSafeArea` and nonzero
  horizontal safe-area insets, or a proposed navigation stack frame entirely
  outside the safe area. Record the bar, expanded title and scrolling region.
- Empty and single-member groups under chained frame and padding modifiers.
  Record the enclosing stack size and the individual member frames.
- Nested explicit overlay stacks with flexible children and noncenter
  alignment. Record the base, stack and child frames.

These cases remain open with the evidence described in the
[NavigationStack](../../spec/SwiftUI/NavigationStack.md) and
[Layout](../../spec/SwiftUI/Layout.md) memos.

## Existing public failures

- [Appearance](Appearance.md): `with_animation_appear`, `with_animation_nested`.
- [EnvironmentTraits](EnvironmentTraits.md): `blur_profile_10_opaque`, `blur_profile_10_transparent`, `blur_profile_1_opaque`, `blur_profile_1_transparent`, `blur_profile_2_opaque`, `blur_profile_2_transparent`, `blur_profile_4_opaque`, `blur_profile_4_transparent`, `blur_update_positive`.
- [FirstAppInventory](FirstAppInventory.md): `compile_PreviewProvider_inheritance`, `compile_ViewBuilder_conditional_constraint`, `compile_ViewBuilder_conditional_type`.
- [FormControls](FormControls.md): `composition_tree`, `picker_ideal_five_long`, `picker_ideal_five_mixed`, `picker_ideal_size`, `picker_ideal_two_long`, `picker_ideal_two_mixed`.
- [List](List.md): `scroll_generated_headers`, `scroll_round_trips`, `scroll_rows`, `scroll_static_rows`.
- [NavigationStack](NavigationStack.md): `append_three_batch`, `array_bound_round_trip`, `bounded_stack`, `combined_titles`, `conditional_destination`, `destination_below_registration`, `destination_capture_revision`, `destination_environment`, `destination_inside_destination`, `destination_outside_stack`, `duplicate_modifiers`, `fixed_content`, `initial_multiple`, `initial_single`, `interpolated_title`, `legacy_title`, `missing_destination`, `mixed_types`, `nested_titles`, `optional_destination`, `owner_root_revision`, `pop_multiple`, `push_pop_repeat`, `push_three_batch`, `push_three_turns`, `push_untitled`, `push_without_root_title`, `repeat_element`, `replace_equal`, `replace_last`, `replace_middle`, `replace_same_count`, `safe_area_ignored`, `sibling_destinations`, `sibling_titles`, `stack_below_sibling`, `state_after_round_trip`, `state_when_middle_changes`, `state_when_value_changes`, `title_change`, `title_toggle`, `titled_flexible`, `titled_list`, `toolbar_destination`, `toolbar_push_pop`, `toolbar_titled`, `value_link`, `vertical_content`.
- [NavigationView](NavigationView.md): `titled_columns_style` (trap).
- [Searchable](Searchable.md): `state_on_appear`.
- [SystemFont](SystemFont.md): `bold_styles`, `list_section_titles`, `navigation_view_fixed_flag_content`, `navigation_view_fixed_flag_default`, `navigation_view_inner_style`, `navigation_view_item_resize`, `navigation_view_stack_flag_default`, `navigation_view_stack_flag_explicit_style`, `navigation_view_title_change_default`, `navigation_view_title_change_styled`, `navigation_view_titled_default`, `navigation_view_titled_explicit_style`, `navigation_view_titled_stack_style`, `navigation_view_untitled_default`, `navigation_view_untitled_fixed`, `resting_first_screen_chain`, `resting_first_screen_reordered`, `resting_refreshable_fixed`, `resting_refreshable_idle_flag`, `resting_refreshable_titled`, `resting_refreshable_uikit_fixed`, `resting_refreshable_uikit_list`, `resting_searchable_automatic`, `resting_searchable_fixed`, `resting_searchable_prompt`, `resting_searchable_stack`, `resting_searchable_titled`, `resting_searchable_uikit_default`, `resting_searchable_uikit_prompt`, `resting_toolbar_counted_empty`, `resting_toolbar_empty_builder`, `resting_toolbar_empty_view`, `resting_unmodified_list`, `unknown_face_comparison`.
- [Searchable's SystemFont transitions](Searchable.md#public-probe-differences): `search_transition_batched_binding`, `search_transition_binding_update`, `search_transition_dismiss_empty`, `search_transition_dismiss_search_only`, `search_transition_equal_binding`, `search_transition_initial_binding`, `search_transition_is_searching_only`, `search_transition_key_clear_prompt`, `search_transition_key_empty_prompt`, `search_transition_key_prompt`, `search_transition_search_environment`, `search_transition_state_on_appear`, `search_transition_string_clear_prompt`, `search_transition_string_empty_prompt`, `search_transition_string_prompt`. The Searchable item also records the quarantined `search_transition_clear_binding` and `search_transition_dismiss_inactive` cases.
- [Text](Text.md): `height_constraint`.
- [Updates](Updates.md): `disappear_multiple_members`, `modifier_receive_state`, `task_started_by_appearance`.
- [ViewCore](ViewCore.md): `environment_default_locale_and_traits`.
- [WitnessInventory](WitnessInventory.md): `body_kind_Group_Scene`, `body_kind_Group_View`, `default_shape_type_names`.
