<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Buttons

Spec memo for `Button` in its forms with a title, a label and a role, the protocols `ButtonStyle` and `PrimitiveButtonStyle` with their
configurations, the styles `automatic`, `plain`, `borderless`, `bordered` and `borderedProminent`, `buttonBorderShape`, `controlSize` and `disabled`.
`Button(action:label:)` without a style is in [Controls](Controls.md), `disabled` and `isEnabled` in [Appearance](Appearance.md), shapes in a
button's label in [Shapes](Shapes.md), a touch in [TouchEvents](../UIKit/TouchEvents.md). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/Buttons.md).

## Scope

To match: frames of buttons, labels and neighbors; the values a style and a label read; the calls of an action through `trigger()`; sample points
of the flat fills and colors. Single pixels (antialiased outlines, the pressed effect's blend) are bounded by PROMPT.md §7.6, "Single pixels in a
line of an app". A unit test on a session's picture finds each drawn part (border fill, title, label shape) by color inside its frame.
At most 70 public probes.

## Sources

Read 2026-12-24, one page at a time, as JSON under `https://developer.apple.com/tutorials/data/documentation/...`.
S stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Pages |
|---|---|
| [Button] | S/button |
| [inits] | S/button/init(_:action:)-1asy, -lpm7; S/button/init(role:action:label:); S/button/init(_:role:action:)-93ek6, -8y5yk; S/button/init(_:) |
| [BS] | S/buttonstyle, its /makebody(configuration:), /configuration, /body |
| [BSC] | S/buttonstyleconfiguration and its /label-swift.property, /label-swift.struct, /ispressed, /role |
| [PBS] | S/primitivebuttonstyle, its /makebody(configuration:), /configuration, /body |
| [PBSC] | S/primitivebuttonstyleconfiguration and its members, /trigger() among them |
| [styles] | S/primitivebuttonstyle/automatic, /plain, /borderless, /bordered, /borderedprominent; the five style types' pages and their init() |
| [mod] | S/view/buttonstyle(_:), S/view/buttonstyle(_:)-66fbx, S/view/buttonbordershape(_:), S/view/controlsize(_:) |
| [shape] | S/buttonbordershape and its members |
| [size] | S/controlsize and its cases, S/environmentvalues/controlsize |
| [role] | S/buttonrole and /cancel, /destructive, /close, /confirm |
| [enabled] | S/environmentvalues/isenabled |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2); they write `ContentBuilder` where the declarations here write `ViewBuilder`.

## Documented behavior

- D1. A button has an action and a label; the look depends on its place, role and style [Button].
- D2. The title forms build a `Text` label. A `LocalizedStringKey` is treated as by `Text(_:tableName:bundle:comment:)`, a string value as by `Text(_:)` [inits].
- D3. A role describes the purpose; `nil` is no role. `cancel` cancels an operation and implies lost progress; `destructive` deletes data or cannot be
  undone and signals this by its look [inits] [role]. A custom style reads the role from its configuration [BSC] [PBSC].
- D4. `buttonStyle(_:)` sets the style for all buttons within the view [mod] [BS] [PBS]. `makeBody(configuration:)` is called for each button under the style [BS] [PBS].
- D5. A `ButtonStyle` gives the look and keeps the platform's interaction. Its configuration has the type-erased `label`, `isPressed` (true while the user
  presses the button) and `role` [BS] [BSC].
- D6. A `PrimitiveButtonStyle` gives look and interaction. Its configuration has `label`, `role` and `trigger()`, which performs the button's action [PBS] [PBSC].
- D7. `Button(configuration)` in a primitive style's body makes the button the style was given, so that a style can add to the current style [inits].
- D8. `automatic` depends on context: on iOS a button on its own uses `borderless`; a container such as a list has its own [styles].
- D9. `plain` adds no decoration while idle but may show pressed, focused or enabled state. `borderless` adds no border. `bordered` and `borderedProminent`
  apply the standard border styles [styles].
- D10. `buttonBorderShape(_:)` sets the shape of the platter of `bordered` and `borderedProminent` buttons within the view. The shapes are `automatic`,
  `capsule`, `circle`, `roundedRectangle` and `roundedRectangle(radius:)` [mod] [shape].
- D11. `controlSize(_:)` replaces the system size of the controls within the view. The sizes are `mini`, `small`, `regular`, `large`, `extraLarge`; the
  default of `EnvironmentValues.controlSize` is `regular`. `extraLarge` resolves to `large` outside visionOS [size].
- D12. `isEnabled` says whether the view allows interaction, default true [enabled]; `disabled(_:)` is in [Appearance](Appearance.md).

No page gives a metric, a color, a font, a corner radius, or the look of a role, of a pressed or of a disabled button.

## Already recorded by other areas

- Under no style a button's frame equals its label's, fixed or flexible; a two-view label is laid out in a row 8 apart; an empty label gives size zero;
  stack spacing around a button is 8; a text label reads centered multiline alignment (`SwiftUI/Controls`, "Recorded answers").
- An unfilled shape in the label is (0, 136, 255) in light mode, the tint under `tint(_:)` (`SwiftUI/Shapes`, `pixels_button_foreground`,
  `pixels_tinted_foreground`), and (197, 197, 199) over white when disabled (`SwiftUI/Gradients`, `button_label_foreground`).

These are not to be probed again.

## How to observe

