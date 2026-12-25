<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/SafeAreaInsets

The behavior is in [the memo](../../spec/SwiftUI/SafeAreaInsets.md). Names below have no declaration on the target. Pages are under
https://developer.apple.com/documentation/swiftui.

## Beside the goal

- `safeAreaBar(edge:alignment:spacing:content:)`, both forms, introduced in iOS 26 with scroll edge effects.
- `ignoresSafeArea(_:edges:alignment:)`, iOS 27, later than the pinned version.
- `contentMargins(for:edges:alignment:)`, later than the pinned version ([ListStyling](ListStyling.md)).

## Probes that wait on the target

- The scroll view probes of this area (the memo's U24–U27, names beginning `scroll_`) wait for `ScrollView`, which
  `SwiftUI/ScrollContainers` declares.

## Not verified

- A `NavigationStack` or `TabView` together with `safeAreaInset`: the places of the bars.
- A keyboard of another height, and landscape.
