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

## Open: seen with the first app's scenario

- The traits of a pushed screen's large title are known only for a scrolling list (the memo, "Title accessibility fields"); what a pushed screen without one has is not
  recorded, and the target gives it the header trait alone. An app scenario with such a screen would settle it.
- A `NavigationLink` in a `List` takes a tap on its label only, not on the rest of its row. No golden records a tap on a row; an app scenario that taps a row beside
  its label would settle it.

## Left out by the item's goal

- Split views: `NavigationSplitView` with its style, column, width and visibility modifiers and types; `NavigationLink.isDetailLink(_:)`; links that change the selection of a list in a leading column.
- Toolbar placements beyond the default: every member of `ToolbarItemPlacement` except `automatic`, that is `principal`, `status`, the ones for actions, `navigation`, `topBarLeading`, `topBarTrailing`,
  `topBarPinnedTrailing`, `bottomBar`, `bottomOrnament`, `keyboard`, `accessoryBar(id:)`, the titles and subtitles, `navigationBarLeading`, `navigationBarTrailing` and `init(id:)`.
- State restoration: `NavigationPath.codable`, `NavigationPath.CodableRepresentation` and the initializer from it. The path records which append/initialization overload was used for equality, but does not yet serialize elements.

## Not named by the goal

- Other ways to push: `navigationDestination(isPresented:destination:)`, `navigationDestination(item:destination:)`, and the deprecated initializers of `NavigationLink` with `isActive:`, or with `tag:` and `selection:`, and those for WatchKit.
- `NavigationLink` with a `LocalizedStringResource` as title, and the deprecated `init(_:destination:)` with a view in place of a closure.
- `EnvironmentValues.dismiss` with `DismissAction`, and `isPresented`.
- `NavigationView`, `navigationViewStyle(_:)`, `StackNavigationViewStyle`, `NavigationViewStyle` and its other styles: [the area SwiftUI/NavigationView](NavigationView.md).
- The bar: `navigationBarTitleDisplayMode(_:)`, `navigationBarBackButtonHidden(_:)`, `navigationBarHidden(_:)`, `navigationBarItems`, `navigationBarTitle(_:displayMode:)`, `NavigationBarItem`, `toolbarTitleDisplayMode(_:)`, `navigationSubtitle(_:)`,
  `navigationDocument(_:)`, the title menu, `toolbarRole(_:)`, and the visibility, background and color scheme of a toolbar.
- `navigationTitle(_:)` and `navigationBarTitle(_:)` with a `Text`, a `LocalizedStringResource` or a binding.
- `toolbar(content:)` whose content is plain views without a `ToolbarItem`, `toolbar(id:content:)`, `toolbar(removing:)`.
- Other toolbar content: `ToolbarItemGroup`, `ToolbarItem` with an id, `ToolbarSpacer`, `DefaultToolbarItem`, `ToolbarTitleMenu`, `ToolbarOverflowMenu`, `CustomizableToolbarContent`, and the modifiers of `ToolbarContent`. Two or more items in one
  `toolbar` closure and an `if` in it need `buildBlock` with two to ten parameters, `buildIf`, `buildEither` and `buildLimitedAvailability` of `ToolbarContentBuilder`.
- The overflow of toolbar items that do not fit.

The entries of the types named here that exist are under `SwiftUI/<Type>`, which are not target areas, with `membersTranscribed` false. What is missing stays so until these areas are queued.

## The bar's look and its transitions

