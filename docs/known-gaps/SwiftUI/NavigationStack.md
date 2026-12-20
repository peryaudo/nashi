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

## Public check differences

The latest target run of `make conform FILTER=SwiftUI/NavigationStack` reported **33/81 PASS, 48 FAIL**. The new
`GeometryProxy.safeAreaInsets` compile witness and the path value probes pass. None of the mounted-view probes crashed or timed out.
The judge prints a limited number of differences for each failed probe; the following records the observed failures. The adjacent List judge reported 58/62 PASS, the UIKit/UINavigationController judge reported 347/360 PASS, and the ViewCore judge reported 234/235 PASS, each with exactly its prior documented failure set.

### Title snapshots and font geometry

The oracle snapshots contain the title UILabel's `text` metadata. The target snapshot recorder in
`conformance/ProbeKit/Sources/UIKitSnapshot.swift` sets `text` to nil for every target view, including UILabels whose text and font
are implemented. Both large and inline title labels therefore have missing `text` fields in the target snapshot. The configured
system font also gives different label widths, for example 77.666667 points for the large title Root where the oracle gives 74.333333.
These public probes report those differences in their initial or subsequent title snapshots:

- `append_three_batch`, `array_bound_round_trip`, `bounded_stack`, `combined_titles`, `duplicate_modifiers`, `fixed_content`.
- `interpolated_title`, `legacy_title`, `missing_destination`, `mixed_types`, `nested_titles`, `optional_destination`.
- `push_pop_repeat`, `push_three_batch`, `push_three_turns`, `safe_area_ignored`, `sibling_titles`, `state_after_round_trip`.
- `title_change`, `title_toggle`, `titled_flexible`, `toolbar_destination`, `toolbar_push_pop`, `toolbar_titled`, `vertical_content`.

The judge also reports the bounded stack's large title starting at x=67 on the target and x=51 in the oracle. The large title New
in `combined_titles` is 70 points wide on the target and 71.333333 in the oracle; Inner in `nested_titles` is 83.333333 versus
81.333333. First in `sibling_titles` is 74 versus 71, and Title 0 in `title_change` is 97.666667 versus 99. The target's inline title
origin differs from the oracle by one pixel in `interpolated_title` and `title_toggle`.

### Pushed-screen structure and retained bar labels

The oracle records the back indicator's public UIImageView and UIView descendants. The target has a working back action and
its bar and title descendants, but lacks those additional image and decoration views. On untitled pushed screens the public node
sequence is `[UIView, UIImageView, UIView, UIImageView]` in the oracle and `[UIView]` on the target. Inline titled screens have a
leading UILabel in both sequences, and large titled screens have two. This is reported by:

- `destination_environment`, `destination_outside_stack`, `initial_multiple`, `initial_single`, `push_untitled`, `push_without_root_title`, `value_link`.
- `destination_below_registration`, `destination_inside_destination`: after the next path update the oracle records one bar label and the target records none.
- `destination_capture_revision`, `owner_root_revision`, `pop_multiple`, `replace_equal`, `replace_last`, `replace_middle`, `replace_same_count`, `state_when_middle_changes`, `state_when_value_changes`: after the recorded update the oracle has three bar labels and the target has two. The extra label is hidden, with zero height in the oracle.

### Other recorded differences

| Probe | Oracle | Target |
|---|---|---|
| `conditional_destination` | After registration becomes available the covered root retains its [0, 62, 402, 778] frame. The missing destination also has the back-indicator view sequence. | The covered root records [0, 0, 0, 0] and the bar has only a foreground UIView. |
| `repeat_element` | The top duplicate's frame stays [166, 489, 70, 30] after invoking the journal's one state action for both duplicate names. | The frame changes to [166, 484, 70, 40]. The action names do not distinguish the two instances, so the measured change does not identify the intended recipient. The back-indicator views also differ. |
| `sibling_destinations` | The covered second sibling disappears before the first. | The callbacks occur first, then second. The back-indicator views also differ. |
| `titled_list` | Snapshot public sequence UIView, UILabel, UIView, UIView, UIImageView, UIView, UILabel, UIView. | UIView, UIView, UILabel, UIView. |
| `stack_below_sibling` | The bar is [0, 272, 402, 106] and the root is [0, 378, 402, 462]. | Build error: `Color` has no member `blue`. The sibling color is setup, and the supported `Color(UIColor.blue)` can supply it. |

The target-only test `SwiftUIAppSceneTests.testHostedNavigationLinkAndBackTap` exercises the bound path and direct destinations
via injected touches, including a back tap from each, plus external updates through a projected state binding without the owner
reading the path in its body. The selected target test passed with zero failures. The other target-only tap cases remain unverified.
