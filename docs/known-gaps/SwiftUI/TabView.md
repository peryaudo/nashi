<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps of SwiftUI/TabView

Spec memo: [docs/spec/SwiftUI/TabView.md](../../spec/SwiftUI/TabView.md). What is listed here is not implemented. What has no declaration fails to compile on the target.

## Public probes left failing

- `badge_strings`, `badge_text_values`, `badge_zero_negative`: a badge's center follows its text's width, and the target's substitute for the system font writes "plain", "styled" and "-3" wider or narrower than the system font (2.5, 1.5 and 1.33 points).
- `bar_five_items`: with five items the oracle's tree holds a second label of the first and the fourth title, under a point beside the first; no rule for those two places is known, and the target draws both layers in one place.

## Not matched

- The image view of a symbol other than `star` and `gear` (and the width of `house`) has no recording; the target uses 29 by 29. A symbol the icon table lacks traps as `Tab.init(_:systemImage:content:)`.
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
