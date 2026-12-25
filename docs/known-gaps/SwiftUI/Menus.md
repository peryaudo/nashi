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

## Probes that fail

- `toolbar_item_text_label`: the frames match. iOS records white in the middle of the `Menu`'s label and 0.992 in that of the `Button` beside
  it; the target paints 0.984, the fill of its capsule, under both. The difference, 4/255 at most, is the bar's glass, which is not drawn
  (ADR-0301).
- `toolbar_lone_buttons_modified_text` and `toolbar_lone_menus_text`: the shapes and the ink match. The labels' frames that iOS records
  after a window of the same frame names was taken down are those of that earlier window (20 points wide inside a shape 72 wide at
  `width40`, and `bare100Frames` where the step measures nothing): the bar of the window taken down evaluates its labels once more. The target
  records the frames of the bar on screen. A probe that names each mount's frames apart would settle what each bar gives.

## The bar's inset of a text

A lone item whose label is a `Text` in a face of its own stands 16 points inside its shape (Menus memo, Q13). In the system's face the target
keeps the 14 of a `Button<Text>` and the 10 of another button
([NavigationStack](../../spec/SwiftUI/NavigationStack.md#the-shape-behind-a-text-button-in-the-bar)), which the recorded width of
`Allow Push` rests on; whether iOS gives the system's face 16 too, and the target's bar text is 4 points too wide, is not known. The frames of
a system-face label beside the shape's would settle it.

## Not verified against the oracle

No probe can deliver a touch: the open menu, the lifted preview, the gestures and closing are choices of the target (C1 to C6 of the memo) until a
recording shows them. The glass material of iOS is not drawn (ADR-0301).
