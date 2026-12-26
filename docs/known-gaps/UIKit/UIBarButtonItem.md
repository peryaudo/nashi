<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIBarButtonItem

The memo is `docs/spec/UIKit/UIBarButtonItem.md`. `api-docs/UIKit.json` holds every member that the pages of `UIBarItem` and
`UIBarButtonItem` list (https://developer.apple.com/documentation/uikit/uibaritem, .../uibarbuttonitem, read on 2026-12-23).

## Not declared: the signature names a type the target does not have

| Missing type | Members of `UIBarButtonItem` unless said |
|---|---|
| `UIAction` | `init(title:image:primaryAction:menu:)`, `init(systemItem:primaryAction:menu:)`, `primaryAction` |
| `UIMenu` | the two initializers above, `init(title:image:target:action:menu:)`, `menu` |
| `UIContextMenuConfiguration.ElementOrder` | `preferredMenuElementOrder` |
| `UIMenuElement` | `menuRepresentation` |
| `UIControl.State` | `UIBarItem.setTitleTextAttributes(_:for:)`, `UIBarItem.titleTextAttributes(for:)`, `backgroundImage(for:barMetrics:)`, `setBackgroundImage(_:for:barMetrics:)`, `backgroundImage(for:style:barMetrics:)`, `setBackgroundImage(_:for:style:barMetrics:)`, `backButtonBackgroundImage(for:barMetrics:)`, `setBackButtonBackgroundImage(_:for:barMetrics:)` |
| `UIOffset` | `titlePositionAdjustment(for:)`, `setTitlePositionAdjustment(_:for:)`, `backButtonTitlePositionAdjustment(for:)`, `setBackButtonTitlePositionAdjustment(_:for:)` |
| the `SymbolEffect` protocols and `SymbolEffectOptions` | the three `addSymbolEffect`, the three `removeSymbolEffect`, `removeAllSymbolEffects(options:animated:)`, `setSymbolImage(_:contentTransition:options:)` |
| `UIBarButtonItemVisibilityPriority` | `visibilityPriority` (iOS 27.0) |

- No initializer with a primary action exists on the target for this reason, though the item's goal names one. There is no
  `init(primaryAction:)` of its own on the pages: it is the first row's initializer with its other arguments left at their defaults.
  An item that adds `UIAction` (`UIKit/UIControl` may) has to add these and `primaryAction`.
- Conformances not declared: `UIAccessibilityIdentification` of both classes; for want of the protocol, `UIAppearance` of both classes,
  `UIPopoverPresentationControllerSourceItem` and `UISpringLoadedInteractionSupporting` of `UIBarButtonItem`.

## Declared with no specified behavior, or unverifiable

- Introduced after the pinned iOS 26.2, so the oracle cannot build them: `axisBehavior`, `AxisBehavior` with its members (iOS 27.1) and
  `isPaddingRemoved` (iOS 27.0). Declared, trapping.
- Sending the action on a tap, up the responder chain for a nil target, and the toggle of `changesSelectionAsPrimaryAction`: no public
  call in the oracle's host app taps an item.
- Drawing of items in a bar, of system items, badges, shared backgrounds and symbol animation: not part of the area.
- Coding: `init(coder:)` and `encode(with:)` have no specified archive form.
- A `UINavigationBar` draws no bar button items: laying out a top item that has left or right items traps
  (`nashiUnimplemented`). `leftItemsSupplementBackButton` and the `animated` flags only matter to that drawing.
- Of `UIBarButtonItemGroup` only the initializer is declared (`docs/known-gaps/UIKit/UINavigationController.md`), so a group's items
  cannot be read.

## Public compile probes that stay failing on the target

Each names types or protocols the target does not declare (table and list above); all are under `conformance/probes/UIKit/UIBarButtonItem/`.

- `compile_UIBarButtonItem_menus`: `UIAction`, `UIMenu`, `UIMenuElement`, `UIContextMenuConfiguration.ElementOrder`.
- `compile_UIBarButtonItem_state_styling`: `UIControl.State`, `UIOffset`.
- `compile_UIBarButtonItem_symbol_effects`: the `SymbolEffect` protocols and `SymbolEffectOptions`.
- `compile_UIBarButtonItem_appearance_protocols`: the `UIAccessibilityIdentification` conformances, `UIAppearance`,
  `UIPopoverPresentationControllerSourceItem`, `UISpringLoadedInteractionSupporting`.

## Open, not verified against the oracle

Asked by the second review round, when the probe set was closed (PROMPT.md §7.6, ADR-0276); no probe was added or changed.

- Whether `imageInsets`, `landscapeImagePhoneInsets` and `largeContentSizeImageInsets` assigned to a system item (`.add`,
  `.fixedSpace`), and `landscapeImagePhone` and `largeContentSizeImage` assigned to a `.fixedSpace` item, read back. The nearest
  recordings are `image_slots_and_insets_readback` (insets and image slots of an item from `init()`) and
  `assignment_to_system_item` (`title` and `image` on `.fixedSpace`, the two other image slots on `.add`).
- What `init(customView:)` leaves in the `isEnabled` of a `UIControl` that was disabled beforehand. The nearest recording is
  `custom_view_added_to_disabled_item`, which assigns a disabled control to the `customView` of an enabled item.

Asked by a later review round, with the set still closed:

- Assignment to the system items that no public probe assigns to: the target applies the rule of the recorded ones to all, so it
  ignores `width` (but on `.fixedSpace`), `title`, `image`, `landscapeImagePhone` and `largeContentSizeImage`, and keeps the three
  insets. Reading each back after assigning it over all 26 system items would settle it.
- `init(customView:)` with a disabled `UIControl` (second entry above): the target gives the control the item's `isEnabled`, so it
  comes out enabled, by analogy with `custom_view_added_to_disabled_item`. Reading the control's `isEnabled` right after the
  initializer would settle it.
- `UIBarButtonItemGroup(barButtonItems:representativeItem:)`: only compiled by probes. On the target each listed item's
  `buttonGroup` reads the new group and leaves its old one, and the representative item is not joined. Reading `buttonGroup` of the
  listed items, one already grouped, and of the representative item would settle it.
