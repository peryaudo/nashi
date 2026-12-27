<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps of SwiftUI/TabView

Spec memo: [docs/spec/SwiftUI/TabView.md](../../spec/SwiftUI/TabView.md). What is listed here is not implemented. What has no declaration fails to compile on the target.

## Not matched

- `pushed_page_hides_tinted_bar` records the root `List` scroll container as `UICollectionView`, which the target does not declare. The target mounts a `UIScrollView`. The oracle also records a transparent full-width view and an oversized transparent image below the root list. The recording does not establish their ownership or how their geometry depends on the scroll content and bar configuration.

- The image view of a symbol without a recording is 29 by 29. A symbol the icon table lacks traps as `Tab.init(_:systemImage:content:)`, as does a name that may not exist at all, except the four recorded.
- A `tabItem` inside the body of the view in a `Tab` traps as `View.tabItem(_:)`. In the older form `tabItem`, `tag` and `badge` in a custom view's body are read where they end it; below another modifier or in a condition each traps with its own name, unless it is a picker's own tag.
- Open. Disputed probe finding 518b510f267c6f7a: where the items of the bar stand with four items, and with a title or image wider than an item's usual width at two and five items.
  - The oracle records, at 402 by 874: with four items, the image centers of three (x 74.17, 158.83 and 243.83; the fourth symbol draws no image) and no title center (`bar_symbol_sizes`).
    Beside a long title at two and five items, only which gaps between images are wider than usual, with the image sizes and rows (`elements_second_selected`, `elements_content_labels`).
  - The target puts four items' middles at ∓42.17 and ∓126.83 from the screen's middle, the fourth mirroring the first.
    With a wide item it gives that item its image's or title's width and 32, and the others share the rest of the screen's width less 58; title widths are the substitute font's, not the system's.
  - A recording could settle it that gives every title and image center, and every title label's width, for four items whose symbols all draw, and for titles of several lengths and images of several widths at two and five items.
- A label of a tab may hold `Text`, `Image`, a `Label` made of them, and containers of them. Other views trap as `View.tabItem(_:)`.
- The bar has no glass material: its plate is one color with the shadow and rim of a navigation bar's shapes (ADR-0301), and no recording places
  that shadow for this bar. It has no animation, and content does not scroll under it.

## Not declared

- `TabRole` (`search`, `prominent`) and every `Tab` initializer with `role:`.
- The `Tab` initializers with a `LocalizedStringResource` title, and `badge(_:)` with a `LocalizedStringResource` on `View` and `TabContent`.
- `TabContentBuilder.buildIf`, `buildEither` and `buildLimitedAvailability`: `if`, `else`, `switch` and availability checks between tabs.
- `ForEach`, `Group`, `AnyTabContent` and `TabSection` as `TabContent`; `TabSectionExpansion`.
- The other `TabContent` modifiers: the accessibility ones (`accessibilityLabel`, `accessibilityValue`, `accessibilityHint`, `accessibilityIdentifier`, `accessibilityInputLabels`), `disabled`,
  `hidden`, `contextMenu`, `popover`, `swipeActions`, `help`, `sectionActions`, `draggable`, `dropDestination`, `springLoadingBehavior`, `tabPlacement`, `defaultVisibility`,
  `defaultSectionExpansion`, `customizationBehavior`, `customizationID`.
- `tabViewStyle(_:)` and the styles (`page`, `sidebarAdaptable`), `indexViewStyle`, `tabViewCustomization(_:)`, `TabViewCustomization`, `TabSearchActivation`, the bar's minimizing and bottom accessory.
- `badgeProminence(_:)`; `toolbar` modifiers that hide or style the tab bar.
- `UITabBar`, `UITabBarController` and `UITabBarItem` of UIKit.

## Out of scope for behavior

- Open, not verified against the oracle: the accessibility labels and traits of the items of a tinted bar before and after a tap. The probe host is no accessibility client and finds no element (A1 of the memo); `tint_window_tree_across_switch` changes the selection from code. A recording under a client would settle it.

- A `TabContent` type written by the app.
- Badges on list rows and toolbar items trap as `View.badge(_:)`; menus are not declared.
- More tabs than the bar of an iPhone can show (the overflow tab of six or more).
- The iPad's floating top bar and sidebar, and the frames during animations of a change of tab.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TabViewLayout.swift`:59: In the older form, a tag or badge on a view deeper inside a tab's content (for example on a text inside a stack, or on a plain list row) traps in the target; whether iOS ignores it is not recorded.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TabBar.swift`:164: The order of the tab bar's items and the side of its badges under a right-to-left layout direction: the target always lays them out left to right.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TabViewLayout.swift`:230: In the older form, a modifier around a tab's custom view (such as environmentObject or onAppear) together with a tag or badge ending that view's body traps in the target.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TabBar.swift`:184: The accessibility label of a `TabView` item made with `tabItem` from an `Image(systemName:)` and no `Text`: the target gives an empty label.
- Open, not verified against the oracle: the color of the selected item of a `TabView` with no tint in the dark style. The target lightens the
  system's blue there as the recordings show it lightens a tint; a dark sample would settle it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TabBar.swift`:228: The color of the selected item's image and title of a `TabView` under `tint(_:)` with a gray, black or white color, a color with an opacity below 1, or a color outside sRGB: the target shifts the lightness as it does for the recorded tints.
