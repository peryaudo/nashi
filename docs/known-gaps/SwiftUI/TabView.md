<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps of SwiftUI/TabView

Spec memo: [docs/spec/SwiftUI/TabView.md](../../spec/SwiftUI/TabView.md). What is listed here is not implemented. What has no declaration fails to compile on the target.

## Public probes left failing

- `elements_second_selected`: two items as wide as a long title needs. The place follows the title's width in the system font, which the target's substitute does not share (items at 128 and 274 for the oracle's 120.17 and 282.33).
- `elements_content_labels`: five items with one long title stand unevenly (59.17, 152.3, 245.27, 293.57, 342.87). One recording gives no rule for how the others give up room; the target widens all alike within the screen.

## Not matched

- The image view of a symbol without a recording is 29 by 29. A symbol the icon table lacks traps as `Tab.init(_:systemImage:content:)`, as does a name that may not exist at all, except the four recorded.
- A `tabItem` inside the body of a view of a tab traps as `View.tabItem(_:)`; a `tag` or `badge` inside such a body is not seen.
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
- Badges on list rows, toolbar items and menus.
- More tabs than the bar of an iPhone can show (the overflow tab of six or more).
- The iPad's floating top bar and sidebar, and the frames during animations of a change of tab.
