<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps of SwiftUI/TabView

Spec memo: [docs/spec/SwiftUI/TabView.md](../../spec/SwiftUI/TabView.md). What is listed here is not implemented. What has no declaration fails to compile on the target.

## Not matched

- The image view of a symbol without a recording is 29 by 29. A symbol the icon table lacks traps as `Tab.init(_:systemImage:content:)`, as does a name that may not exist at all, except the four recorded.
- A `tabItem` inside the body of the view in a `Tab` traps as `View.tabItem(_:)`. In the older form `tabItem`, `tag` and `badge` in a custom view's body are read where they end it; below another modifier or in a condition each traps with its own name, unless it is a picker's own tag.
- Open. Disputed probe finding 518b510f267c6f7a: where the items of the bar stand with four items, and with a title or image wider than an item's usual width at two and five items.
  - The oracle records, at 402 by 874: with four items, the image centers of three (x 74.17, 158.83 and 243.83; the fourth symbol draws no image) and no title center (`bar_symbol_sizes`).
    Beside a long title at two and five items, only which gaps between images are wider than usual, with the image sizes and rows (`elements_second_selected`, `elements_content_labels`).
  - The target puts four items' middles at ∓42.17 and ∓126.83 from the screen's middle, the fourth mirroring the first.
    With a wide item it gives that item its image's or title's width and 32, and the others share the rest of the screen's width less 58; title widths are the substitute font's, not the system's.
  - A recording could settle it that gives every title and image center, and every title label's width, for four items whose symbols all draw, and for titles of several lengths and images of several widths at two and five items.
- A label of a tab may hold `Text`, `Image` and containers of them; any other view traps as `View.tabItem(_:)`.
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
- `Label`, which the documented `tabItem` example uses, is owned by another area.
- `UITabBar`, `UITabBarController` and `UITabBarItem` of UIKit.

## Out of scope for behavior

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

- `Tests/TabBarTreeApp/recorded-trees.json`, steps `turn`, `lines` and `longer`, record compact item widths of 78.33, 80,
  173.33 and 66 points. The target sizes items with its substitute font and approximates compact symbol bounds by scaling
  the upright bounds. The target uses one trailing-edge badge rule, while the recording puts the numeric badge at different
  horizontal origins in the two image groups (382.67 and 381.33 for the label). Recordings with more compact symbols,
  title lengths and badge widths would distinguish symbol alignment, font measurement and badge anchoring.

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
  painted badge center, giving widths of 29.33 and 17.67 and starts of 213.83 and 301.17. The selected view also starts at
  68 on iOS and 68.5 on the target. Recordings with more badge strings, multiple lengths and the badge's enclosing frame
  could separate text measurement from placement and rounding.
- `tree_scroll_view_under_bar` matches the three edge-effect frames. Its scroll indicator starts at 53.67 and is 367.67 points
  high on iOS, while the target's existing scroll indicator starts at 3 and is 434.67 high. Measurements at rest with
  different content heights and widths, with and without the tab bar, could distinguish inset and track-length rules.
