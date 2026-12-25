<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Buttons

Spec memo for `Button` in its forms with a title, a system image, a label and a role, the protocols `ButtonStyle` and `PrimitiveButtonStyle` with their
configurations, the styles `automatic`, `plain`, `borderless`, `bordered` and `borderedProminent`, `buttonBorderShape`, `controlSize` and `disabled`.
`Button(action:label:)` without a style is in [Controls](Controls.md), `disabled` and `isEnabled` in [Appearance](Appearance.md), shapes in a
button's label in [Shapes](Shapes.md), a touch in [TouchEvents](../UIKit/TouchEvents.md). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/Buttons.md).

## Scope

To match: frames of buttons, labels and neighbors; the values a style and a label read; the calls of an action through `trigger()`; sample points
of the flat fills and colors. Single pixels (antialiased outlines, the pressed effect's blend) are bounded by PROMPT.md §7.6, "Single pixels in a
line of an app". A unit test on a session's picture finds each drawn part (border fill, title, label shape) by color inside its frame.
At most 70 public probes, and for the forms of "Title and system image forms" at most 25 further ones (ADR-0299).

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
| [image] | S/button/init(_:systemimage:action:), -23bvz, -489qf; S/button/init(_:systemimage:role:action:), -32hud, -pbyu |
| [resource] | S/button/init(_:action:), S/button/init(_:role:action:) (the pages without a suffix) |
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

## Title and system image forms

Documented:

- D13. `Button(_:systemImage:action:)` (iOS 14) and `Button(_:systemImage:role:action:)` (iOS 15) make a `Label` for the button from the title
  and the name of a system symbol. A `LocalizedStringKey` title is treated as by `Text(_:tableName:bundle:comment:)`, a string value as by
  `Text(_:)` [image].
- D14. Both forms, and the title-only forms `Button(_:action:)` and `Button(_:role:action:)`, take a `LocalizedStringResource` as the title (iOS 16);
  the title-only ones make a `Text` [image] [resource].

The pages say nothing of the label's look in a button under a style, shape or control size.

The view made is the `Label<Text, Image>` of `Label(_:systemImage:)` ([SymbolImages](SymbolImages.md), D8), with `Image(systemName:)` for the icon;
its layout, color and absent names are that memo's. The drawing of an icon is Nashi's icon table's and is never probed (ADR-0299). Probes use only
names that the table holds.

Recorded by `SwiftUI/SymbolImages`, not to be probed again: under no style the button's frame equals its `Label`'s, which equals the frame of a
`Label` outside a button (`label_in_button`); the three title forms of `Label` give the same frames (`label_title_forms`); the symbol in a button
has the tint, disabled the tertiary label color (`color_*`).

The forms with an `ImageResource` are not declared ([gaps](../../known-gaps/SwiftUI/Buttons.md)).

### Not probed: these forms

Frames are read by `GeometryReader` behind the button, its neighbors and a `Label(_:systemImage:)` or `Text` of the same title beside it. The parts of
the label made by the initializer cannot be measured apart, so compare sizes. Title in the test font as under "How to observe".

- V1. Unspecified: confirm with a probe. Under `bordered` and `borderedProminent` at each control size, whether the button is the `Label` alone plus
  the padding a text label gets, or has another size (other padding, a minimum, another icon scale or gap): the button's size against the `Label`'s
  under the same `controlSize`, for at least two names of different icon widths.
- V2. Unspecified: confirm with a probe. Whether any of the styles, shapes or control sizes shows the icon alone or the title alone: the button's
  width with a long title against the widths of the title and of the `Label`.
- V3. Unspecified: confirm with a probe. Under `circle`, whether the frame stays that of the capsule or becomes another (a square): the button's size,
  and samples of the fill left and right of the middle; `capsule` and `roundedRectangle` keep the frame or not.
- V4. Unspecified: confirm with a probe. Under `plain` and `borderless`, at control sizes beside `regular`, whether the button stays as large as the
  `Label`: the two sizes.
- V5. Unspecified: confirm with a probe. Whether a role changes the frame of these forms: sizes with no role, `cancel` and `destructive`.
- V6. Unspecified: confirm with a probe. Whether a resource title in a `Text` form and a system image form is as large as the key form, also for a
  resource with an interpolated value and one with Markdown (styled, or shown with its marks): widths against the key and the `String` form.
- V7. Unspecified: confirm with a probe. Whether `trigger()` under a primitive style runs the action handed to each new initializer once per call:
  a log of the calls, one entry per initializer.
- V8. Unspecified: confirm with a probe. Whether the neighbors of a `bordered` button of these forms stand 8 away or at the title's
  text spacing: the positions in a `VStack` and an `HStack` of default spacing.

A tap cannot be delivered by a probe (below). What a tap does, one call of the action and none when disabled, is held by the session test with
injected touches.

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

## Recorded answers

The goldens of iOS 26.2 under `conformance/goldens/SwiftUI/Buttons`; each name below is a probe. The oracle settled U1 to U20 as follows.

Forms, roles and titles
- A title is as large as the same `Text` with or without a role, in the same font (`title_literal_frames`, `title_role_frames`). Roles are
  distinct values and no role is `nil` (`role_value_equality`). A custom style reads the role given to each
  initializer, `nil` for none (`custom_reads_role`, `primitive_reads_role`).
- Under the automatic and borderless styles a title and an unfilled shape are the accent, (0, 136, 255), dark (0, 145, 255); destructive is the
  system red, cancel is the accent (`title_colors_by_role`, `title_colors_dark`, `role_label_shape_colors`). Disabled they are the tertiary
  label whatever the role (`title_colors_disabled`). A `foregroundStyle` around the button or on its label wins over the role's color
  (`role_against_foreground`).
- A `LocalizedStringKey` title styles its Markdown, a `String` value shows its marks (`title_markdown_marks`; the target does not style a key's
  Markdown, see the gaps file).

Styles
- A custom style's label is drawn as content outside a button: title and shape are the primary color, also when disabled, and nothing is dimmed
  (`custom_echo_colors`, `custom_echo_disabled`, `primitive_echo_style`). The button's frame is the body's (`custom_padded_background`,
  `custom_flexible_offer`, `custom_label_twice`, `custom_label_omitted`).
- A style whose body type is `configuration.label`'s own has no call of `makeBody`, on mount or after a change of a value the style holds,
  and the target does not run it (`pressed_at_rest`, `primitive_reads_role`). With another body type it runs once on mount and again only when
  the style or configuration changes (`body_counts_on_state`).
- The innermost `buttonStyle` applies, whether it is a `ButtonStyle` or a `PrimitiveButtonStyle`; `Button(configuration)` takes the style
  around the one being built (`nested_same_kind_styles`, `nested_mixed_kind_styles`, `style_on_button_itself`,
  `configuration_button_under_styles`, `configuration_button_restyled`).
- `trigger()` runs the action once per call, also under `disabled(true)` (`trigger_runs_action`, `trigger_while_disabled`).
  `isEnabled` in a style's body and label follows `disabled` (`custom_enabled_environment`, `primitive_enabled_environment`).
- Plain: title and shape primary, destructive too; disabled, the whole label is at half opacity, a shape's own color too
  (`builtin_plain_colors`, `builtin_plain_disabled`, `list_row_title_colors`). Plain,
  borderless and automatic frames equal the label (`builtin_fixed_label_frames`, `builtin_text_frames`).

Bordered styles
- The platter is the label plus 10 by 5 points per side for `mini` and `small`, 12 by 7 for `regular`, 20 by 15 for `large` and `extraLarge`,
  with no minimum size; a narrow or flexible label takes the offer less the padding (`bordered_fixed_label_frames`,
  `bordered_tiny_label_frames`, `bordered_flexible_label`, `bordered_narrow_title`, `control_size_fixed_frames`, `control_size_text_frames`).
- Bordered: the fill is the secondary system fill for every role (dark (38, 38, 41)), content the accent, red when destructive; with a tint
  the fill is the tint at about 0.18 opacity, 0.25 in the dark scheme (`bordered_platter_fills`, `bordered_content_colors`,
  `bordered_dark_scheme`, `bordered_over_ground`, `bordered_tinted`). Prominent: fill the accent, red when destructive, content white
  (`prominent_platter_fills`, `prominent_content_colors`). A tint wins over the destructive role in both: bordered content and fill, and the
  prominent fill, are the tint's; without a border, automatic and borderless, a destructive title and shape stay the
  system red under a tint (`bordered_tinted`). Disabled, both fill with the secondary system fill and draw content (194, 194, 197),
  dark (82, 82, 87), over it (`bordered_platter_disabled`, `prominent_platter_disabled`, `bordered_content_disabled`,
  `bordered_dark_scheme`).
- A template image takes the content color, an original or automatic one its own (`image_label_by_style`).
- Between bordered buttons and views the default stack spacing is 8; a text's spacing to a neighbor is the text's own
  (`bordered_row_spacing`, `bordered_column_spacing`).

Shapes and control sizes
- `automatic` and `capsule` are capsules at every size; `circle` leaves the frame and draws a circle of the smaller side in its middle; a
  given radius is limited to half the smaller side; the innermost shape wins; plain and borderless have no platter
  (`shape_automatic_by_size`, `shape_capsule_corners`, `shape_circle_frames`, `shape_given_radius`, `shape_nearest_wins`,
  `shape_without_platter`). Shapes of different kinds or radii are unequal (`shape_value_equality`).
- `controlSize` is `regular` by default, the innermost wins, labels read no other font, and the cases are ordered as declared;
  `extraLarge` stays itself in the environment (`control_size_environment`, `control_size_label_fonts`, `control_size_case_order`).
- In a `List` row a title is the accent, destructive red, and disabled (191, 191, 191) over white: the label color at a quarter
  (`list_row_title_colors`).

Radius, navigation bar, links and styles' own environment
- `roundedRectangle` without a radius: 7 at `mini` and `small`, 8 at `regular` (the edges of a given 8), 11 at `large` and `extraLarge`
  (`shape_rounded_default`; 7 and 11 are read from the edge rows away from the corner).
- A style type's own `@Environment` and `@State` are installed (`custom_enabled_environment`, `primitive_enabled_environment`).
- In a navigation bar a bordered button without a tint has no platter, content the accent, red when destructive; prominent keeps its
  platter and ignores a destructive role; a button under no style draws an unfilled shape (202, 202, 202), a set tint's color under a tint
  (`bordered_content_colors`, `prominent_content_colors`, `bordered_tinted`).
- Outside a list a `NavigationLink` is drawn and styled as a button is, and `trigger()` in a primitive style pushes
  (`style_on_button_itself`).

## Not probed

- The colors of a tinted bordered button in a navigation bar for any tint: `bordered_tinted` records content (4, 129, 59), darker than the
  tint (26, 140, 77), on (212, 233, 221). One tint gives no rule; the target draws the tint. Bar buttons with other tints would settle it.
- A navigation bar button under no style in the dark scheme that the bar draws gray, and its title under a tint or a destructive role (the
  target traps). A list's `NavigationLink` under a style of its own, and `controlSize` on a toggle, slider, picker or progress view (the target
  traps).
