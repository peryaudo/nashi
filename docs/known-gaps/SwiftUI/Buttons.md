<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Buttons

The behavior this area covers is in [the memo](../../spec/SwiftUI/Buttons.md). Pages read 2026-12-24 under
https://developer.apple.com/documentation/swiftui. The names below have no declaration on the target unless marked "declared, traps".

## Forms with an image

`Button(_:systemImage:action:)` and `Button(_:systemImage:role:action:)` build a `Label`, and `Button(_:image:action:)` and
`Button(_:image:role:action:)` a `Label` from an `ImageResource`. The branch this area was written on has neither `Label`
(`SwiftUI/SymbolImages`, which reached `main` afterwards) nor `ImageResource` (declared nowhere). None of the four forms is declared, so
source using one does not compile. An image as the view of
`Button(action:label:)` works as any label.

## Beside the goal

- The `LocalizedStringResource` title forms of every initializer: the target has no such type.
- `Button(role:action:)` with its default label, and the App Intent forms.
- `ButtonRole.close` and `.confirm` (declared, traps).
- `ButtonBorderShape` as a `Shape`, `InsettableShape`, `View` or `Animatable`.
- `BorderedButtonStyle.init(tint:)` (watchOS only).
- The styles `accessoryBar`, `accessoryBarAction`, `card`, `glass`, `glassProminent`, `link`.
- `controlSize` other than `regular` on a toggle, slider, picker or progress view (traps with `View.controlSize(_:)`), and on a menu; a
  button style on `Toggle` and `Menu`; `toggleStyle(.button)`.
- A button style on a `List`'s `NavigationLink` (traps with `View.buttonStyle(_:)`).
- A navigation bar button under no style that the bar draws gray, in the dark scheme (traps with `View.toolbar(content:)`); its title under a
  tint or a destructive role (traps with `View.tint(_:)` or `ButtonRole.destructive`).
- `ControlSize.init(_:)` from `NSControl.ControlSize` (macOS).
- The look of buttons by role in menus, alerts, swipe actions and toolbars: their areas.

## Public probes left failing

- `title_markdown_marks`: a `LocalizedStringKey` title with Markdown. iOS records the literal forms 90 wide (marks removed, styled), the
  target 130. It waits for styled Markdown runs in `Text` ([Text gaps](Text.md)).
- `bordered_column_spacing`: the space between a `Text` in the test face at 20 points and the views around it, which `Text` decides. iOS records
  4.40 before the text and 6.70 after it, the target 14.15 and 16.44 (the rule of
  [Text](../../spec/SwiftUI/Text.md) L9 is from the system font). A recording of text beside a color in a custom face at several sizes could
  settle it.
- `bordered_tinted`: a tinted bordered button in a navigation bar. iOS records content (4, 129, 59) over (212, 233, 221), the target draws
  the content in the tint, (26, 140, 77). No rule from one tint; bar buttons with several tints could settle it.
- Single pixels at a platter's antialiased corners and in its shading (PROMPT.md §7.6, "Single pixels in a line of an app"), largest
  difference of a sample: `shape_automatic_by_size` 0.255, `shape_nearest_wins` 0.125, `shape_given_radius` 0.043, `shape_without_platter`
  0.020. `shape_rounded_default` records edge offsets up to 1.2 pixels (at three per point) beyond the target's on the row nearest the corner,
  and samples of the large platter's corner that differ by up to 0.45.

## Behavior not recorded

The choices listed under "Not probed" in the memo: corner curves, a negative or NaN radius.

## Not verified against the oracle

No probe can deliver a touch: the pressed state, `isPressed` during a touch, the moment the action runs and the look while pressed are choices
("Not probed: the pressed state" in the memo).
