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

`compile_automatic_style` and `compile_columns_style` record that the oracle compiles `.navigationViewStyle(.automatic)` and `.navigationViewStyle(.columns)`. The declarations of
`NavigationViewStyle.automatic`, `NavigationViewStyle.columns`, `DefaultNavigationViewStyle` and `ColumnNavigationViewStyle` are now on the branch, with `nashiUnimplemented` bodies until the
implementer makes `automatic` work; whether they pass on the target is for the judge.

Open pending oracle readings: `titled_automatic_style` and `titled_columns_style` mount the same root as `titled_default` (memo D7a, D7b). The columns layout is excluded by the item goal and waits for the declared column style to be implemented.

## Title label geometry

Cause, as traced in the memo ("Widths of the title labels"): the small view is the bar's title label and its text, which the bar sets from `navigationTitle` and draws in the system's title font unless the
bar's title text attributes name another ([largeTitleTextAttributes](https://developer.apple.com/documentation/uikit/uinavigationbar/largetitletextattributes)). Its width follows text in the system font,
so the difference is not a fault of the target, and the strict comparison of it in these probes breaks PROMPT.md §7.3. The revised probes snapshot the content controller view at strict tolerance and retain all full hosting hierarchy snapshots with font-dependent label widths in `SwiftUI/SystemFont` under the
`navigation_view_` prefix. The oracle must regenerate the affected goldens. Whether the SwiftUI bar takes a test font through UIKit appearance attributes is open.
The blank label (7.333333 against 9.666667) and the large B (22.333333 against 24.666667) differ by more than that directory's tolerance of 2 points or 5%.

The judge's report before that answer:

After repairing the setup color and implementing app window enumeration, the
target judge reports **6/21 PASS, 15 FAIL**, with no traps. The two excluded
style compile probes above account for two failures. The remaining reported
differences are the system font advances in the title snapshots, as in
[NavigationStack](NavigationStack.md).

For the following probes the initial snapshot's oracle large title A is
24 points wide and the target records 24.666667. The inline label is
11.666667 versus 12.333333 points wide:

- `fixed_flag_content`, `item_resize`
- `stack_flag_default`, `stack_flag_explicit_style`
- `title_change_styled`, `titled_explicit_style`, `titled_stack_style`

For the following automatic-style probes the blank large title in the initial
snapshot is 7.333333 points wide on the oracle and 9.666667 on the target:

- `fixed_flag_default`, `inner_style`, `titled_default`
- `title_change_default`, `untitled_default`, `untitled_fixed`

The longer-settle records in `titled_default`, `untitled_default` and
`title_change_default` retain the initial blank bar through the additional
0.30-second observation interval. The judge reports the same blank-label width
difference in these second snapshots.

In `title_change_default` the large title B after the update is 22.333333
points wide on the oracle and 24.666667 on the target. The judge limits the
reported differences per probe. The bar and content frames, preferences,
title values, and evaluation counts have no reported differences.

## Open behavior beyond the closed probe set

The automatic container initially defers title and toolbar publication until
its root input revision changes. The longer-settle recordings confirm the
initial state through the observed interval, and the title-change recording
confirms publication on an owner state change affecting the title. Whether a
change of unrelated owner state or a title change from an independently
updating child has the same effect remains open.
