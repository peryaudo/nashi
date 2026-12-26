<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Buttons

The behavior this area covers is in [the memo](../../spec/SwiftUI/Buttons.md). Pages read 2026-12-24 under
https://developer.apple.com/documentation/swiftui. The names below have no declaration on the target unless marked "declared, traps".

## Forms with an image

`Button(_:image:action:)` and `Button(_:image:role:action:)`, each with an `ImageResource`, are not declared (the type is declared nowhere), so
source using one does not compile. Their App Intent forms are not declared either. An image as the view of `Button(action:label:)` works as any
label. `Button(_:systemImage:action:)` and `Button(_:systemImage:role:action:)` are declared; a symbol name the icon table lacks traps with the name
([Image gaps](Image.md)).

## Beside the goal

- `Button(role:action:)` with its default label, and the App Intent forms.
- `ButtonRole.close` and `.confirm` (declared, traps).
- `ButtonBorderShape` as a `Shape`, `InsettableShape`, `View` or `Animatable`.
- `BorderedButtonStyle.init(tint:)` (watchOS only).
- The styles `accessoryBar`, `accessoryBarAction`, `card`, `glass`, `glassProminent`, `link`.
- `controlSize` other than `regular` on a menu; a button style on `Toggle` and `Menu`; `toggleStyle(.button)`.
- A button style on a `List`'s `NavigationLink` (traps with `View.buttonStyle(_:)`).
- A navigation bar button under no style that the bar draws gray, in the dark scheme (traps with `View.toolbar(content:)`); its title under a
  destructive role without a tint (traps with `ButtonRole.destructive`).
- `ControlSize.init(_:)` from `NSControl.ControlSize` (macOS).
- The look of buttons by role in menus, alerts, swipe actions and toolbars: their areas.

## Public probes left failing

- `title_markdown_marks`: a `LocalizedStringKey` title with Markdown. iOS records the literal forms 90 wide (marks removed, styled), the
  target 130. It waits for styled Markdown runs in `Text` ([Text gaps](Text.md)).
- `bordered_column_spacing`: the space between a `Text` in the test face at 20 points and the views around it, which `Text` decides. iOS records
  4.40 before the text and 6.70 after it, the target 14.15 and 16.44 (the rule of
  [Text](../../spec/SwiftUI/Text.md) L9 is from the system font). A recording of text beside a color in a custom face at several sizes could
  settle it.
- `image_bordered_column_spacing`: the same space around a `Text` in the test face beside buttons of the system image form (the text
  stands at 412.30 on iOS, 402.56 on the target).
- `image_narrow_offer`: a `Label` whose title wraps in the test face at 20 points is 83.32 high on iOS and 82.67 on the target, the button
  around it 97.32 and 96.67; the label alone differs the same way, so this is `Label`'s placing of icon and title
  ([SymbolImages](../../spec/SwiftUI/SymbolImages.md)), not the button's. A label with a wrapping title in custom faces at several sizes could
  settle it.
- `resource_markdown_frames`: Markdown in a key or resource title. iOS records the key and resource forms 124 and 159 wide (styled, marks
  removed), the target 184 and 219; as `title_markdown_marks`.
- `resource_interpolated_frames`: does not build. It waits for the interpolation of values in Foundation's `String.LocalizationValue`
  ([LocalizedStrings gaps](../Foundation/LocalizedStrings.md)). iOS records `resourceText` 204 wide, `keyText` 244, `stringText` 234.
- `default_font_bar`: a navigation bar button under no style. The text style matches; the frame does not. iOS records it 36 high and 24
  wider than its title of 185.33 by 20.33, the target gives the title's frame. It is not about the font, and one label size gives no rule: a
  bar button's frame recorded at several label sizes could settle it.
- `default_font_bar`, `default_font_larger_category` and `default_font_accessibility_category` finish within the 10 seconds a probe gets on a
  loaded machine in some runs only.
- `bordered_tinted`: a tinted bordered button in a navigation bar. iOS records content (4, 129, 59) over (212, 233, 221), the target draws
  the content in the tint, (26, 140, 77). No rule from one tint; bar buttons with several tints could settle it.
- Single pixels at a platter's antialiased corners and in its shading (PROMPT.md §7.6, "Single pixels in a line of an app"), largest
  difference of a sample: `shape_automatic_by_size` 0.255, `shape_nearest_wins` 0.125, `shape_given_radius` 0.043, `shape_without_platter`
  0.020. `shape_rounded_default` records edge offsets up to 1.2 pixels (at three per point) beyond the target's on the row nearest the corner,
  and samples of the large platter's corner that differ by up to 0.45. `image_shape_regular` differs by up to 0.15 at the two samples on the
  rim of its circle.
- Single pixels on the antialiased left edge of a `■` glyph, 4 points inside the button (the same section), the middles matching; largest
  difference of a sample: `builtin_inside_builtin` 0.173, `dark_scheme_role_colors` 0.173, `disabled_under_foreground_style` 0.161,
  `disabled_under_tint` 0.086, `disabled_rebuilt_and_reenabled` 0.086.
- Single pixels beside an edge of a fill (the same section): `custom_style_size_shape` 0.035 (1.5 points inside the corner of a plain color),
  `bordered_shape_text_and_color` 0.024 (inside the corner of a platter of radius 15), `shape_at_control_sizes` 0.024.

## Behavior not recorded

The choices listed under "Not probed" in the memo: corner curves, a negative or NaN radius, and the label color of a template image (and of
a destructive symbol) in an untinted borderless navigation bar button.

## Not verified against the oracle

- The platter's horizontal padding under the accessibility categories other than `accessibilityLarge`, and of `large` and `extraLarge` under
  any of them ("Label font by control size" in the memo).


No probe can deliver a touch: the pressed state, `isPressed` during a touch, the moment the action runs and the look while pressed are choices
("Not probed: the pressed state" in the memo).

- Review finding open, not verified against the oracle: `Sources/SwiftUI/Buttons.swift`:407: The accessibility label of a bordered or borderedProminent `Button(_:systemImage:action:)` under `buttonBorderShape(.circle)`, which shows its icon alone; the target gives the button no title label.
- Review finding open, not verified against the oracle: `View.buttonStyle(_:)` with `.bordered` or `.borderedProminent` under
  `disabled(true)`, with a label of a color of its own (a `Color`, a shape filled with a given color) or an `.alwaysOriginal` image. No probe
  records it; the target draws such a label at three quarters opacity, as recorded for a `foregroundStyle`
  (`disabled_under_foreground_style`), and leaves the platter as it is. Samples of the middle of each such label and of the platter would
  settle it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Buttons.swift`:426: A bordered or borderedProminent button under buttonBorderShape(.circle) whose label is a system image Label reached through Button(configuration) in a PrimitiveButtonStyle, or a Label with a modifier such as font(_:) applied; the target draws title and icon, not the icon alone.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Buttons.swift`:312: The label font of a `borderedProminent` button, and of a button naming `.borderless`, with no font set at `controlSize` `mini` or `small` in a `List` row or a navigation bar: the target gives `subheadline` to the first and `body` to the second.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Buttons.swift`:455: The drawn edge of the platter of a bordered or prominent button with the automatic or capsule border shape, whose continuous corner radius is half the button's height, is not compared with that of a `Capsule` of the same size.
- Not verified against the oracle: a `Button` that is a row of a `List` or `Form` takes a tap only over its label on the target (seen in
  `Tests/SwipeApp` with a label of the text's size, where a tap in the middle of the row did nothing). A recording of such a tap would settle it.
