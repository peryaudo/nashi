<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/NavigationTitleInAppRoot

The launch recording of `apps/clean-architecture-swiftui/recorded-trees.json`
already has a scrolling large title, top and bottom material groups, and the
inline title. The launch comparison on the item base reports a difference in
`tree[0].children`. A diagnostic of the compared public nodes shows the target
already has the large title and both groups in their recorded order. Its top
image is hidden with a zero frame, while the recording shows a visible image
at (-120, -166, 642, 332) with alpha 0.01. The large title's target width is
159 points and the recorded width is 155.333333 points. Width remains subject
to the substitute system font and the app label tolerance.

The app's toolbar item gives the list's top material image
([observations](../../spec/SwiftUI/SearchableField.md#upper-material-image-of-a-short-list)).
An earlier repair attributed it to the replacement of the screen's first
content; later recordings contradict that.

The step `country` of the recording shows the image also on a pushed short list
without a search field, so the target no longer asks for one.

## Not verified against the oracle

- A toolbar item on a short list with an inline title, on a pushed screen with a
  large title, and on the first screen after returning from a pushed
  destination. The goldens show the upper image for a first screen alone; in
  these cases the target keeps it hidden, except on a searchable list that
  replaced the screen's content. Record both edge material groups.
- The geometry at other screen sizes, nonzero horizontal safe-area insets,
  and the appearance of the material during scrolling. Material rendering and
  exact system-font widths remain open.

The ten `SwiftUI/SystemFont/list_upper_material_*` recordings, which have no
toolbar item, all record the upper image hidden.

## Target verification

`make build` succeeded. The independent first-screen layout unit test failed
before the source repair on the top material image assertion, then passed
with the repair. Replaying the launch after the repair shows the title,
material fills, both image frames and their order in agreement, subject to
substitute font width and floating-point roundoff. The complete launch
comparison still fails at `tree[0].children`; the later public nodes include
other controls outside this item's scope.

The focused `make conform FILTER=SwiftUI/NavigationStack` reports 33/81 PASS,
48 FAIL, matching the documented area baseline. The remaining failures are
listed in [NavigationStack](NavigationStack.md) and
[FirstScreenLayout](FirstScreenLayout.md). Their names are:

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
