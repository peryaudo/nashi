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
  `ScrollView`, `Form` and `TextEditor` are not covered.
