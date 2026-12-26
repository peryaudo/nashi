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
At most 70 public probes, and for the forms of "Title and system image forms" at most 25 further ones (ADR-0299); beyond these, up to
fifteen public probes for what the public set leaves out of "Domain of the rules" (ADR-0355), and at most eight for the label font that no one
sets ("Label font by control size").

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

### Recorded: these forms

- V1. Under `bordered` and `borderedProminent` the button is the `Label` plus the padding of a text label at each control size
  (`image_bordered_small_sizes`, `image_bordered_large_sizes`, `image_prominent_small_sizes`, `image_prominent_large_sizes`).
- V2, V3. Only `circle` shows the icon alone: the frame is the icon's own size plus the padding, and the circle of the smaller side is drawn
  in its middle (`image_shape_regular`, `image_shape_large`, `image_long_title_circle`, `image_long_title_bordered`,
  `image_long_title_unbordered`).
- V4. `plain` and `borderless` buttons are as large as the `Label` (`image_plain_control_sizes`, `image_borderless_control_sizes`).
- V5. A role does not change the frame (`image_role_frames_bordered`, `image_role_frames_prominent`, `image_role_frames_unbordered`).
- V6. A resource title is as large as the key form (`resource_title_frames`), also with Markdown, which iOS styles in both
  (`resource_markdown_frames`). With an interpolated value the two differ (`resource_interpolated_frames`: 204 and 244 wide); the target
  does not build it.
- V7. `trigger()` runs the action of each new initializer once per call (`image_forms_trigger`, `image_forms_trigger_disabled`).
- V8. Bordered buttons of these forms stand 8 apart and from views; a text's spacing is its own (`image_bordered_row_spacing`,
  `image_bordered_column_spacing`).
- V9. A `Label` given to `Button(action:label:)` shows its icon alone under `circle` too: with a system image the same frames, with a color of
  34 by 14 points as the icon 58 by 28 at `regular` and 74 by 44 at `large`, so the height is the icon's, not the label's
  (`image_label_circle_regular`, `image_label_circle_large`).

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
  `bordered_dark_scheme`): the label is at three quarters opacity, the platter is not (U-D2).
- A template image takes the content color, an original or automatic one its own (`image_label_by_style`).
- Between bordered buttons and views the default stack spacing is 8; a text's spacing to a neighbor is the text's own
  (`bordered_row_spacing`, `bordered_column_spacing`).

Shapes and control sizes
- `automatic` and `capsule` are capsules at every size; `circle` leaves the frame and draws a circle of the smaller side in its middle; a
  given radius is limited to half the smaller side; the innermost shape wins; plain and borderless have no platter
  (`shape_automatic_by_size`, `shape_capsule_corners`, `shape_circle_frames`, `shape_given_radius`, `shape_nearest_wins`,
  `shape_without_platter`). Shapes of different kinds or radii are unequal (`shape_value_equality`).
- `controlSize` is `regular` by default, the innermost wins, labels read no other font (the font drawn with is under "Label font by control size"), and the cases are ordered as declared;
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

## Label font by control size

One rule gives the font of a text or symbol in the label of a button that finds no other font:

| Style | `mini`, `small` | `regular`, `large`, `extraLarge` |
|---|---|---|
| `bordered`, `borderedProminent`, anywhere | `subheadline` | `body` |
| `borderless`, no style | `subheadline`; in a `List` row or a navigation bar `body` | `body` |
| `plain`, own style | `body` | `body` |

- `default_font_bordered`, `default_font_unbordered`: the frames equal those of a `Text` in `subheadline` or `body`, weight included. The same
  under `extraExtraExtraLarge` and `accessibilityLarge` (`default_font_larger_category`, `default_font_accessibility_category`).
- The system image forms give title and icon the same style; a `Text` outside a button keeps `body` (`default_font_system_image`).
- A font around the button or on its label wins. A bold or a weight around the button styles the default (`default_font_set_font`).
- In a `List` row and a navigation bar a button under no style keeps `body` and a bordered one takes `subheadline`; a custom style's label
  keeps `body`; `Button(configuration)` under `bordered` takes `subheadline` (`default_font_places`, `default_font_bar`).
- A navigation bar button under no style is 36 high and 24 wider than its title (`default_font_bar`); the target gives the title's frame
  (the gaps file).
- `\.font` read in the label stays unset (`control_size_label_fonts`), so the target chooses the style where a text or symbol finds no font.
- Under `accessibilityLarge` the platter's horizontal padding is 14 at `mini` and `small` and 16 at `regular`, 4 more than at the other
  recorded categories (`default_font_accessibility_category`). The target adds the 4 at all five accessibility categories.

Not probed: `borderless` named in a `List` row or a navigation bar, and `borderedProminent` in either (the target follows the table);
`large` and `extraLarge` under an accessibility category (the target keeps 20 by 15), and the padding under the four accessibility categories
other than `accessibilityLarge`.

## Not probed

- The colors of a tinted bordered button in a navigation bar for any tint: `bordered_tinted` records content (4, 129, 59), darker than the
  tint (26, 140, 77), on (212, 233, 221). One tint gives no rule; the target draws the tint. Bar buttons with other tints would settle it.