- `tree_compact_height` depends on the declaration of `UITraitOverrides.verticalSizeClass` in UIKit's trait override area.
  The oracle reports a compact window trait and an 83-point bar, so the portrait probe does not exercise the landscape plate.

## Window-tree probes with frame differences

Provision an empty `fixtures/` directory beside the private Reader scenario file in each worktree.
Without that directory the app fails to launch. The directory contains no files to carry over in Git.

After restoring the directory, the replay reached all ten checkpoints. Steps 0 and 6 passed.
The replay after rebasing onto `846e67d9a8` returned the same results.
The Reader integration run of `tools/clone-apps fizzlemo-ios && tools/app-scenario fizzlemo-ios --scenario reader`
restored the pinned app. Its app build timed out after 180 seconds, before any checkpoint comparison.
In steps 1–5 and 7 the simulator has a hidden, zero-size `UIImageView` as the last public child of the covered window.
The target ends after the preceding child. In each failing covered checkpoint, the image view's immediate
parent has the same window frame as the Menu accessibility element. This localizes the difference to the menu
backing; the recordings do not establish what causes it to mount the hidden image. See [Menus](Menus.md).
The matching covered step has no such child. `SwiftUI/Covers/cover_tree_image` and
`cover_tree_symbol_button` ask whether a cover or an image in its content makes it: their recordings hold no public image
view, directly or in a cover.
`cover_overlay_image_transition` also records no public image view before, during, or after the transition.
`cover_tree_landscape_menu`, `cover_tree_landscape_list` and `cover_tree_landscape_status_bar` likewise record no public
image view. In the status-bar case the scene reports the bar hidden for every checkpoint.

