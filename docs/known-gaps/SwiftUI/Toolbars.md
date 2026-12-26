<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps of SwiftUI/Toolbars

Spec memo: [docs/spec/SwiftUI/Toolbars.md](../../spec/SwiftUI/Toolbars.md). What is listed here is not implemented. What has no declaration fails to
compile on the target.

## Left out by the item's goal, not declared

- Placements: `topBarPinnedTrailing`, `bottomOrnament`, `accessoryBar(id:)`, `init(id:)`, `title`, `subtitle`, `largeTitle`, `largeSubtitle`.
- Content: `ToolbarItem` with an id, `ToolbarItemGroup.init(placement:content:label:)`, `ToolbarSpacer`, `DefaultToolbarItem`, `ToolbarTitleMenu`,
  `ToolbarOverflowMenu`, `CustomizableToolbarContent`, custom `ToolbarContent` types beyond what the existing protocol allows, `EmptyView` and
  `ForEach` as toolbar content, and the modifiers of `ToolbarContent` (`sharedBackgroundVisibility(_:)`, `hidden(_:)` among them).
- Builder: `buildEither` (`if`/`else` and `switch` among toolbar items do not compile) and `buildLimitedAvailability`. `buildEither` returns
  `_ConditionalContent` with its own conformances, which the target does not declare.
- Modifiers: `toolbar(id:content:)`, `toolbar(removing:)`, `toolbarItemHidden(_:)`, `toolbarVisibility(_:for:)`,
  `toolbarBackgroundVisibility(_:for:)`, `toolbarColorScheme(_:for:)`, `toolbarForegroundStyle(_:for:)`, `toolbarRole(_:)`,
  `toolbarTitleDisplayMode(_:)`, `toolbarTitleAlignment(_:)`, `toolbarTitleMenu(content:)`, `toolbarOverflowMenu(content:)`, the minimization and
  vertical behaviors, `navigationBarHidden(_:)`, `navigationBarBackButtonHidden(_:)`, `navigationBarItems`, `navigationBarTitle(_:displayMode:)`.
- Bars: `ToolbarPlacement.accessoryBar(id:)`, `bottomOrnament`, `windowToolbar`, `statusBar`, `init(id:)`.
- The overflow of items that do not fit, and the menu of the overflow button of `secondaryAction`: a tap on the button traps with
  `ToolbarItemPlacement.secondaryAction`. The button has no accessibility entry.
- The keyboard toolbar: a `keyboard` item shows nowhere, and traps with `ToolbarItemPlacement.keyboard` while a keyboard is up.
- A `Spacer` among the navigation bar's items traps. A `toolbarBackground` of a style that is no `Color` traps once it would be drawn.
- A `ToolbarContent` type of the app's own, with a `body`, traps with `ToolbarContent.body`.
- `UIToolbar`: the bar of a `bottomBar` item outside every stack is a private view (see the probes below).
- `SwiftUI/Toolbars/keyboard_item_with_focus` brings the keyboard up beside a `keyboard` item and traps with
  `ToolbarItemPlacement.keyboard`: the target has no keyboard toolbar. Its golden keeps the item's content at the
  origin and reports no bar, so it does not say where the simulator draws the item.

## Widths the recording of `Tests/ToolbarWidthsApp` leaves apart

- `square.and.arrow.up` in a shared shape is 1/3 point narrower: iOS records a cell of 51 (screen 4) and one of 47 in the navigation bar
  (screen 10), as for a symbol 25 wide, where the label's own frame is 24.666667, as on the target. The labels beside it on screen 4 lie 1/3
  point further leading. The shape of the symbol's own button, alone, is 48 on both. A recording of the symbol's button and label widths in
  shared shapes beside other symbols would settle how the cell is rounded.
- Titles too long for the navigation bar (screen 29): iOS puts both buttons behind an overflow button. The target cuts the titles and overlaps
  the shapes (the overflow of items that do not fit, above).
- The target's window has no private view around each item inside a shared shape, nor the view 346 wide around bottom items cut by
  `Spacer`s; the shapes it draws are those of iOS.

## A text in the `status` placement, not verified against the oracle

- Open: a `Text` that is no button in `status`, short or too long, alone or beside a `bottomBar` item. `Tests/ToolbarWidthsApp` puts its texts in
  `bottomBar` only, and `bottom_status_beside_action` puts a view of a fixed size in `status`, so no recording gives such a label's frame or its
  shape's ends.
- The target does not cut it: it offers the text the bar's width less 16 points at each end and the text's own sides, where a text in `bottomBar`
  is offered 38 points. The shape has 5 points a side when alone and 13 when another `status` item shares it, and is at least 48 wide.
- A recording of the label's frame and the shape's ends for a short and a too long `status` text in a font of `conformance/fonts`, alone and
  beside a `bottomBar` text, would settle it.