- The swipe back, the menu of a long press on the back button, the motion of the large title into the bar while the content scrolls, and custom transitions (`navigationTransition(_:)`).
- [The bar over a scrolled list](../../spec/SwiftUI/NavigationStack.md#the-bar-over-scrolled-content): the titles and offsets
  follow the oracle; the gradient of the list's ground color that stands for the fade is the target's own. The list's insets and
  the bar's frame stay the expanded ones while the title is collapsed, not verified. A bar over other scrolled content is not
  changed.
- Open, not verified against the oracle: whether `setContentOffset` at d = 49, 50 or 51 past rest collapses an expanded large
  title (the goldens bound this by 48 and 52), and at any d above 44 and below 60 expands a collapsed one (a collapsed title
  expands at 44 and stays at 60; the target switches at 52); and the list's `adjustedContentInset` and the navigation bar's frame at d = 60.
- Open, not verified against the oracle: a set of 60 past rest on a large-title list whose content fits (2 rows of 44 points),
  and a long list collapsed at 200 past rest whose rows are then reduced to 2: the offset past rest and both titles' frames and
  opacity at rest. A review finding reports that the target returns to the resting offset with the large title expanded.
- Public `scrolled_title_small_offsets`, `scrolled_title_switch_offsets`, `scrolled_title_far_offset`,
  `scrolled_title_descending_offsets` and `scrolled_title_fine_offsets` fail by the x and width of the title labels alone, from
  the replacement font's advances (below).
- The frames during a push or a pop. Probes record the state at rest.
- The glass of the bar and of its items, and the shape of the back indicator, as in [UINavigationController](../UIKit/UINavigationController.md).

- The shape behind a text button ([memo](../../spec/SwiftUI/NavigationStack.md#the-shape-behind-a-text-button-in-the-bar)) is one color,
  with one simple [shadow and rim](../../spec/SwiftUI/NavigationStack.md#the-shadow-and-the-rim), not the material's pixels: the
  dependence on the backdrop (255, 220, 173 over the probe's painted color) is not drawn (PROMPT.md §8, L5). Its dark color
  ([Appearance](Appearance.md#the-dark-style)) is not observed. Every shown item has the shape; the padding around an item that is not a `Button`, a `NavigationLink` among them, is not
  observed either. `ToolbarSpacer` and `sharedBackgroundVisibility(_:)`, which would split the shape, are not declared. Probes left quarantined or failing for these shapes are in
  [SystemFont](SystemFont.md#the-shapes-behind-the-bars-buttons). The width of a shape
  follows the replacement font's text ([SystemFont gaps](SystemFont.md#the-shapes-behind-the-bars-buttons)).
- The circle behind the back button is drawn the same way and left out beside a back title; its dark color is not observed. The color of the back button's mark is open for
  `SwiftUI/ControlIcons`.

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: a binding that refuses or changes what the stack writes, a destination that changes the path whenever it appears, a title that follows a measured frame.
- Non-finite and degenerate input: a stack in a frame of zero size or inside another stack, a toolbar item of zero, negative or infinite size, very long paths, and elements whose `Hashable` conformance is inconsistent.

## Public check differences

With the back indicator's views the public target judge reports **39/81 PASS, 42 FAIL**. No probe differs in a back-button node any
more. What remains is the title widths of the replacement font and the retained hidden label.

The earlier result was 33/81. The judge limits the number of differences printed per probe unless run verbosely.
The adjacent UIKit/UINavigationController, SwiftUI/ViewCore and SwiftUI/List reruns retained their documented baselines of 347/360,
234/235 and 58/62 passing respectively, with the same failing probe names.

The revised `repeat_element` records the two separately mutated heights of 40 and 50, then height 40 again after popping the
second instance. The target result records the same frames, including the unchanged covered root frame. The remaining failures
for this probe are title widths and the extra hidden label. In `stack_below_sibling`, the supported setup
color builds and both recordings give a bar at [0, 272, 402, 106] and root at [0, 378, 402, 462]. Its title snapshot still differs.
The preceding screen's appearance and disappearance in `conditional_destination`, and the departing item's frame and disappearance
order in `toolbar_destination`, no longer appear among the reported differences. The sibling disappearance order also agrees.

### Title snapshots and font geometry

The configured system font has different advances from the simulator's. The oracle gives the large title Root width 74.333333
and its inline title width 37.0, while the target gives 77.666667 and 39.0. Its inline title origin consequently also differs.
The initial or subsequent title snapshots of the following public probes report width or horizontal-position differences:

- `append_three_batch`, `array_bound_round_trip`, `bounded_stack`, `combined_titles`, `duplicate_modifiers`, `fixed_content`.
- `interpolated_title`, `legacy_title`, `missing_destination`, `mixed_types`, `nested_titles`, `optional_destination`.
- `push_pop_repeat`, `push_three_batch`, `push_three_turns`, `repeat_element`, `safe_area_ignored`, `sibling_titles`, `stack_below_sibling`, `state_after_round_trip`.
- `title_change`, `title_toggle`, `titled_flexible`, `toolbar_destination`, `toolbar_push_pop`, `toolbar_titled`, `vertical_content`.

The large title New in `combined_titles` is 70 points wide on the target and 71.333333 in the oracle; Inner in `nested_titles`
is 83.333333 versus 81.333333. First in `sibling_titles` is 74 versus 71, and Title 0 in `title_change` is 97.666667 versus 99.
The target's inline title origin differs from the oracle by one pixel in `interpolated_title` (188.666667 versus 188.333333)
and `title_toggle` (183.666667 versus 183.333333). The bounded stack's large title now starts at the same inset origin.

### Pushed-screen structure and retained bar labels

The back indicator's public views agree (`destination_environment`, `destination_outside_stack`, `push_untitled`,
`push_without_root_title`, `sibling_destinations` and `value_link` pass; `initial_multiple` and `initial_single` differ in title
widths only). The retained hidden label still differs:

- `conditional_destination`, `destination_below_registration`, `destination_inside_destination`: after a path or registration update the oracle records one bar label and the target records none.
- `destination_capture_revision`, `owner_root_revision`, `pop_multiple`, `replace_equal`, `replace_last`, `replace_middle`, `replace_same_count`, `state_when_middle_changes`, `state_when_value_changes`: following the recorded updates the oracle has three bar labels and the target has two. The extra label has empty text, a 17-point font, zero height and is hidden in the oracle.
- `mixed_types`: in `step1Tree` and `step2Tree` the target's retained label is a plain `UILabel` and so a node of the snapshot. The
  oracle counts it among the bar's labels but records no node for it.

The same hidden-label difference is reported by the already-listed title-snapshot probes `missing_destination` (one label versus none),
`push_three_turns`, `repeat_element`, and `state_after_round_trip` (three versus two). The cache's insertion and retention conditions
on subsequent settled observations remain open in the memo. No probe supplies a different visible title for these hidden labels.

### List snapshot structure

`titled_list`: the node sequence agrees with the oracle's; the large and inline title widths differ.

The target-only test `SwiftUIAppSceneTests.testHostedNavigationLinkAndBackTap` exercises the bound path and direct destinations
via injected touches, including a back tap from each, plus external updates through a projected state binding without the owner
reading the path in its body and returning from a displayed unresolved path element with a trailing unpresented element.
The selected target test passed with zero failures. These cases have no tap observations on the oracle. The other target-only tap
cases remain unverified.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:3742: The width and position of the shape behind a navigation bar text button whose title is narrower than 16 points, such as Button(action:label:) with Text("A") in a ToolbarItem.
- A review finding that names a holdout probe is open, not verified against the oracle: The drawn color, size and position of the shape behind a navigation bar text button, compared with an oracle drawing on the target, such as for Button(action:label:) with a plain Text in a ToolbarItem.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:2226: The shape around a toolbar item that is hidden and then decorated, such as Button(action:label:).hidden().background(Color) or .overlay, in a ToolbarItem.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:2648: The shape around a toolbar Button whose label alone is hidden, such as Button(action:label:) with Text("x").hidden() as the label.
