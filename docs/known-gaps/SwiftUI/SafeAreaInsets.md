<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/SafeAreaInsets

The behavior is in [the memo](../../spec/SwiftUI/SafeAreaInsets.md). Names below have no declaration on the target. Pages are under
https://developer.apple.com/documentation/swiftui.

## Beside the goal

- `safeAreaBar(edge:alignment:spacing:content:)`, both forms, introduced in iOS 26 with scroll edge effects.
- `ignoresSafeArea(_:edges:alignment:)`, iOS 27, later than the pinned version.
- `contentMargins(for:edges:alignment:)`, later than the pinned version ([ListStyling](ListStyling.md)).

## Probes left failing

- `scroll_inset_edges`, `scroll_safe_area_padding`, `scroll_ignores_safe_area` and `scroll_keyboard_inset` (the memo's U24-U27) wait for
  `ScrollView`, which `SwiftUI/ScrollContainers` declares. What a scroll view does under an added area is to be checked when it lands.
- `padding_accumulates_with_device`: every frame matches. Its `tab.inset` and `tab.padding` records find a `UITabBar` by class name and
  its frame (0, 791, 402, 83); the target draws the bar without that UIKit type ([TabView](TabView.md)), so it counts none.

## Traps

- A spacing or length that is not finite.

## Not verified

- The default spacing beside a `Text` in the system body and title fonts. A system-font probe belongs under `SwiftUI/SystemFont`, and
  the area's public probes are at their limit of 40.
- A `NavigationStack` or `TabView` inside a top or side inset: recorded at the bottom only.
- The default spacing beside a `Text` whose named font is not found: the target takes the system font's distances.
- A list's scroll indicator beside an added side area.
- A keyboard of another height, and landscape.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/SafeAreaInsets.swift`:233: A List with safeAreaInset or safeAreaPadding as the content of a NavigationStack with a large title: the title's placement and its collapsing when the list scrolls.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/SafeAreaInsets.swift`:111: A NavigationStack or TabView with safeAreaPadding or safeAreaInset on an edge that is not at the screen's safe edge, such as safeAreaPadding(.bottom, 20) on a NavigationStack above a sibling in a VStack: where its content and bars stand.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/SafeAreaInsets.swift`:177: The default VStack spacing beside a Text that has safeAreaPadding on its horizontal edges only.
