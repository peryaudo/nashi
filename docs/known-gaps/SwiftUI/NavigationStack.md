<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/NavigationStack

The behavior this area covers is in [the memo](../../spec/SwiftUI/NavigationStack.md). The following is not covered. Unless marked "declared", the name has no
declaration on the target. "Declared" here means that it traps when used. Pages read 2026-12-20: those in the memo's table, under
https://developer.apple.com/documentation/swiftui, whose topic lists name the rest.

## Not verified against the oracle

No probe can deliver a touch in the oracle's host app ([TouchEvents](../../spec/UIKit/TouchEvents.md)). These follow the documentation alone, and unit tests on the target are to show them. They are never reported as matching.

- Pushing by a tap on a `NavigationLink`, by value and by destination, with the write to the bound path.
- A tap on a link that is disabled by a `nil` value, or that finds no destination.
- Popping by a tap on the back button, with the write to the bound path.
- Views pushed by destination over views pushed by value, and their removal when a value is pushed.

## Left out by the item's goal

- Split views: `NavigationSplitView` with its style, column, width and visibility modifiers and types; `NavigationLink.isDetailLink(_:)`; links that change the selection of a list in a leading column.
- Toolbar placements beyond the default: every member of `ToolbarItemPlacement` except `automatic`, that is `principal`, `status`, the ones for actions, `navigation`, `topBarLeading`, `topBarTrailing`,
  `topBarPinnedTrailing`, `bottomBar`, `bottomOrnament`, `keyboard`, `accessoryBar(id:)`, the titles and subtitles, `navigationBarLeading`, `navigationBarTrailing` and `init(id:)`.
- State restoration: `NavigationPath.codable`, `NavigationPath.CodableRepresentation` and the initializer from it. The path records which append/initialization overload was used for equality, but does not yet serialize elements.

## Not named by the goal

- Other ways to push: `navigationDestination(isPresented:destination:)`, `navigationDestination(item:destination:)`, and the deprecated initializers of `NavigationLink` with `isActive:`, or with `tag:` and `selection:`, and those for WatchKit.
- `NavigationLink` with a `LocalizedStringResource` as title, and the deprecated `init(_:destination:)` with a view in place of a closure.
- `EnvironmentValues.dismiss` with `DismissAction`, and `isPresented`.
- `NavigationView`, `navigationViewStyle(_:)` (declared), `StackNavigationViewStyle` (declared), `NavigationViewStyle` and its other styles. The backlog item `SwiftUI/NavigationView` has them.
- The bar: `navigationBarTitleDisplayMode(_:)`, `navigationBarBackButtonHidden(_:)`, `navigationBarHidden(_:)`, `navigationBarItems`, `navigationBarTitle(_:displayMode:)`, `NavigationBarItem`, `toolbarTitleDisplayMode(_:)`, `navigationSubtitle(_:)`,
  `navigationDocument(_:)`, the title menu, `toolbarRole(_:)`, and the visibility, background and color scheme of a toolbar.
- `navigationTitle(_:)` and `navigationBarTitle(_:)` with a `Text`, a `LocalizedStringResource` or a binding.
- `toolbar(content:)` whose content is plain views without a `ToolbarItem`, `toolbar(id:content:)`, `toolbar(removing:)`.
- Other toolbar content: `ToolbarItemGroup`, `ToolbarItem` with an id, `ToolbarSpacer`, `DefaultToolbarItem`, `ToolbarTitleMenu`, `ToolbarOverflowMenu`, `CustomizableToolbarContent`, and the modifiers of `ToolbarContent`. Two or more items in one
  `toolbar` closure and an `if` in it need `buildBlock` with two to ten parameters, `buildIf`, `buildEither` and `buildLimitedAvailability` of `ToolbarContentBuilder`.
- The overflow of toolbar items that do not fit.

The entries of the types named here that exist are under `SwiftUI/<Type>`, which are not target areas, with `membersTranscribed` false. What is missing stays so until these areas are queued.

## The bar's look and its transitions

- The swipe back, the menu of a long press on the back button, the large title that moves into the bar while the content scrolls, and custom transitions (`navigationTransition(_:)`).
- The frames during a push or a pop. Probes record the state at rest.
- The glass of the bar and of its items, and the back indicator, as in [UINavigationController](../UIKit/UINavigationController.md).

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: a binding that refuses or changes what the stack writes, a destination that changes the path whenever it appears, a title that follows a measured frame.
- Non-finite and degenerate input: a stack in a frame of zero size or inside another stack, a toolbar item of zero, negative or infinite size, very long paths, and elements whose `Hashable` conformance is inconsistent.

## Public checks blocked at compilation

The target conformance run reported 9/80 PASS and 71 FAIL. The mounted-view probes use
`GeometryProxy.safeAreaInsets`, which has no declaration in the target or its API inventory.
The oracle goldens contain the measured insets, frames, snapshots and counts. The target
produces a compiler diagnostic (`value of type 'GeometryProxy' has no member 'safeAreaInsets'`)
for these mounted-view probes, so there is no target observation to compare yet.

- `append_three_batch`, `array_bound_round_trip`, `bound_empty`, `bounded_stack`, `button_control`, `combined_titles`, `conditional_destination`, `destination_below_registration`, `destination_capture_revision`, `destination_environment`, `destination_inside_destination`, `destination_link`, `destination_outside_stack`, `disabled_link`, `duplicate_modifiers`, `empty_title`, `fixed_content`.
- `initial_multiple`, `initial_single`, `interpolated_title`, `legacy_title`, `link_font_environment`, `link_list_row`, `missing_destination`, `missing_link`, `mixed_types`, `nested_titles`, `nil_link`, `optional_destination`, `outside_link`, `outside_title`, `owner_root_revision`, `pop_multiple`.
- `push_pop_repeat`, `push_three_batch`, `push_three_turns`, `push_untitled`, `push_without_root_title`, `repeat_element`, `replace_equal`, `replace_last`, `replace_middle`, `replace_same_count`, `safe_area_ignored`, `sibling_destinations`, `sibling_titles`, `stack_below_sibling`, `state_after_round_trip`, `state_when_middle_changes`, `state_when_value_changes`.
- `title_change`, `title_toggle`, `title_without_stack`, `titled_flexible`, `titled_list`, `toolbar_child_modifier`, `toolbar_destination`, `toolbar_environment`, `toolbar_flexible`, `toolbar_outside`, `toolbar_push_pop`, `toolbar_resize`, `toolbar_small`, `toolbar_tall`, `toolbar_titled`, `toolbar_two_modifiers`, `toolbar_untitled`, `toolbar_wide`, `untitled_flexible`, `value_link`, `vertical_content`.

The target-only test `SwiftUIAppSceneTests.testHostedNavigationLinkAndBackTap` exercises the
bound path and direct destinations via injected touches, including a back tap from each. The selected target test passed with zero failures. The other target-only tap cases remain unverified.
