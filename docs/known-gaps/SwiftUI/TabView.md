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
- The window tree of a `TabView`'s bar on iPhone follows one app scenario recording ([memo](../../spec/SwiftUI/TabView.md), "The bar
  in an app's window tree"); no probe records it. Probes would record the public classes, frames, alpha, background, tint and order,
  upright and in landscape, with one to five `Tab`s, short and long titles, asset and symbol images, a title only, an image only, a
  badge, and each selection, over a `List`, a `ScrollView` and plain content.
- Open, not verified against the oracle: the window tree of the bar. The `tree_*` probes have no golden yet, and `tree_compact_height` does not build on the target until `UITraitOverrides.verticalSizeClass` is declared. No holdout probe records the tree.
