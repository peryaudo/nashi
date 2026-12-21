<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/NavigationLargeTitleDrawn

The large title in the ordinary and list-backed stacks is now drawn by
`UILabel`. The target scene test samples the label's frame and its surroundings
using the same bitmap transform as session screenshots. The title owners
supply the label color. Search placeholders, refresh status, back-button
titles and ordinary labels still await their drawing behavior and colors.
The revised scene test also verifies the inline navigation title has rendered
contents while ordinary and back-button title labels have none. The build
and revised test passed.

Exact glyph shape and advances depend on the substitute font. Long-title
truncation, multiline layout and dark appearance remain unverified, as described
in [the UIKit memo](../../spec/UIKit/UINavigationController.md).

The launch comparison of `clean-architecture-swiftui` before and after the drawing fix
reported `tree[0].children[2] UILabel: key "accessibility" is missing`. The
accessibility tree and other structural comparisons are separate work.

The focused `SwiftUI/NavigationStack` public judge reported 33/81 PASS and
48 FAIL, the same counts as the earlier baseline. The baseline failing names
and their causes are listed in [NavigationStack](NavigationStack.md) and
[NavigationTitleInAppRoot](NavigationTitleInAppRoot.md). The `UIKit/UINavigationController` public judge likewise reported its baseline
347/360 PASS and 13 FAIL. The missing declarations and back-indicator
structure are documented in [UINavigationController](../UIKit/UINavigationController.md).

The earlier 48 NavigationStack failures are:

- `append_three_batch`, `array_bound_round_trip`, `bounded_stack`,
  `combined_titles`, `conditional_destination`, `destination_below_registration`,
  `destination_capture_revision`, `destination_environment`,
  `destination_inside_destination`, `destination_outside_stack`,
  `duplicate_modifiers`, `fixed_content`, `initial_multiple`, `initial_single`,
  `interpolated_title`, `legacy_title`, `missing_destination`, `mixed_types`,
  `nested_titles`, `optional_destination`, `owner_root_revision`, `pop_multiple`,
  `push_pop_repeat`, `push_three_batch`, `push_three_turns`, `push_untitled`,
  `push_without_root_title`, `repeat_element`, `replace_equal`, `replace_last`,
  `replace_middle`, `replace_same_count`, `safe_area_ignored`,
  `sibling_destinations`, `sibling_titles`, `stack_below_sibling`,
  `state_after_round_trip`, `state_when_middle_changes`, `state_when_value_changes`,
  `title_change`, `title_toggle`, `titled_flexible`, `titled_list`,
  `toolbar_destination`, `toolbar_push_pop`, `toolbar_titled`, `value_link`,
  `vertical_content`.

The 13 UIKit navigation failures are:

- `compile_UINavigationBar_delegate`, `compile_protocols_UINavigationBar`,
  `compile_protocols_UINavigationController`, `compile_UINavigationController_toolbar`,
  `compile_UINavigationController_barHideOnSwipeGestureRecognizer`,
  `compile_UINavigationItem_backAction`, `compile_UINavigationItem_additionalOverflowItems`,
  `compile_UINavigationItem_overflowPresentationSource`, `compile_UINavigationItem_titleMenuProvider`,
  `compile_UINavigationItem_documentProperties`, `compile_UINavigationItem_renameDelegate`,
  `compile_UINavigationItem_searchController`, `snapshot_pushed_back`.
