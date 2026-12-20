<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/List

The behavior this area covers is in [the memo](../../spec/SwiftUI/List.md). The following is not covered. Unless marked "declared", the name has no
declaration on the target. "Declared" here means that it traps when used. Pages read 2026-12-20: those in the memo's table, under
https://developer.apple.com/documentation/swiftui, whose topic lists name the rest.

## Left out by the item's goal

- Selection: the `List` initializers with `selection:`, `selectionDisabled(_:)`, the look of a selected row.
- Editing: the initializers with `editActions:` and those from a `Binding` to a collection, `EditActions`, `EditMode`, `EditButton`, `moveDisabled(_:)`, `deleteDisabled(_:)`, and
  `onDelete`, `onMove`, `onInsert` and the other members of `DynamicViewContent`; `ForEach` does not conform to that protocol on the target.
- Swipe actions: `swipeActions(edge:allowsFullSwipe:content:)`.
- Refreshing: `View.refreshable(action:)` (declared) as a gesture, `EnvironmentValues.refresh`, `RefreshAction`.
- Other styles: `.plain`, `.inset`, `.insetGrouped`, `.sidebar`, `.automatic` with `DefaultListStyle`, and those of other platforms, with their types. The default style is reached by setting no style.
  `ListStyle` has no public requirement, so an app's own type can conform to it on the target.

## Not named by the goal

- Hierarchical lists: the initializers with `children:`, `OutlineGroup`, `DisclosureGroup`.
- `Section` with a footer: `init(content:footer:)`, `init(content:header:footer:)`, `init(footer:content:)`, `init(header:footer:content:)`.
- `Section` that collapses: `init(_:isExpanded:content:)`, `init(isExpanded:content:header:)`, `collapsible(_:)`.
- `Section` with a `LocalizedStringResource` as title, with table rows, and inside `Picker` or `Form`.
- Row and section settings: `listRowInsets`, `listRowSpacing`, `listSectionSpacing`, `listSectionMargins`, `listRowBackground`, `listRowSeparator` and `listSectionSeparator` with their tints, `listItemTint`,
  `headerProminence`, `badge`, the section index, hover effects; `defaultMinListRowHeight` and `defaultMinListHeaderHeight` in the environment.
- The look and the touch region of a `Button` or a `NavigationLink` in a row, with the disclosure indicator.
- `ScrollViewReader` and the scroll modifiers applied to a list.
- `UICollectionView` and `UITableView`: the recorded tree shows no node of either class by its public name, and the target does not declare them. An app that casts the container to one of them does not build.

The entries of `List`, `Section` and `ListStyle` are under `SwiftUI/ListType`, `SwiftUI/Section` and `SwiftUI/ListStyle`, which are not target areas, with `membersTranscribed` false. What is missing
stays so until these areas are queued.

## Not verified against the oracle

- Scrolling by a finger: no probe can deliver a touch in the oracle's host app ([TouchEvents](../../spec/UIKit/TouchEvents.md)). Probes scroll by `setContentOffset`.
- The frames during an animated insertion, removal or move. Probes record the state at rest.

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: a row whose height follows its own measured frame, data that grow when the last row appears.
- Non-finite and degenerate input: two elements with one id, a range with a changing count in `List(_:rowContent:)` for a range, rows of zero, negative or infinite height, a list in a frame of zero size.

## Public probe results awaiting further observations

The target build succeeded without errors or warnings. The public List judge reported 51/56 PASS. No List probe was on the passing list before this item. The following probes remain unskipped.

| Public probe | Oracle and target result |
|---|---|
| `list_sibling` | The oracle records the sibling/list layout. The target cannot compile the probe because `Color.blue` is undeclared. The setup can use a color constructed from `UIColor` or an existing SwiftUI color. |
| `value_without_height_change` | The oracle records the row counts and frames after toggling the value. The target cannot compile the probe because `Color.blue` is undeclared. Two distinct declared colors can serve the same purpose. |
| `removal` | After the 0.08-second wait, the oracle snapshot contains three public row backing views and the indicator thumb, including the removed row at its old frame. The target contains the two remaining row backing views and the indicator thumb. |
| `section_updates` | On hiding the second section, the oracle snapshot has three public UIViews and the target has two. On showing the section again, the oracle's counts of the row and header of that section remain one, while the target's become two. |
| `scroll_rows` | The oracle retains a backing view at global y = 245 after the return to the start, alongside the newly attached rows. The target retains the unused backing at y = 911. The counts, preferences, content frames and scroll geometry agree. |

For removal and conditional section changes, the oracle needs snapshots and counts after transition work has ended to establish the lifetime of cached backing views. For the scrolling round trip, the selection and order of unused reusable backing views need repeated observations.

The collection implementation defers body evaluation for elements whose static structure gives one row, retains measured heights and local state, and estimates unmeasured rows at the minimum height. Static lists that exceed the viewport and distant headers of collection-generated sections still need demand observations. The target builds their bodies eagerly.

The adjustment after insertion above the viewport models the change from the previously measured row height at the insertion position to the estimate for the new row. The uniform-height case is recorded in `insertion_above_offset`; the rule for varying heights and other positions remains to be established.
