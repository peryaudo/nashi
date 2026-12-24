<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Buttons

The behavior this area covers is in [the memo](../../spec/SwiftUI/Buttons.md). Pages read 2026-12-24 under
https://developer.apple.com/documentation/swiftui. The names below have no declaration on the target unless marked "declared, traps".

## Forms with an image

`Button(_:systemImage:action:)` and `Button(_:systemImage:role:action:)` build a `Label`, and `Button(_:image:action:)` and
`Button(_:image:role:action:)` a `Label` from an `ImageResource`. The target has neither `Label` nor `ImageResource` when this memo is written
(the first belongs to `SwiftUI/SymbolImages`, the second to asset images). Not declared until the types are there. An image as the view of
`Button(action:label:)` works as any label.

## Beside the goal

- The `LocalizedStringResource` title forms of every initializer: the target has no such type.
- `Button(role:action:)` with its default label, and the App Intent forms.
- `ButtonRole.close` and `.confirm` (declared, traps).
- `ButtonBorderShape` as a `Shape`, `InsettableShape`, `View` or `Animatable`.
- `BorderedButtonStyle.init(tint:)` (watchOS only).
- The styles `accessoryBar`, `accessoryBarAction`, `card`, `glass`, `glassProminent`, `link`.
- `controlSize` on controls that are no button (toggle, slider, picker, progress view, menu); a button style on `Toggle` and `Menu`; `toggleStyle(.button)`.
- `ControlSize.init(_:)` from `NSControl.ControlSize` (macOS).
- The look of buttons by role in menus, alerts, swipe actions and toolbars: their areas.

## Public probes left failing

- Single pixels at a platter's antialiased corners and in its shading (PROMPT.md §7.6, "Single pixels in a line of an app"), largest
  difference of a sample: `shape_automatic_by_size` 0.255, `shape_nearest_wins` 0.125, `shape_given_radius` 0.039, `shape_without_platter`
  0.020, `shape_rounded_default` 0.016.

## Seen beside buttons, not probed here

- A `LocalizedStringKey` title with Markdown: an earlier recording had it 90 wide where the target gives 130. It waits for styled Markdown in
  `Text` ([Text gaps](Text.md)).
- The space between a `Text` in the test face at 20 points and the views around it, which `Text` decides: an earlier recording had 4.40 before
  the text and 6.70 after it, the target 14.15 and 16.44 (the rule of [Text](../../spec/SwiftUI/Text.md) L9 is from the system font). A recording
  of text beside a color in a custom face at several sizes could settle it.

## Behavior not recorded

The choices listed under "Not probed" in the memo: the default rounded radius, corner curves, a destructive role under a tint in the
automatic and borderless styles (probed in `bordered_tinted`, to be recorded).

## Not verified against the oracle

No probe can deliver a touch: the pressed state, `isPressed` during a touch, the moment the action runs and the look while pressed are choices
("Not probed: the pressed state" in the memo).
