<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/NavigationView

The behavior this area covers is in [the memo](../../spec/SwiftUI/NavigationView.md). The following is not covered. Unless marked "declared", the name has no declaration on the target. Pages read
2026-12-20 under https://developer.apple.com/documentation/swiftui: navigationview, navigationviewstyle, stacknavigationviewstyle, view/navigationviewstyle(_:).

## Left out by the item's goal

- The column style and wide environments: `ColumnNavigationViewStyle`, `DoubleColumnNavigationViewStyle`, `DefaultNavigationViewStyle`, `NavigationViewStyle.automatic` and `NavigationViewStyle.columns`; a
  `NavigationView` in a regular horizontal size class (iPad, landscape), where views after the first of its builder are placeholders of the detail column.
- What [NavigationStack](../../spec/SwiftUI/NavigationStack.md) covers and [its gaps file](NavigationStack.md) leaves out: titles and their display modes, toolbar placements other than `automatic`, links, destinations, paths,
  the bar's look and transitions. This area adds no behavior of its own to them.

## Not verified against the oracle

- Pushing and popping inside a `NavigationView`: it has no path, and no public call on the oracle's host delivers a tap ([TouchEvents](../../spec/UIKit/TouchEvents.md)). The deprecated
  `NavigationLink` forms with `isActive:` or `tag:` and `selection:`, which could push without a tap, are not declared (see the NavigationStack gaps file).
- The flag sheet as the app shows it, inside a sheet: the sheet belongs to `SwiftUI/Sheet`. Probes here mount the view as the root of a hosting controller.

## Not named by the goal

- The attribute that the documentation shows on `NavigationViewStyle.stack` (declared without it).
- Whether `NavigationView.Body` is `Never` (declared as an opaque view).

## Beyond the bound of the item

- Feedback that does not come to rest, a `NavigationView` inside another `NavigationView` or `NavigationStack`, a frame of zero size, and builders of many views.

## Public check differences

No oracle values recorded yet. Two public compile probes cover documented styles outside the item's scope and wait for their declarations:

- `compile_automatic_style.swift` checks `NavigationViewStyle.automatic`, which is absent on the target.
- `compile_columns_style.swift` checks `NavigationViewStyle.columns`, which is absent on the target.
