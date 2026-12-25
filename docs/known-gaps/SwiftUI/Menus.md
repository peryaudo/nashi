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

The items covered are `Button`, `Menu`, `Section` with a header, and `Divider`, also through `ForEach`, `Group`, `if` and custom views. `Toggle`, `Picker`
(inline, menu and palette styles), `ControlGroup`, `Stepper` and `Slider` are documented as menu content and are beside the goal: opening a menu that
holds one traps with the name of the member that made it. Any other view as an item (a bare `Text`, `Label` or `Image`, a shape), a section footer and a
collapsible section are not documented as items and trap too.

## Not verified against the oracle

No probe can deliver a touch: the open menu, the lifted preview, the gestures and closing are choices of the target (C1 to C6 of the memo) until a
recording shows them. The glass material of iOS is not drawn (ADR-0301).
