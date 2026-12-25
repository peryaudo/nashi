<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Menus

The behavior this area covers is in [the memo](../../spec/SwiftUI/Menus.md). Pages read 2026-12-25 under
https://developer.apple.com/documentation/swiftui. The names below have no declaration on the target unless marked "traps".

## Declarations left out

- `Menu(_:image:content:)` and `Menu(_:image:content:primaryAction:)` with an `ImageResource` (the type is declared nowhere), so source using one does not
  compile.
- `menuStyle(_:)`, `MenuStyle`, `MenuStyleConfiguration`, `Menu.init(_:)` with a configuration, `DefaultMenuStyle`, `ButtonMenuStyle` and the deprecated
  menu styles.
- `menuOrder(_:)`, `MenuOrder`, `menuActionDismissBehavior(_:)`, `MenuActionDismissBehavior`, `menuIndicator(_:)`, and the environment values
  `menuOrder` and `menuIndicatorVisibility`.
- `contextMenu(forSelectionType:menu:primaryAction:)`, the deprecated `contextMenu(_:)` with `ContextMenu`, `TabContent.contextMenu(menuItems:)`,
  `MenuButton`, `PullDownButton`.
- Menu bar commands (`commands(content:)`, `CommandMenu`, `CommandGroup`).

## Content of a menu

The items covered are `Button`, `Menu`, `Section` with a header, and `Divider`, also through `ForEach`, `Group`, `if`, custom views,
`disabled`, `environment`, `onAppear` and `onDisappear`. Any other modifier on an item, and a submenu with a primary action, traps when the menu opens. `Toggle`, `Picker`
(inline, menu and palette styles), `ControlGroup`, `Stepper` and `Slider` are documented as menu content and are beside the goal: opening a menu that
holds one traps with the name of its type. Any other view as an item (a bare `Text`, `Label` or `Image`, a shape), a section footer and a
collapsible section are not documented as items and trap too.

## The open menu

- The preview of a context menu takes a `contentShape(.contextMenuPreview, _:)` only where it is written directly on the view, before
  `contextMenu`, or on the custom preview. Elsewhere the preview has the target's rounded corners.
- A title or subtitle of an item stands on one line.
- The open menu does not follow a change of state, and does not close when its source goes away; a tap closes it.
- `nashi tap --long` is not implemented ([NashiHost/TapAndType](../NashiHost/TapAndType.md)). A long press is a finger of a live session that stays.

## A probe that fails

- `toolbar_item_text_label`: two toolbar buttons with a `Text` label 40 points wide, one of them a `Menu` and one a `Button`. iOS puts the labels at
  x = 32 and x = 330, 16 points inside the 16-point edge; the target puts them at 26 and 336, by the 10 points of
  [NavigationStack](../../spec/SwiftUI/NavigationStack.md#the-shape-behind-a-text-button-in-the-bar) for a button that is not a `Button<Text>`
  (its 14 for a `Button<Text>` would give 30). The `Button` differs as the `Menu` does, so this is the bar's rule. It also records white under
  the menu's label and 0.992 under the button's, where the target paints 0.984, the fill of its capsule, under the menu's. Recordings of lone
  buttons in the bar with `Text` labels of several widths, bare and under a modifier, would settle the width.

## Not verified against the oracle

No probe can deliver a touch: the open menu, the lifted preview, the gestures and closing are choices of the target (C1 to C6 of the memo) until a
recording shows them. The glass material of iOS is not drawn (ADR-0301).