Steps 8 and 9 first differ in the height of the List's vertical indicator after dismissal and return to portrait,
by two device pixels. The offscreen-row prefetch in [List](List.md#the-indicator-in-bars-and-after-turns-m14)
matches the four rotation probes described there. `indicator_grown_under_cover` also records identical post-turn
measurements whether the list initially fits or overflows. The walkthrough still has the same indicator height
difference.

The scenario exercises zero scrolls and zero swipes on the start screen and zero scrolls and zero swipes in the
reader. Those interactions belong to `HumanApp/PagesBelow`.

The Reader app scenario recorded differences in the upright bar's window tree and a compact bar with 36-point items and images beside
their titles, where the target then kept the upright bar. The probes and replay below cover parts of that comparison. Window trees in
both size classes with one to five items, badges, and items without an image or title would extend the coverage. Varying the selected item and comparing a tab over a List, a ScrollView, and plain content would also extend the comparison. They would
read the public classes, frames, alpha and background, with short and long titles, asset and symbol images and each selection.

- `tree_five_symbol_tabs` and `tree_selection_change` differ in horizontal symbol placement. The first and third image origins in
  the five-item tree are 47 and 186.5 on iOS and 46.33 and 187 on the target. The first and third in the selection tree are
  98 and 273 on iOS and 98.67 and 272.33 on the target. The target aligns the image to the screen's pixel grid around each
  item's middle. Recordings that swap symbols between slots and change the screen width could distinguish symbol offsets
  from item alignment.
- `tree_three_tabs_tinted` records a selected view 122.67 points wide beside a long title. The target's available-width
  distribution and substitute font give 107.02. The first and last images are at 71 and 302.33 on iOS and at 63.33 and
  310.33 on the target. A series of title lengths in each slot, with all item and title frames recorded, could distinguish
  equal-width compression from a width based on the title's measurement.
- `tree_title_or_image_badges` differs in badge width and horizontal placement. For the word badge and the two-digit badge,
  iOS records widths of 25.67 and 13.33 and starts of 215.33 and 302.33. The target uses its font measurements around the
  painted badge center, giving widths of 27.33 and 16.67 and starts of 214.83 and 301.67. The first badge label starts at
  115 on iOS and 115.5 on the target. The selected view also starts at
  68 on iOS and 68.5 on the target. Recordings with more badge strings, multiple lengths and the badge's enclosing frame
  could separate text measurement from placement and rounding.
- `tree_scroll_view_under_bar` matches the three edge-effect frames. Its scroll indicator starts at 53.67 and is 367.67 points
  high on iOS, while the target's existing scroll indicator starts at 3 and is 434.67 high. Measurements at rest with
  different content heights and widths, with and without the tab bar, could distinguish inset and track-length rules.

## TabBarTreeApp replay

All six steps of `Tests/TabBarTreeApp/recorded-trees.json` were compared. The replay's input lookup only recognizes concrete
`UIButton` nodes. For the diagnostic run, tab taps used the target accessibility button frames, and the two rotation taps used
the centers of the simulator's recorded control frames. The target exposed neither rotation label in its snapshot, while the
simulator exposed both as accessibility elements. The same tree comparator reported differences on all six steps.

Both turns reached the recorded window sizes. In order, the selected tabs were Rows, Rows, Lines, the long title, the long
title, and Rows. The bar container matched the recorded (0, 338, 874, 64) compact frame and the
(0, 791, 402, 83) upright frame. The compact plate and items matched the recorded heights of 44 and 36 points.
The badge labels matched the recorded 12-point font size and 14.33-point height in both orientations.

- **`turn`, `lines` and `longer`.** The plate at y 338 starts at x 228 on iOS and 235 on Linux, with widths 417.67 and 403.67.
  The four item widths are 78.33, 80, 173.33 and 66 on iOS and 78.33, 78.67, 160.67 and 66 on Linux. The corresponding image
  x positions are 238, 320.33, 403.33 and 599.67 on iOS and 245, 327.33, 409 and 592.67 on Linux. The star's y is 349.33
  versus 349.67. The selected view follows those item frames in both trees. The two copies of the numeric badge label
  start at 382.67 and 381.33 on iOS and both at 389.83 on Linux. Their widths are 10.33 versus 10. The word badge
  label starts at 546 versus 538.83, with width 25.67 versus 27.33. The recordings do not separate the system font's
  measurements from each item's padding or explain the distinct badge offsets. Varying compact symbols, title lengths and
  badge widths independently would separate these effects.
- **`launch`, `turn-back` and `rows`.** The last three images start at x 113.33, 232.67 and 328 on iOS and 116, 234 and
  327 on Linux. The upright badge labels start at x 136.33 and 232.67 on iOS and 139.50 and 233.50 on Linux.
  Their widths are 10.33 and 25.67 on iOS and 10 and 27.33 on Linux. In `turn-back` the selected view starts at x 151.67 versus 157.03 and is 162
  versus 153.96 points wide. Recordings with varied titles and badges would distinguish font metrics from item alignment.
- **Badges in all six steps.** The simulator records accessibility metadata on the badge labels. The target attaches the badge
  value to the tab's accessibility element and leaves the drawing labels out of accessibility.
- **List backing and scroll contents.** After the turn, the retained list backings in the comparison reach 718 points on iOS
  versus 370 on Linux, with effective alpha 1 versus 0.
  The indicators start at x 868 on iOS and 806 on Linux. The list indicator's (y, height) is (65, 49.33) versus (3, 60.67),
  and the scroll indicator's is (65, 113.67) versus (328, 7). List indicator geometry belongs to SwiftUI/ListIndicator.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TabBar.swift`:158: The compact-height bar of a `TabView` whose items with long titles are together wider than the window, such as five tabs with titles of about 20 characters: the item widths, title truncation and bar frame. The target does not compress the items.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TabBar.swift`:37: The image size of a symbol item in the compact-height bar of a `TabView` for symbols other than `star`, such as `house`, `gearshape` or `list.bullet`. The target scales the upright symbol box by 22/30.

## Start screen tree

Step 4 in the start scenario records a hidden, zero-size `UIImageView` above the compact tab bar, after both copies
of the item images in the public window tree. The target has no corresponding view. Its enclosing recorded
view is private. The recording does not identify the public API that causes the placeholder to appear. Public probes
`tree_toolbar_items_regular_height` and `tree_toolbar_items_compact_height` record the window tree of a tab holding a
`NavigationStack` with no toolbar item, a text item and a symbol item; the second turns the screen to landscape.
Neither golden records a hidden image for any of the three toolbar configurations.

In `tree_toolbar_items_regular_height` the inline navigation title starts at
183.333 points on iOS and 183.667 on the target in all three configurations.
The recording does not separate the measured title advance from placement.
Title widths and origins for a set of inline titles would distinguish the two.

`tree_toolbar_items_compact_height` reaches landscape on the target. The
oracle's top bar backing spans 874 points from x 0, while the target's backing
spans 750 from x 62. The first tab symbol starts at (359, 349.333) on iOS and
(361, 349.667) on the target. A recording that varies safe-area width and tab
title widths independently could separate the backing and item layout rules.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/Lists.swift`:374: The alpha of the bottom edge-effect views of a `List` under a tab bar whose content ends near the top of the effect, at rest and after a scroll or overscroll that moves the content across that line.
