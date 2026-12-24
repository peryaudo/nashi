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

## Not verified against the oracle

No probe can deliver a touch: the pressed state, `isPressed` during a touch, the moment the action runs and the look while pressed are choices
("Not probed: the pressed state" in the memo).
