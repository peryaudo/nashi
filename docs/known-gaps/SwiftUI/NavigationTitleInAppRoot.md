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

The app installs its list after initially displaying non-scrolling content in
the titled stack. The repair retains that installation context for the list's
top material. `resting_first_screen_chain` and `titled_list` record a hidden
zero-frame top image for initially mounted short lists. The app recording
supplies the expanded top image geometry, while the precise reason for its
activation is an inference. A hosting-controller unit test exercises the
transition using different content, and checks the title and material frames.

## Not verified against the oracle

- The same transition in an independently mounted hosting controller, and a
  scene that starts with the list already present. Record the top image before
  and after the transition, including its frame, visibility and opacity.
- The transition with no search field, an empty title, a nonempty search
  binding or a different toolbar configuration, and returning from a pushed
  destination to such a list. Record the title and both edge material groups.
- The geometry at other screen sizes, nonzero horizontal safe-area insets,
  and the appearance of the material during scrolling. Material rendering and
  exact system-font widths remain open.

The ten `SwiftUI/SystemFont/list_upper_material_*` recordings use ForEach
rows of varying heights and counts, with and without links. All record the
upper image hidden, while the explicit-row full-chain recording and loaded
app list show it. The independent comparison still needs explicit and
ForEach row construction with the same content and dimensions, both initially
mounted and installed after an existing titled non-scrolling view. Record
scroll geometry and both material groups' frames, visibility and alpha at
each settled stage. The existing observations do not establish the material
visibility rule across those construction and update histories.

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
