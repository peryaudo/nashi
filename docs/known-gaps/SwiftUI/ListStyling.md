<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ListStyling

The behavior is in [the memo](../../spec/SwiftUI/ListStyling.md). Names below have no declaration on the target. Pages are under
https://developer.apple.com/documentation/swiftui.

## Beside the goal

- Swipe actions of the app: `swipeActions(edge:allowsFullSwipe:content:)`. A row's swipe is only the one that `onDelete` gives.
- Editing: `EditMode`, `EnvironmentValues.editMode`, `EditButton`, `deleteDisabled(_:)`, `moveDisabled(_:)`, the initializers of `List` and
  `ForEach` with `editActions:`. So the delete marks and reorder handles of edit mode are not reached.
- `DynamicViewContent`: `onInsert(of:perform:)`, `dropDestination(for:action:)`, `reorderable()` and `reorderable(collectionID:)`.
- Sections: `listSectionSeparator` and its tint, `listSectionSpacing`, `listSectionMargins`, `headerProminence`, collapsible sections
  (`init(_:isExpanded:content:)`, `collapsible(_:)`).
- Rows: `listRowSpacing`, `listItemTint`, `badge`, `defaultMinListRowHeight`, `defaultMinListHeaderHeight`,
  `HorizontalAlignment.listRowSeparatorLeading` and `.listRowSeparatorTrailing`.
- `contentMargins(for:edges:alignment:)` with `ContentMarginGuide`, introduced after the pinned version.
- The list styles of other platforms.

## Not verified

- A swipe, the delete button and a drag of a row cannot be recorded: the oracle's host app delivers no touch.
- `contentMargins` and `scrollContentBackground` are described for scrollable views in general; this item covers them on a `List`.
  `ScrollView`, `Form` and `TextEditor` are not covered; a `ScrollView` given margins other than zero traps as
  `ScrollView.contentMargins`.
- `move(fromOffsets:toOffset:)` and `remove(atOffsets:)` with an offset out of range are not probed: the call may end the probe's process.
- Body evaluations after a delete and between lists with and without `onDelete` or `onMove` are not recorded.

## Probes that wait on the target

- `SwiftUI/ListStyling/delete_accessibility_action` and `SwiftUI/ListStyling/delete_static_and_nil` wait for `UIAccessibilityCustomAction`
  (with its `actionHandler`, `target` and `selector`) and for `accessibilityCustomActions`, and for the accessibility members they read on
  any `NSObject`, which the target declares on `UIView` alone. They record what the host offers in place of the swipe, and the calls.

## Probes that differ in single pixels (PROMPT.md §7.6)

Each differs only where the edge or corner of a section card is antialiased; frames, scroll values and the colors of areas match.
Names are under `SwiftUI/ListStyling`. Differences are the largest met.

| Probe | What differs | Largest difference |
|---|---|---|
| `background_color_card` | pixels of a colored card's corner and of its side edge | 0.09 of a color channel |
| `background_hidden_default` | the side edge of a card over another color, one pixel with partial cover | the pixel is drawn fully covered (0.87 to 1) |
| `background_placement_scope` | the same, in the case with the write on the list's parent | the same |
| `footer_heights` | runs along a row of the top corner of a card one row of 52 high | 1.33 points |
| `footer_multiple_and_empty` | the same | 1.33 points |
| `footer_with_header` | the same | 1.33 points |
| `separator_visible_outer_grouped` | the added line where it crosses the card's corners | 4.67 points along the line, in color steps of at most 0.03 |

A rule for the card's corner in short rows, or a finer curve ([List](../../spec/SwiftUI/List.md), "The section card's corners"), would
settle them.

## The footer's default font

`SwiftUI/SystemFont/list_footer_default_font` stays failing on the substitute font's glyph widths alone, for the rows as for the
footer: the footer's frame is the footnote row's in the inset grouped list and the body row's in the plain one, as recorded. The
oracle's footnote and body widths are 115.33 and 145, the target's 113 and 147.67. See [SystemFont](SystemFont.md).

Open, not verified against the oracle: the default font of a `Text` footer with no font set in `.listStyle(.grouped)` and
`.listStyle(.inset)`. The target uses the footnote style for both. The recordings have footnote for the inset grouped list and body
for the plain one, and none for these two. A recording of the footer's frame beside rows set to `.body` and `.footnote` in each style
would settle it. It was raised after the probe set closed (PROMPT.md §7.6, "Bound of the review"), so no probe is added for it.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/ListStyling.swift`:97: State of a row written as `if flag { row.listRowSeparator(.hidden) }` (or another listRow modifier) in a List after `flag` turns false and then true again: the target keeps the removed row's @State.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ListStyling.swift`:117: When the onAppear and task actions of a view given to listRowBackground on a ForEach or Section run for rows outside the viewport: the target runs them for every row.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ListStyling.swift`:877: Touches on a hosted UIKit view that handles them itself (not a UIControl) in a List row with onDelete or onMove: the target gives them to the list, so the view receives none.
- Review finding open, not verified against the oracle: `docs/known-gaps/SwiftUI/ListStyling.md`:8: onDelete(perform:) or onMove(perform:) on content that does not give one row for each element, such as a ForEach whose row is an `if` without `else`: the target traps.