## A `NavigationLink` or a custom-styled `Button` alone in a bar, not verified against the oracle

- Open: a `NavigationLink`, or a `Button` under a `ButtonStyle` of the app's own, as the only item in `topBarTrailing` or `bottomBar`, with a
  title wider than 36 points. Neither the recording of `Tests/ToolbarWidthsApp` nor a probe covers either.
- The target keeps the whole title of both. It gives the link a lone button's points, 16 a side, and the custom-styled button 4 a side in the
  navigation bar and 5 in the bottom toolbar (review finding).
- A recording of the label's frame and the shape's ends for both, in a font of `conformance/fonts`, would settle it.

## Two texts in one shape of the navigation bar (PROMPT.md §7.6)

`SwiftUI/Toolbars/shared_two_texts_widths`: of `Text("Cancel")` and `Text("Status")` in one `topBarTrailing` group iOS cuts the first to 48.33
points, at x 268.17, in a shape from 263 to 385, and keeps the second whole. The target keeps both whole: the first is 53 points at x 264.67 and
the shape starts at 261. Beside a link or a button the same `Status` is whole on both. Recordings of two texts with other widths and orders, and
of three, would settle how the room is divided.

## Drawing

- The glass of bars and groups (ADR-0301): each shape is the plain plate (251, 251, 255) with its shadow and rim.
- The edge effect under an inline bar over scrolled content: the content shows unchanged under the bar.

## Probes that wait for another area

- `SwiftUI/Toolbars/bottom_item_without_stack` records a view whose class reflects as `UIToolbar`. The target declares no such class (it is not in
  `api-docs/UIKit.json`), so it records no bar; frames and safe area are the recorded ones.

## Probes that differ only in single pixels (PROMPT.md §7.6)

The plate stays (251, 251, 255) over a red backdrop, where the glass takes its color from what is behind it. These record a shape's fill as
`other` and the target's reads as `light`; the frames and spans are as recorded:
`bottom_button_shapes`, `bottom_three_with_spacers`, `cancellation_and_destructive_shapes`, `confirmation_beside_primary_shape`, `group_beside_separate_item_shapes`,
`leading_navigation_alone`, `plain_two_views`, `secondary_action_beside_primary`, `text_buttons_cancel_and_done`, `trailing_placements_mixed`,
`two_leading_items` (all `SwiftUI/Toolbars/`).

The glass and edge effects of bars over content:

| Probe (`SwiftUI/Toolbars/`) | Recorded | Target | Largest difference |
|---|---|---|---|
| `background_colour_automatic`, `background_colour_visible`, `background_two_styles`, scrolled, 14 points under the bar | (1, 0.067, 0.067) | (1, 0, 0) | 0.067 |
| `background_hidden_over_scroll`, scrolled, in the bar | the content faded and blurred, (0.99, 0.84, 0.84) at the top | the content unchanged, (1, 0, 0) | 0.84 |
| `background_of_tab_and_bottom_bars`, in the tab bar | 0.957 | 0.980 (the tab bar's plate, SwiftUI/TabView) | 0.024 |

- Review finding open, not verified against the oracle: `Sources/SwiftUI/ToolbarLayout.swift`:161: A `ToolbarItem` whose content is empty (an `if` inside the item that is false), alone or beside other items, in the leading, trailing, principal or bottom place: whether it takes space, shares a shape or hides the inline title is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ToolbarLayout.swift`:272: `toolbarBackground(_:for: .navigationBar)` with automatic visibility while only a scroll view that does not reach under the bar is scrolled is not verified against the oracle.
- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/Toolbars.md`:19: The accessibility labels, traits, frames and order of items in the navigation bar and the bottom toolbar are not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ToolbarLayout.swift`:394: Bottom-bar items from two `toolbar` modifiers on a view or its ancestors with no `NavigationStack`: whether they share one bar is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ToolbarNavigation.swift`:64: `navigationBarTitleDisplayMode(_:)`, `toolbar(_:for:)` and `toolbarBackground` applied inside the closure of a `GeometryReader` within a `NavigationStack` screen or a tab have no effect on the target; iOS behavior there is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ToolbarLayout.swift`:232: Open, not verified against the oracle: in the bottom toolbar, three runs cut by two `Spacer`s whose first run is too wide for the middle one to stand centred clear of it (the target then lets the two shapes touch).
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewEngine.swift`:396: Open, not verified against the oracle: a `Text` that is no button behind a layout modifier, such as `padding()` or `frame(maxWidth: .infinity)`, as a toolbar item in the navigation bar or the bottom toolbar (the target offers the modified view only the smallest shape's width, so the text is cut further or wraps).
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewEngine.swift`:437: A stack or scroll view whose only child is a `Text` longer than 36 points, as a `ToolbarItem` in the navigation bar or the bottom toolbar: whether iOS cuts it like a bare text is not verified (the target offers it only the smallest shape's width).
