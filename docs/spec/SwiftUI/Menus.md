<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Menus

Spec memo for `Menu` (title, label, primary action, sections, nested menus) and for `contextMenu`, with and without a preview, on iPhone. Buttons and their
roles are in [Buttons](Buttons.md), `Label` and symbol images in [SymbolImages](SymbolImages.md), sections of a list in [List](List.md), a key and a string
in [Text](Text.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Menus.md). The oracle has not run for this area.

## Scope

What must work: opening by a tap and by a long press through the session, the entries in the tree, the action of a tap, and closing. A closed menu and a
view with a context menu are compared with iOS by frames, colors, the accessibility a probe reads, and calls. The open menu and the lifted preview look
plausible (ADR-0301): a soft shadow where iOS has one, and no glass material. A unit test on the picture of a session finds each drawn part, texts among
them, at its place. Single pixels follow PROMPT.md §7.6, "Single pixels in a line of an app". At most 50 public probes; those that show a rule with a
second input of its own are counted apart (the item's goal).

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

## Unspecified: confirm with a probe

No public call delivers a touch, so probes see the closed state, and what `accessibilityActivate()` on an element does.

Closed menu

- Q1. The frame of a closed menu with a title and with a label of its own: equal to a borderless `Button` with the same label, to the bare `Text` or
  `Label`, or larger (room for an indicator). At two or more titles of different lengths, in a stack.
- Q2. The label's color: the accent color, a `.tint`, or the primary color; in light and dark; under `disabled(true)`.
- Q3. Whether a `primaryAction` changes the closed frame, color or accessibility.
- Q4. A `systemImage:` menu in a stack: title and icon both, or one of them; frames against a `Label` of the same parts.
- Q5. In a `List` row: the label's place, color and row height against a `Button` row. In a navigation bar: the item's frame, and icon or title.
- Q6. Accessibility of the closed menu: one element or one for each label view; its label and traits (button or not).
- Q7. Whether the content closure runs, and the body and `onAppear` of views in it, before the menu opens; and again after a state change.

Context menu on a closed view

- Q8. Whether the modifier changes the view's frame, color, accessibility element (label, traits, custom actions) or hit testing, on a `Text` and on a
  `Button`, with items and with an empty closure.
- Q9. Whether `menuItems` and `preview` run, and `onAppear` in the preview, before activation.

Activation

- Q10. `accessibilityActivate()` on the element of a menu without a primary action: its result, and whether elements for the items then exist in any
  window. With a primary action: whether the action runs and nothing is presented. On a view with a context menu: the result and what is presented.
- Q11. If Q10 presents a menu: item labels (a subtitle inside the label or apart), section headers, submenu entries, frames and width, the order against
  declaration order with the menu under its source, over it, and inside a `ScrollView` (D9), and the order of sections under priority order.
- Q12. If Q10 presents a menu: what `accessibilityActivate()` on an item does (calls, closing), and whether `accessibilityPerformEscape()` closes it.

Not probed (no input of a probe settles these): the duration of the long press; whether the tap outside that closes a menu also reaches what is under
it; the place of menu and preview on the screen after a real touch; the animation; what of the screen is dimmed or blurred behind a context menu;
whether an open menu redraws when state changes.

## Choices on the target

These are choices, not facts about iOS; a recording under Q10 to Q12 replaces what it contradicts.

- C1. A tap opens a menu without a primary action. With one, a tap runs it, and a long press of half a second (`nashi tap --long`) opens the menu.
- C2. A long press of the same length on a view with a context menu opens it. A short tap goes to the view as without the modifier, and the long press
  does not also run the view's action.
- C3. The open menu is a plain plate with a soft shadow, next to its source and inside the safe area, over everything of the app. A context menu shows
  the preview, with its own soft shadow, beside it.
- C4. Each item is an element in the tree with the button trait and its title as label, so `nashi tap "<title>"` reaches it; a section header is text in
  the tree. A tap on an item runs the action once and closes the whole menu (D8). A tap on a submenu entry shows the submenu's items and keeps the menu
  open. A tap outside closes the menu and reaches nothing under it.
- C5. The order follows D9: declared order top to bottom for a menu under its source or presented from scrollable content, reversed for one over it.
- C6. A disabled menu does not open, and a disabled item runs nothing.

## Declarations

- `Sources/SwiftUI/Menus.swift` declares every member of this area, each trapping.
- The string and resource forms are marked disfavored, so that a literal makes a key. The compile probe `compile_menus` should show that the literal
  forms of each title initializer are unambiguous, and `compile_context_menus` that both `contextMenu` forms resolve.
- The `image:` forms are not declared (the gaps file). `Section`, `Divider`, `Button` and `ContentShapeKinds.contextMenuPreview` are declared elsewhere.
