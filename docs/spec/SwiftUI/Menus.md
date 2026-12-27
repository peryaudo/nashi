<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Menus

Spec memo for `Menu` (title, label, primary action, sections, nested menus) and for `contextMenu`, with and without a preview, on iPhone. Buttons and their
roles are in [Buttons](Buttons.md), `Label` and symbol images in [SymbolImages](SymbolImages.md), sections of a list in [List](List.md), a key and a string
in [Text](Text.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Menus.md). The oracle's answers are under "Oracle answers".

## Scope

What must work: opening by a tap and by a long press through the session, the entries in the tree, the action of a tap, and closing. A closed menu and a
view with a context menu are compared with iOS by frames, colors, the accessibility a probe reads, and calls. The open menu and the lifted preview look
plausible (ADR-0301): a soft shadow where iOS has one, and no glass material. A unit test on the picture of a session finds each drawn part, texts among
them, at its place. Single pixels follow PROMPT.md §7.6, "Single pixels in a line of an app". At most 50 public probes; those that show a rule with a
second input of its own are counted apart (the item's goal).

Three further probes, `tree_label_menu`, `tree_text_menu` and `tree_image_menu`, record the views of public classes in the window tree of a
closed `Menu` whose label is a `Label`, a `Text` and an `Image`: order, depth, frame, alpha and hidden flag. Each records the menu in three
containers: alone as the root view (`tree`), as a trailing navigation bar item (`toolbar`) and as a `List` row (`row`, cells included).
With the menu alone, the oracle's trees hold none of the public classes these probes select. In the trailing toolbar, all three
record a visible `UIView` spanning the bar. Only the `Label` case also records a visible `UIImageView`, at the size of its
24-point asset. In the list, all three record a visible row backing view followed by the scroll indicator's visible child.
The row is 52 points high for the recorded `Label` and `Text` and 54 for the recorded `Image`. None of the three containers
shows the hidden zero-size `UIImageView` seen in the earlier app scenario.

## Sources

Fetched 2026-12-25, one page a second, as JSON under `https://developer.apple.com/tutorials/data/documentation/swiftui/`. S stands for
`https://developer.apple.com/documentation/swiftui`. The URL of each initializer is in `api-docs/SwiftUI.json`.

| Tag | Page |
|---|---|
| [Menu] | S/menu and the pages of its initializers |
| [cm] | S/view/contextmenu(menuitems:) |
| [cmp] | S/view/contextmenu(menuitems:preview:) |
| [guide] | S/populating-swiftui-menus-with-adaptive-controls |
| [MC] | S/menus-and-commands |
| [order] | S/view/menuorder(_:), S/menuorder and its pages `automatic`, `priority`, `fixed` |
| [shape] | S/view/contentshape(_:_:eofill:), S/contentshapekinds/contextmenupreview |
| [role] | S/buttonrole/destructive |

The pages describe a later SDK than the pinned oracle (iOS 26.2). They write `ContentBuilder`; the declarations write `ViewBuilder`.

## Documented behavior

### Menu

- D1. A `Menu` is a control that presents a menu of actions. It has a label, content and an optional primary action [Menu] [guide].
- D2. A title form makes the label a `Text` from a key, a string or a resource; a `systemImage:` form makes a `Label<Text, Image>` with that system image
  [Menu]. A label builder may give any views, such as a `Label` [Menu].
- D3. Without a primary action, a tap on the menu opens it. With one, a tap on the control's body runs the action, and the menu opens on a secondary
  gesture such as a long press [Menu] [guide].
- D4. A `Button` in the content is an item that runs its action. A `Menu` in the content is a submenu item; its items stay hidden until asked for [guide]
  [MC].
- D5. A `Section` groups items that all stay visible, often under a header. A `Divider` separates groups and contains nothing [guide] [MC].
- D6. A button label with two `Text` views gives the item a title and a subtitle; a `Label` as the first view gives the item its icon [Menu] [guide].
  `Button(_:systemImage:action:)` gives an item with a symbol [guide].
- D7. A button of the destructive role is tinted red in a menu [guide] [role].
- D8. A menu closes as soon as an item is tapped, unless told otherwise [guide].
- D9. On iOS the automatic order is priority order, which keeps the first items closest to the point of interaction. It is fixed (the content's order,
  top to bottom) for menus presented within scrollable content [order] [guide].

### Context menu

- D10. `contextMenu(menuItems:)` adds a menu to a view. On iOS touch and hold activates it, and the menu is shown next to the content. A selection, or a
  tap outside the menu, dismisses it [cm].
- D11. The items are controls such as `Button`, with `Menu` for submenus and `Section` for groups. A closure that returns nothing deactivates the context
  menu [cm] [cmp].
- D12. With `preview:` the given view is shown beside the menu, at the size of its content [cmp].
- D13. Without `preview:` the preview is made of the view itself. A `contentShape` of kind `contextMenuPreview` changes the preview's shape, for
  instance its corner radius, and not the hit testing: touch and hold anywhere on the view still opens the menu [cm] [shape]. The same kind shapes the
  lifted preview shown on the way to a custom one [cmp].

## Oracle answers

The probes named are under `SwiftUI/Menus`. No public call delivers a touch, so they see the closed state, and what `accessibilityActivate()` does.

Closed menu

- Q1. A closed menu has the frame of a borderless `Button` with the same label: no room for an indicator, a title wraps as a button's does, a
  flexible label stays flexible (`title_frames_beside_button_and_text`, `narrow_offer_title_frames`, `flexible_label_offers`,
  `label_builder_shape_frames`).
- Q2. The label takes the accent color, a `.tint`, a foreground style, and the disabled colors as a button's does (`label_colors_*`). In the
  label, `.secondary` on a shape is the second level of the button's color (`label_colors_under_foreground_style`). The `bordered`, prominent
  and `plain` styles apply (`bordered_button_style_menus`, `plain_button_style_menus`).
- Q3. A `primaryAction` changes neither frame nor color (`primary_action_title_frames`, `primary_action_label_colors`).
- Q4. A `systemImage:` menu shows icon and title, as a `Label` of the same parts (`system_image_title_frames`, `system_image_forms_in_a_row`).
- Q5. In a `List` row it is placed and colored as a `Button` row (`list_row_title_frames_and_colors`, `list_row_custom_labels`). In a
  navigation bar a label stands as a button's (`toolbar_item_shape_label`, `toolbar_item_text_label`).
- Q7. The content closures run when the menu is made, those of a submenu too; the bodies and `onAppear` of views in them do not run before
  it opens, also after a change of state (`content_closures_before_opening`, `content_after_state_change`).
- Q13. A lone `Button` or `Menu` at either end of an inline navigation bar whose label is a `Text`, bare or under a modifier, in a face of
  its own or in the system's, has a shape 16 points from the bar's edge that reaches 16 points beyond the label on each side
  (`toolbar_lone_buttons_bare_text`, `toolbar_lone_buttons_modified_text`, `toolbar_lone_menus_text`, at labels 20, 40, 60 and 100 points
  wide; `SwiftUI/SystemFont/lone_bar_button_system_text` and `lone_bar_menu_system_text`, at `Go` and `Settings list`). In the system's face
  iOS gives these two labels 22 and 89 points.
- Q14. A shape with `.secondary` or `.tertiary` in the label of a `Button` or a `Menu` is painted at a half or a quarter of the button's
  color, the accent color or the tint (`hierarchical_levels_in_button_and_menu`).

Context menu on a closed view

- Q8. The modifier changes no frame, color or flexibility, on a `Text`, a `Button`, a list row or a `Menu`, with items, with an empty closure
  and with a preview (`context_menu_*`).
- Q9. `menuItems` and `preview` run when the modifier is made; the preview's body does not run before it opens
  (`context_menu_closures_before_opening`, `context_menu_after_state_change`).

Activation

- Q10. In the probes' host no view answers `accessibilityActivate()`, lists an element or presents anything, for a menu with and without a
  primary action, a disabled one, and a context menu (`activate_*`). So nothing is learned of Q6 (the closed menu's accessibility) or of Q11
  and Q12 (the open menu's items, their order, their activation and escape).

Not probed (no input of a probe settles these): the duration of the long press; whether the tap outside that closes a menu also reaches what is under
it; the animation; what is blurred behind a context menu; whether an open menu redraws when state changes.

### The open menu

A test app recorded in the simulator, `Tests/MenuLookApp` (`recorded-trees.json`, `recorded-pixels.json`; screen 402 by 874), shows the open menu.
`Sources/SwiftUI/Menus.swift` (`MenuMetrics`) holds these lengths.

- M1. The plate is 250 points wide, its corners have a radius of 34, and it is at most 520 high (the step `long`); more items scroll.
- M2. It lies over its source: top on top for a source whose middle is above the middle of the screen (`top`, `left`, `right`, the menus at
  y 224), bottom on bottom for one at the middle or below (`middle`, `bottom`). Upward, the order is the reverse of D9, each header over its group.
- M3. It is centered on its source; where that would leave the screen it takes the source's leading or trailing edge (`left`, `right`).
- M4. 10 points stand above the first row and below the last. A row is 42 high, with a subtitle 58; a header row is 85/3. A separator takes 21,
  with a line of 1 point at 10, 24 in from both sides, black at 0.08 (white in the dark style).
- M5. Titles begin 28 in from the plate's leading edge. In a group, between separators, where an item has an icon every title begins at 60 and
  icons are centered at 36; other groups do not move (`one-icon`, `middle`). A submenu's chevron is centered 31 from the trailing edge.
- M6. The plate is (250, 250, 250), in the dark style (15, 15, 15). Its shadow is faint and wide: beside the plate 244 on white, below 240, gone
  about 40 points out.
- M7. A context menu darkens a white app to (206, 206, 210), by a view of (22, 21, 42) at 0.21, and stands 16 points under the preview. A custom preview is centered on the view at its own
  size; a preview made of the view itself is the view scaled by 1.15.
- M8. An open submenu is a second plate over the menu, 250 wide, its first row the submenu's own entry in a heavier face with a chevron down, a
  separator under it; the menu stays behind, 242.5 wide.

## Choices on the target

These are choices, not facts about iOS; a recording of the open menu replaces what it contradicts.

- C1. A tap opens a menu without a primary action. With one, a tap runs it, and a long press of half a second opens the menu, while the finger stays.
- C2. A long press of the same length on a view with a context menu opens it. A short tap goes to the view as without the modifier, and the long press
  does not also run the view's action. A drag of a sheet that starts
  there ends the press, and once the menu has opened the finger drags the sheet no more. A drag of a scroll view that starts there scrolls it and
  opens nothing (`Tests/NashiBuildTests/test_menus_picture.py`).
- C3. The open menu is a plain plate with a soft shadow, inside the safe area, over everything of the app (M1 to M7; no glass). The preview of
  a context menu has its own shadow.
- C4. Each item is an element in the tree with the button trait and its title as label, and its title is a text there, so
  `nashi tap 'text="<title>"'` reaches it; a section header is text in
  the tree. A tap on an item runs the action once and closes the whole menu (D8). A tap on a submenu entry shows the submenu's items and keeps the menu
  open. A tap outside closes the menu and reaches nothing under it.
- C5. The order follows D9 and M2: declared order from the top for a menu that opens downward or is presented from scrollable content (a source
  drawn in a scroll view, a list among them), reversed for one that opens upward.
- C6. A disabled menu does not open, and a disabled item runs nothing.

## Declarations

- `Sources/SwiftUI/Menus.swift` has every member of this area and the open menu.
- The string and resource forms are marked disfavored, so that a literal makes a key (`compile_menus`); both `contextMenu` forms resolve
  (`compile_context_menus`).
- The entries of the two `View` methods are under `SwiftUI/View`, the area of their type (ADR-0186), the rest under `SwiftUI/Menus`.
- The `image:` forms are not declared (the gaps file). `Section`, `Divider`, `Button` and `ContentShapeKinds.contextMenuPreview` are declared elsewhere.
