<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps of SwiftUI/TabView

Spec memo: [docs/spec/SwiftUI/TabView.md](../../spec/SwiftUI/TabView.md). What is listed here is not implemented. What has no declaration fails to compile on the target.

## Not matched

- The image view of a symbol without a recording is 29 by 29. A symbol the icon table lacks traps as `Tab.init(_:systemImage:content:)`, as does a name that may not exist at all, except the four recorded.
- A `tabItem` inside the body of the view in a `Tab` traps as `View.tabItem(_:)`. In the older form `tabItem`, `tag` and `badge` in a custom view's body are read where they end it; below another modifier or in a condition each traps with its own name, unless it is a picker's own tag.
- The places of items beside a long title follow the target's font, not the system's.
- A label of a tab may hold `Text`, `Image` and containers of them; any other view traps as `View.tabItem(_:)`.
- A `tint` on the tab view traps as `View.tint(_:)`.
- The bar has no glass material, shadow or animation; content does not scroll under it.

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
