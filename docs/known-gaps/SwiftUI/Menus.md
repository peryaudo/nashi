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

What still differs from the recorded menus (`Tests/MenuLookApp`; the memo, M1 to M8):

- No glass: the plate is plain, without iOS's light rim. On the recorded lines of the light style that is at most 12 of 255 (255 at the plate's
  edge, where the target has its shadow, 243); in the dark style at most 33 (48 at the left edge near a corner, where the target has the plate,
  15). Over the dimmed app iOS tints a context menu's plate by what is behind it, 228 to 247 where the target keeps 250 (at most 22).
- A preview made of the view itself is not scaled by 1.15, so it is smaller by that much and its menu stands up to 6 points higher for a view 80
  high.
- An open submenu replaces the menu: the menu is not kept behind it, narrowed to 242.5. The submenu's plate stands 3.5 points lower than on iOS and is 1 point
  higher: the separator under its first row takes 21, as every other does, where iOS gives that one 20, so the submenu's items stand 4.6 points lower.
  Where a submenu of a menu that opened upward stands is not recorded; the target puts it by the same rule.
- The preview of a context menu casts the menu's faint shadow, where iOS casts a darker one: just under the recorded custom preview iOS has
  (182, 181, 184) to (184, 184, 187) and the target (195, 194, 199) to (196, 195, 200) (at most 15 of 255). Beside the lifted view of the menu
  without a preview iOS has (189, 189, 193) to (196, 197, 201), the target (202, 201, 206) to (205, 204, 209) (at most 16; part of it is the
  missing 1.15).
- Behind a context menu a white app is (206, 205, 210) where iOS has (206, 206, 210): the recorded dimming color, rounded as the target blends
  (at most 1 of 255).
- Scroll indicators and the animation are not compared; a context menu in the dark style is not recorded.
- The preview of a context menu takes a `contentShape(.contextMenuPreview, _:)` only where it is written directly on the view, before
  `contextMenu`, or on the custom preview, which is then a still picture of itself in that shape. Elsewhere the preview has the target's
  rounded corners.
- A view too large to be lifted whole without leaving the menu no room is made smaller (at most 55% of the safe area's height).
- A title or subtitle of an item stands on one line.
- The open menu does not follow a change of state, and does not close when its source goes away; a tap closes it.

- The views of an open context menu differ from iOS's: `tools/app-scenario --source-directory Tests/PressMenuApp --steps 1` passes `launch`
  and fails at `menu`, after the press: `tree[0].children: expected nodes ["UIView", "UIView", "UIView"], got ["UIImageView", "UIImageView",
  "UIImageView", "UILabel", "UILabel"]`.
  Its last step taps "Copy item" as a button, which the target's menu row is not.

## A slow tap in scrolling content

In a live session, a finger on a menu inside a `ScrollView` or a `List` that stays down past a redraw of the screen does nothing when it lifts: the
menu does not open. A `Button` there behaves the same, so the fault is in how the target delivers touches to scrolling content, not in the menus. A tap
sent as one input works, and so does a slow tap on a menu outside scrolling content.

## A probe that fails

- `toolbar_item_text_label`: the frames match. iOS records white in the middle of the `Menu`'s label and 0.992 in that of the `Button` beside
  it; the target paints 0.984, the fill of its capsule, under both. The difference, 4/255 at most, is the bar's glass, which is not drawn
  (ADR-0301).

## The width of a bar's text in the system face

`SwiftUI/SystemFont/lone_bar_button_system_text` and `lone_bar_menu_system_text` record `Go` 22 points wide and `Settings list` 89 in the
bar; the target measures 23 and 87, so their shapes, ink and frames differ by those widths. The 16 points around the label match. The
width of the system face in a bar is SwiftUI/SystemFont's.

## Not verified against the oracle

No probe can deliver a touch: the gestures and closing are choices of the target (C1, C2, C4 and C6 of the memo). The look is recorded by a test
app; a source in a scroll view above or below the middle, and a screen of another size, are not. The glass material of iOS is not drawn (ADR-0301).

- Review finding open, not verified against the oracle: `Sources/SwiftUI/Menus.swift`:228: A long press on a Button that lies over another view with contextMenu(menuItems:): whether the covered view's menu opens. The target opens it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Menus.swift`:156: contextMenu(menuItems:) written on a ForEach, Group, Section or multi-row custom view inside a List: a long press on a row. The target opens no menu.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Menus.swift`:510: onDisappear and task cancellation of a view inside contextMenu(menuItems:preview:)'s preview after the menu closes: the target runs neither.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ToolbarLayout.swift`:89: The shape around a lone navigation bar Button whose Text label has a fixed width, such as Text("A").frame(width: 80): the points between the label and each end of the shape. The target gives 16.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Menus.swift`:260: A touch of half a second or more on a Button with contextMenu(menuItems:) whose closure currently gives no item, or on a Menu with a primaryAction and no items, then lifted: whether the button's or the primary action runs. The target runs neither.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Menus.swift`:626: A Menu with more items than fit, opened upward from a source at or below the middle of the screen: which items are visible when it opens. The target shows the top of the reversed list, so the first declared items are scrolled out of sight.
- The Reader app scenario's hidden zero-size `UIImageView` in a `Menu` labeled with `Label` is absent on the target.
  The oracle recordings of `tree_label_menu`, `tree_text_menu` and `tree_image_menu` show no such view in the root, the trailing
  navigation bar item, or the list row. The app scenario's condition for creating the hidden view remains unidentified; a
  recording that could settle it reads the window tree of a `Menu` with a `Label`, a `Text` and an `Image` label at two sizes,
  with any hidden image view and its frame.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Menus.swift`:131: The window tree of a `Menu` in a navigation bar whose label is a `Label(_:systemImage:)`, or a `Label` with a modifier such as `labelStyle(_:)`: whether it holds an image view, and its frame.
