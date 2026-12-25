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
- `inset_default_spacing_beside_text`: the oracle puts 4.041992 points between the view and a 17 point BIZ UDGothic `Text` of an inset above
  or below it; the target puts its stack distance, 12.03 above the text and 13.98 below it. A recording of the default distance between a
  color and such a text in a `VStack`, both orders, and of insets with other fonts and sizes would settle whether the stack rule or the
  inset's own is wrong.
- `keyboard_list_inset`: the oracle counts a second scroll view, 402 by 22 at (0, 62), while the text field is edited. The target's
  `UITextField` has none. Every value of the list's own scroll view matches.

## Traps

- Several views as the content or the modified view of `safeAreaInset`, or under `safeAreaPadding`.
- A spacing or length that is not finite.

## Not verified

- The default spacing beside a `Text` in the system body and title fonts. A system-font probe belongs under `SwiftUI/SystemFont`, and
  the area's public probes are at their limit of 40.
- A `NavigationStack` or `TabView` inside an added area: they lay out from the device's insets, not the added ones. Around one, an inset is
  taken from the safe area the screen has.
- A list's scroll indicator beside an added side area.
- A keyboard of another height, and landscape.
