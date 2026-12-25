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
- `inset_default_spacing_beside_text`: beside a 17 point BIZ UDGothic `Text` the oracle puts 4.041992 points from a color above it (in a
  `VStack` and in insets on both edges) and 5.992676 from a color below it; the target's stacks put 12.03 and 13.98. The insets now take the
  stack's distance, so what differs is the stack's spacing of a custom font, a rule fitted to the system font
  ([Text](../../spec/SwiftUI/Text.md), L9). The three sizes of an inset (2.77474, 4.041992, 7.750651) do not fix a rule. The same probe records
  the distances above and below a `Text` in a `VStack` at every whole size from 8 to 48 in BIZ UDGothic and Liberation Sans, to find it from.
- `padding_accumulates_with_device`: every frame matches. Its `tab.inset` and `tab.padding` records find a `UITabBar` by class name and
  its frame (0, 791, 402, 83); the target draws the bar without that UIKit type ([TabView](TabView.md)), so it counts none.

## Traps

- A spacing or length that is not finite.

## Not verified

- The default spacing beside a `Text` in the system body and title fonts. A system-font probe belongs under `SwiftUI/SystemFont`, and
  the area's public probes are at their limit of 40.
- A `NavigationStack` or `TabView` inside a top or side inset: recorded at the bottom only.
- A list's scroll indicator beside an added side area.
- A keyboard of another height, and landscape.