- Mount as in [Controls](Controls.md). Frames by `GeometryReader` in the background of the button, its label and its neighbors. Text in the test font by
  `Font.custom(_:fixedSize:)`; a fixed color frame as label keeps the font out.
- Environment inside a label (`\.font`, `\.controlSize`, `\.isEnabled`, `\.multilineTextAlignment`) is read by a child view of the label.
- A custom style observes what it is given: record `role`, `isPressed` and `isEnabled` from a view in its body.
- `trigger()` needs no touch: a primitive style can call it from `onAppear` or from a closure handed out by the probe, and the action appends to a log.
- Fills: sample points in the middle of the platter and, for shapes, points near its corners, away from the antialiased edge.
- No probe can deliver a touch ([TouchEvents](../UIKit/TouchEvents.md)). Do not call private gesture or control API.

Suggested compile probes, which the `api-docs` entries name: `compile_types`, `compile_conformances`, `compile_members` (every member of the
declarations, role and title forms with a literal and with a `String` value), `compile_custom_styles` (a `ButtonStyle` and a `PrimitiveButtonStyle`
of the probe's own reading every configuration member, and `Button(configuration)`).

## Unspecified: confirm with a probe

Title, role and label forms

- U1. `Button("T")` against `Text("T")` in the same font: same size, or larger. Likewise with `role: nil`, `.cancel`, `.destructive`: same size and font, or a
  heavier font for `cancel`. A `String` value holding Markdown marks: shown verbatim.
- U2. Color of the title under the automatic style, each role and none, enabled and disabled: accent, red (which red), or another color.
- U3. A `foregroundStyle` around the button or on the label, with a destructive role: whether the role's color or the given one wins.
- U4. Each role value: `cancel == destructive`, `ButtonRole?` of no role; what a custom style gets for each initializer.

Custom styles

- U5. A `ButtonStyle` whose body is the label alone, against no style: frames; color of an unfilled shape and of a title (accent or primary); dimmed or not
  when disabled. The same for a `PrimitiveButtonStyle`.
- U6. A style body that adds padding and a background: the button's frame is the body's. A flexible `configuration.label`: takes what the style offers.
- U7. `configuration.label` shown twice, or not at all: both shown; the button's size without it.
- U8. Styles nested: the inner `buttonStyle` wins, or both apply. A `buttonStyle` on the button itself against one on a container. A `ButtonStyle` outside and
  a primitive style inside, and the reverse. `Button(configuration)` under an outer style: the outer style's look, or the default.
- U9. `trigger()`: the action runs once per call; under `disabled(true)` outside the button: runs or not. `isPressed` at rest: false.
- U10. How often `makeBody` runs on mount and on a state change the style reads or does not read.
- U11. `disabled` on a custom style: `\.isEnabled` seen by the style's body and by the label.

Built-in styles

- U12. `plain`, `borderless`, `automatic`: frames against the label (equal is expected) and color of title and unfilled shape, enabled and disabled
  (`plain` expected primary, not accent).
- U13. `bordered`, `borderedProminent`: frame around a fixed label and around a text label: padding per axis, minimum width and height (44 is a candidate
  for the large size). A flexible label in a bounded offer: fills the offer less padding or not. A narrow offer: title wraps or truncates.
- U14. Fill of the platter and color of title and unfilled shape, per style and role (none, cancel, destructive), enabled and disabled, over white. Whether
  the fill is translucent (sample over a colored background). Effect of `tint`. One dark-scheme case.
- U15. Spacing of bordered buttons to each other and to a text in `HStack` and `VStack` with default spacing: 8 or another distance.

Border shape and control size

- U16. `automatic` shape per control size: capsule or rounded rectangle, with which radius. Corner samples for `capsule`, `roundedRectangle`,
  `roundedRectangle(radius:)` with a small and a large radius, and `circle` (frame of a wide label under `circle`: square of the larger side, or other).
- U17. A border shape under `plain` or `borderless`: no effect expected. Equality of `roundedRectangle(radius:)` values, and against `roundedRectangle`.
- U18. Frames of a bordered and a borderless text button for each of the five sizes; the font a label reads under each; whether `extraLarge` equals `large`.
- U19. `\.controlSize` by default, under the modifier, nested (inner wins expected); `ControlSize.allCases` order and `<` between cases.

In a container

- U20. A title button in a `List` row, plain and destructive: its color and frame. The row's layout itself belongs to [List](List.md).

## Not probed: the pressed state

No probe can hold a finger down, and the app scenario runner taps only. So the following are choices of the target, held by unit tests with touches
injected into a session, and named in the gaps file as not verified:

- `isPressed` is true from the touch down on the button until the touch ends or is cancelled, and false while the finger is away from the button; a
  change evaluates the style's body again (D5 says only that it is true during the press).
- The action runs on a lift on the button, never for a disabled one.
- The built-in styles show the press by a dimmed label, and the bordered ones also by a dimmed platter (D9 says only that an effect may show).
- A primitive style's button gets no press or tap handling of its own; only what the style adds acts.

## Declarations

In `Sources/SwiftUI/Buttons.swift`, each trapping. `Button(action:label:)` stays where it was. `ButtonStyleConfiguration.Label` and
`PrimitiveButtonStyleConfiguration.Label` are nested types of their own. `ButtonBorderShape` is declared `Equatable` and `Sendable` only.
The entries are under `SwiftUI/Buttons`; `Button` itself and `Button(action:label:)` keep their entries under `SwiftUI/Button`.