- A navigation bar button under no style in the dark scheme that the bar draws gray, and its title under a destructive role without a tint
  (the target traps; under a tint the title is the tint's, [Tint](Tint.md)). A list's `NavigationLink` under a style of its own (the target
  traps). The sizes of a toggle, slider, picker or progress view are in [FormControls](FormControls.md#control-sizes).
- A template image in a borderless navigation bar button without a tint, and a symbol or image there under a destructive role: the target
  draws the label color, as a symbol takes there ([SymbolImages](SymbolImages.md)). Samples of both would settle it.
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

## Domain of the rules

The inputs that the rules of this memo speak of. A rule holds for every value of an axis and every combination it does not limit, so the public
set should ask for them; the target takes what such probes show as general rules, never as values of single cases.

| Axis | Values |
|---|---|
| Form | `action:label:`, `role:action:label:`, title and `role:` title, system image and `role:` system image, `Button(configuration)` |
| Title | key, `String` value, `LocalizedStringResource`; one line or wrapped |
| Label | text, system image with title, image, shape or color, several views, none; fixed, flexible, below a platter's smallest look |
| Role | none, `cancel`, `destructive` |
| Style | none, `automatic`, `plain`, `borderless`, `bordered`, `borderedProminent`, own `ButtonStyle`, own `PrimitiveButtonStyle`; nested |
| Border shape | unset, `automatic`, `capsule`, `circle`, `roundedRectangle`, a given radius; nested |
| Control size | unset and the five cases; nested |
| State and look | enabled, disabled, `disabled(false)` inside `disabled(true)`; light, dark; no tint, a tint; a `foregroundStyle` |
| Place | stack, `List` row, navigation bar |

### Combinations asked under ADR-0355

Held against the public probes on 2026-12-24, these were not asked and then were: a role's color against a `foregroundStyle`; the dark scheme
for `plain`, `cancel`, a destructive role in a bordered style, a disabled `plain` and a list row (`dark_scheme_role_colors`); disabled image
labels and system image forms under each style, `Button(configuration)` and an inner `disabled(false)`
(`image_label_unbordered_states`, `image_forms_disabled_colors`, `disabled_rebuilt_and_reenabled`); border shapes on `bordered` with text and
color labels, with a role or `disabled` (`bordered_shape_text_and_color`); title forms under `circle` (`title_forms_in_circle`); shapes at
other control sizes (`shape_at_control_sizes`); a built-in style inside another (`builtin_inside_builtin`). All follow the rules above.

The open points, U-D1 to U-D7, are answered:

- U-D1. Under `bordered` and `borderedProminent` a `foregroundStyle` around the button or on its label colors the content, under a role too;
  the fill stays the button's (`bordered_foreground_style`).
- U-D2. A disabled button keeps a `foregroundStyle`: unchanged without a border (automatic, borderless), at half opacity under `plain`, at
  three quarters over the untouched platter under `bordered` and `borderedProminent` (`disabled_under_foreground_style`). The untinted
  disabled bordered content (194, 194, 197) is the tertiary label at the same three quarters.
- U-D3. A tint leaves a `plain` button's title and shape primary, destructive too (`plain_under_tint`).
- U-D4. A disabled button under a tint has the untinted disabled colors (`disabled_under_tint`).
- U-D5. A tinted `borderedProminent` in the dark scheme fills with the tint as given, content white, destructive too
  (`prominent_tinted_dark_scheme`).
- U-D6. A custom style gets no platter, clip or padding under `buttonBorderShape` and `controlSize` (`custom_style_size_shape`).
- U-D7. `Button(configuration)` takes the control size and shape around the styled button where its style's body sets none, and the body's
  own otherwise (`configuration_button_size_shape`).

Not probed: a fixed color fill or an original image in a disabled bordered button. The target fades them at three quarters as it does a
`foregroundStyle`.

## Declarations

In `Sources/SwiftUI/Buttons.swift`; `ButtonRole.close` and `.confirm` trap. The compile probe of the system image and resource title
initializers is `compile_title_image_members`: each with a literal, a `String` value and a `LocalizedStringResource` value, with and without a
role. `Button(action:label:)` stays where it was. `ButtonStyleConfiguration.Label` and
`PrimitiveButtonStyleConfiguration.Label` are nested types of their own. `ButtonBorderShape` is declared `Equatable` and `Sendable` only.
The entries of the types of this area, their members and conformances are under `SwiftUI/Buttons`. Members of `Button`, `View` and `EnvironmentValues` are
entered under `SwiftUI/Button`, `SwiftUI/View` and `SwiftUI/EnvironmentValues`, the areas of those types. `ButtonBorderShape`'s conformances to
`Animatable`, `InsettableShape`, `Shape` and `View` are listed and not declared ([gaps](../../known-gaps/SwiftUI/Buttons.md)); their compile probe,
`compile_ButtonBorderShape_shape`, is not written: the public probes stand at the area's limit of 70 and 25, and the conformances are beside
the goal of the area. The item that declares them writes it.
