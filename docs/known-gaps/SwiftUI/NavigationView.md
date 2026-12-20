<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/NavigationView

The behavior this area covers is in [the memo](../../spec/SwiftUI/NavigationView.md). The following is not covered. Unless marked "declared", the name has no declaration on the target. Pages read
2026-12-20 under https://developer.apple.com/documentation/swiftui: navigationview, navigationviewstyle, stacknavigationviewstyle, view/navigationviewstyle(_:), navigationviewstyle/automatic, navigationviewstyle/columns, defaultnavigationviewstyle, columnnavigationviewstyle.

## Left out by the item's goal

- The column style and wide environments: `DoubleColumnNavigationViewStyle`; `ColumnNavigationViewStyle` and `NavigationViewStyle.columns` (declared, so that `compile_columns_style` builds;
  what the style lays out is `nashiUnimplemented`); what `.automatic` lays out in a wide environment (declared; the item asks it to work in a compact width); a
  `NavigationView` in a regular horizontal size class (iPad, landscape), where views after the first of its builder are placeholders of the detail column.
- What [NavigationStack](../../spec/SwiftUI/NavigationStack.md) covers and [its gaps file](NavigationStack.md) leaves out: titles and their display modes, toolbar placements other than `automatic`, links, destinations, paths,
  the bar's look and transitions. This area adds no behavior of its own to them.

## Not verified against the oracle

- Pushing and popping inside a `NavigationView`: it has no path, and no public call on the oracle's host delivers a tap ([TouchEvents](../../spec/UIKit/TouchEvents.md)). The deprecated
  `NavigationLink` forms with `isActive:` or `tag:` and `selection:`, which could push without a tap, are not declared (see the NavigationStack gaps file).
- The flag sheet as the app shows it, inside a sheet: the sheet belongs to `SwiftUI/Sheet`. Probes here mount the view as the root of a hosting controller.

## Not named by the goal

- The attribute that the documentation shows on `NavigationViewStyle.stack`, `automatic` and `columns` (declared without it).

## Beyond the bound of the item

- Feedback that does not come to rest, a `NavigationView` inside another `NavigationView` or `NavigationStack`, a frame of zero size, and builders of many views.

## Public check differences

The target judge reports **19/23 PASS (3 FAIL, 1 TRAP)** for the revised public probes. Both style compile probes and `titled_automatic_style` pass.

- `titled_columns_style`: the oracle records a blank large bar at (0,62,402,106), the root at (0,168,402,672), owner and root counts of one and no toolbar evaluation, unchanged after the longer settle. The target reaches `nashiUnimplemented("View.navigationViewStyle(_:)")` during column layout, which is excluded by the goal.
- `fixed_flag_content`: the oracle records the toolbar button label frame at (336,69,40,30) in both preference readings, and the target places it at (342,69,40,30).
- `stack_flag_default` and `stack_flag_explicit_style`: both record the same toolbar button label frame difference, and the oracle's item body count is two while the target's is one. These are gaps in the shared NavigationStack toolbar hosting and button layout. The content snapshots pass where the judge does not report a difference.

## Title label geometry

Cause, as traced in the memo ("Widths of the title labels"): the small view is the bar's title label and its text, which the bar sets from `navigationTitle` and draws in the system's title font unless the
bar's title text attributes name another ([largeTitleTextAttributes](https://developer.apple.com/documentation/uikit/uinavigationbar/largetitletextattributes)). Its width follows text in the system font,
so the difference is not a fault of the target, and the strict comparison of it in these probes breaks PROMPT.md §7.3. The revised probes snapshot the content controller view at strict tolerance and retain all full hosting hierarchy snapshots with font-dependent label widths in `SwiftUI/SystemFont` under the
`navigation_view_` prefix. The oracle has regenerated the affected goldens. Whether the SwiftUI bar takes a test font through UIKit appearance attributes is open.
The blank label (7.333333 against 9.666667) and the large B (22.333333 against 24.666667) differ by more than that directory's tolerance of 2 points or 5%.

The refreshed SystemFont judge reports **16/32 PASS, 16 FAIL**. The 13 relocated snapshots fail on the title metrics below. The three prior SystemFont gaps are in [SystemFont](SystemFont.md). The snapshot comparator reports differences even for A's widths within the SystemFont geometry tolerance. Whether the snapshot comparator should use the SystemFont tolerance for label bounds, layer bounds and root frames is open beyond the closed probe set.

The oracle's large A is 24 points wide and the target's is 24.666667. Its inline A is 11.666667 versus 12.333333 points wide:

- `navigation_view_fixed_flag_content`, `navigation_view_item_resize`
- `navigation_view_stack_flag_default`, `navigation_view_stack_flag_explicit_style`
- `navigation_view_title_change_styled`, `navigation_view_titled_explicit_style`, `navigation_view_titled_stack_style`

For the following automatic-style probes the blank large title in the initial snapshot is 7.333333 points wide on the oracle and 9.666667 on the target:

- `navigation_view_fixed_flag_default`, `navigation_view_inner_style`, `navigation_view_titled_default`
- `navigation_view_title_change_default`, `navigation_view_untitled_default`, `navigation_view_untitled_fixed`

The longer-settle records in `navigation_view_titled_default`, `navigation_view_untitled_default` and `navigation_view_title_change_default` retain the initial blank bar through the additional 0.30-second observation interval. The judge reports the same blank-label width difference in these second snapshots. In `navigation_view_title_change_default` the large title B after the update is 22.333333 points wide on the oracle and 24.666667 on the target. The judge limits the reported differences per probe. The three toolbar button cases also have the preference and count gaps recorded above.

## Open behavior beyond the closed probe set

The automatic container initially defers title and toolbar publication until
its root input revision changes. The longer-settle recordings confirm the
initial state through the observed interval, and the title-change recording
confirms publication on an owner state change affecting the title. Whether a
change of unrelated owner state or a title change from an independently
updating child has the same effect remains open.