- The exact corner curves: the target takes a continuous capsule and rounded rectangle and a circular circle; `shape_rounded_default`
  records edges up to 1.2 pixels (at three per point) further in than the target's continuous rows nearest the corner.
- A given radius that is negative (the target: zero) or NaN (the target traps with the member's name).

## Not probed: the pressed state

No probe can hold a finger down, and the app scenario runner taps only. So the following are choices of the target, held by
`Tests/NashiBuildTests/test_button_picture.py` with touches injected into a session, and named in the gaps file as not verified:

- `isPressed` is true from the touch down on the button until the touch ends or is cancelled, and false while the finger is away from the button; a
  change evaluates the style's body again (D5 says only that it is true during the press).
- The action runs on a lift on the button, never for a disabled one.
- The built-in styles show the press at half opacity, the bordered ones their platter too (D9 says only that an effect may show).
- A primitive style's button gets no press or tap handling of its own; only what the style adds acts.

## Declarations

In `Sources/SwiftUI/Buttons.swift`; `ButtonRole.close` and `.confirm` trap, and so far the six system image initializers and the two
resource title initializers (`where Label == Label<Text, Image>` and `Text`). The compile probe their entries name is `compile_title_image_members`:
each with a literal, a `String` value and a `LocalizedStringResource` value, with and without a role. `Button(action:label:)` stays where it was. `ButtonStyleConfiguration.Label` and
`PrimitiveButtonStyleConfiguration.Label` are nested types of their own. `ButtonBorderShape` is declared `Equatable` and `Sendable` only.
The entries are under `SwiftUI/Buttons`; `Button` itself and `Button(action:label:)` keep their entries under `SwiftUI/Button`.
