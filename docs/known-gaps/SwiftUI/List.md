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

## Remaining public probes after the second review

The target build succeeded without errors or warnings. The final public List judge reported 58/62 PASS. The four remaining failures concern the backing views retained or reused after scrolling. The body counts, frame preferences, and scroll geometry agree in all four. No List probe was on the passing list before this item.

| Public probe | Oracle and target result |
|---|---|
| `scroll_generated_headers` | After returning to the initial offset, the oracle's first retained public backing has global y = 186 and height 74. The target retains the prefetched backing at y = 880.666667 and height 52. The initial and outward snapshots agree. |
| `scroll_round_trips` | The short excursion and return agree. The oracle's later snapshots are consistent with reuse of previously mounted backing views, while the target keeps the individually cached backing frames and reattaches visible identities. The judge reports unequal public UIView sequences in steps 2 through 5. |
| `scroll_rows` | After returning to the start the oracle retains a backing at global y = 245 alongside the newly attached rows. The target retains the unused backing at y = 911. |
| `scroll_static_rows` | After returning to the start the oracle retains the backing at y = 837 at the front of its sequence, followed by the distant rows and the reattached initial rows. The target starts the sequence at y = 1015. |

The probes remain public and unskipped. Exact reuse order and the selection of unused backing views remain open in the closed review set. The target retains measured row heights and row-local state separately from the backing views; an unmeasured row starts with a 52-point height estimate.

The longer removal and conditional-section probes, which had failed in the first run, now pass. The target retains the removed backing for possible reuse and the evaluated conditional section while it is absent. State after the reinsertion of a conditional section was not recorded.

The variable-height insertion probe now agrees using the height difference between the 52-point row estimate and the previous leading visible row. A deletion above the visible region is not covered. The long static list and collection-generated headers now defer body evaluation and the multiline Text row and header-font environment probes agree.

The negative non-View Section builder diagnostic and translation of a Section title literal in the main bundle remain open, as documented in the memo.

The accompanying `SwiftUI/SystemFont/list_section_titles` probe also remains failing. The explicit Text header width is 94 points on the oracle and 91.333333 on the target. The difference is recorded in [the SystemFont gaps](SystemFont.md).
