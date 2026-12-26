<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TextFields

Spec memo for `TextField` and `SecureField` with a binding, a prompt and an axis; `textFieldStyle`, `submitLabel`,
`onSubmit`, `keyboardType` and `textInputAutocapitalization`; and `@FocusState` with `focused(_:)` and
`focused(_:equals:)`. The aim is typing through the session, focus by a tap and by the state, the keyboard's arrival and
the field's entry for accessibility. The backing UIKit field's direct editing is in [TextInput](../UIKit/TextInput.md),
the safe area under the keyboard in [KeyboardSafeArea](KeyboardSafeArea.md), and the session's `type`, `tap` and `focus`
requests in [SessionRequests](../NashiHost/SessionRequests.md). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/TextFields.md).

"Documented behavior" comes from documentation. "Oracle answers" are what the public probes under
`conformance/probes/SwiftUI/TextFields/` record; each names its probe. The set is bounded to 70 public probes,
beside the seven `look_rounded_border_*` probes of the item `UIKit/TextFieldLook`, which its goal counts. These record
the frame, the pixels across the top and left edges and the middle color of a `.roundedBorder` field 150 points wide:
a one-line `TextField` in the light and the dark style, a vertical one in both styles, enabled and disabled (of these
four only the light, enabled one is recorded yet), and a `SecureField` with 6 characters, which
also records the dots' columns and rows, which `drawHierarchy` leaves out. What they show of the border is in
[TextInput](../UIKit/TextInput.md), "Drawing".

## Sources

Read 2026-12-24, at most one page per second, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. `S` stands for
`https://developer.apple.com/documentation/swiftui`. The page of each overload of each initializer is the `url` of its
entry in `api-docs/SwiftUI.json`.

| Tag | Page |
|---|---|
| [TF] [SF] | S/textfield, S/securefield |
| [TF.init] [TF.prompt] [TF.axis] | S/textfield/init(_:text:), S/textfield/init(text:prompt:label:), S/textfield/init(text:prompt:axis:label:) |
| [TF.old] | S/textfield-deprecated |
| [style] [auto] [plain] [rounded] | S/textfieldstyle, S/textfieldstyle/automatic, S/textfieldstyle/plain, S/textfieldstyle/roundedborder |
| [submit] [triggers] [scope] | S/view/onsubmit(of:_:), S/submittriggers (and its `text`, `search` pages), S/view/submitscope(_:) |
| [label] | S/view/submitlabel(_:), S/submitlabel |
| [keyboard] | S/view/keyboardtype(_:) |
| [caps] | S/view/textinputautocapitalization(_:), S/textinputautocapitalization and its member pages |
| [focus] | S/focusstate, S/focusstate/binding, S/focusstate/wrappedvalue, S/focusstate/projectedvalue |
| [focused] [equals] | S/view/focused(_:), S/view/focused(_:equals:) |
| [axis] | S/axis |

## Documented behavior

### The fields

- D1. A `TextField` shows editable text bound to a value. A `String` binding is updated continuously while the person
  types or edits [TF].
- D2. A `SecureField` is a field whose text is hidden: one dot for each typed character. Its string binding is updated
  on every keystroke or edit. The dots are hidden in a screenshot on iOS, and the contents cannot be copied or cut [SF].
- D3. The title or label says what the field is for. On iOS a field takes the prompt as its placeholder if the
  initializer gave one, and otherwise the label; a form on iOS does the same and shows no separate label [TF] [SF].
- D4. `prompt` defaults to `nil` in the `label:` initializers [TF.prompt].
- D5. `axis` is the direction in which the field scrolls text that does not fit; a style may not respect it [TF.axis].
- D6. `Axis` has `horizontal` and `vertical` [axis].

### Styles

- D7. `textFieldStyle(_:)` sets the style of the fields within a view, so it applies from a container to its fields
  [style] [TF].
- D8. `automatic` is the style the platform and context recommend; `plain` has no decoration; `roundedBorder` draws a
  system-defined rounded border, and is marked deprecated from iOS 27.3, after the pinned oracle [auto] [plain]
  [rounded].

### Submission

- D9. `onSubmit(of:_:)` runs its action when the person presses the hardware or software return key in a `TextField`
  or `SecureField`. It may be set on one field or on a hierarchy, and `of` defaults to `.text` [submit].
- D10. `SubmitTriggers` is an option set; `text` stands for text input controls and `search` for the fields of
  `searchable`, so an action for one does not run for the other [triggers] [submit].
- D11. `submitScope` (not declared here) stops a trigger from reaching actions higher up; without it a trigger travels
  up the hierarchy [submit] [scope].
- D12. `submitLabel(_:)` names what submitting does (`done`, `go`, `send`, `join`, `route`, `search`, `return`, `next`,
  `continue`) for the views in the modified one [label].

### Keyboard traits

- D13. `keyboardType(_:)` chooses the keyboard for text entry in a view, `default` among the choices [keyboard].
- D14. `textInputAutocapitalization(_:)` says when the keyboard's shift is on by itself: `never`, `words`, `sentences`
  or `characters`. The default is `sentences`; `nil` changes nothing [caps]. `TextInputAutocapitalization` can be made
  from a `UITextAutocapitalizationType`, by an initializer that may fail [caps].

### Focus

- D15. A `FocusState` value is a `Bool` or an optional `Hashable`. While focus is in no bound view it reads `false` or
  `nil`. Setting it moves focus to the view bound to that value; setting `false` or `nil` removes focus, which dismisses
  the keyboard [focus] [focused] [equals].
- D16. When focus moves to a view bound with `focused(_:)` the state becomes `true`, and with `focused(_:equals:)` it
  becomes the given value; when focus leaves it is reset [focused] [equals].
- D17. One view may carry several bindings of one state, and each value focuses it. Two views with the same value are
  ambiguous: moving focus to either sets it, setting it focuses the first and SwiftUI warns at run time [focus].
- D18. `focused(_:)` on a container is also `true` while a view inside it has focus, when each has its own state
  [focus].

## Target rules

From documentation and earlier observations; the SwiftUI field's own behavior is checked by the probes below.

- K1. A focused field is the key window's first responder and a `UIKeyInput`, so the keyboard is up as
  [KeyboardSafeArea](KeyboardSafeArea.md) K1 says, however it got the focus: a tap, the state or
  `becomeFirstResponder()`. It goes when focus is removed (D15).
- K2. A tap through the session on a field focuses it, and `nashi type` delivers its text to the focused field, whose
  binding follows (D1, D2; [SessionRequests](../NashiHost/SessionRequests.md)). A state bound to it follows too (D16).
- K3. The field, its text or prompt, a secure field's dots and a style's border are parts that a session's picture shows
  (PROMPT.md §7.6); a unit test finds each.

About accessibility, the one observation in hand is of a text field of a test app, not of a probe of this area: under a
session it reads its placeholder as value, no label, bit 18 of the traits, and bit 21 as well while first responder
([AccessibilityBasics](../UIKit/AccessibilityBasics.md), at D3, and its
[gaps file](../../known-gaps/UIKit/AccessibilityBasics.md), "Text fields").

## Oracle answers

Probe names are those under `conformance/probes/SwiftUI/TextFields/`. The system font's answers are read as values
(frame, text, point size, in `field_system_font`): the target's probe host records the text of a snapshot node for
`UILabel` only. A probe that names a Liberation face registers it first.

Layout and drawing:

- A field is as wide as its offer and as high as it needs, whatever height it is offered (`layout_widths`,
  `layout_cramped`). `automatic` and `plain` are one frame with border style none, in a stack and in a `List`;
  `roundedBorder` is 34 points high in 17 point fonts, with the rounded border (`styles_in_stack`, `styles_in_list`). A style applies from
  a container and an inner one wins (`style_from_container`).
- A field's line is its font's ascender and descender; the face's line gap is left out (`inherit_font`: 33 for a 28
  point face with a gap; `placeholder_styled_prompt`: 33.667 for a 30 point prompt).
- A field that holds text is its line and 5/3 points high, up to a pixel: 18.667 in the 17 point test face. One that
  never held text nor had the focus takes the system font's line for that (22), or its placeholder's line if higher,
  and is 18.667 once it had the focus (`layout_widths`, `keyboard_safe_area_under_field`). A secure field is its line,
  with no points added (17; `placeholder_secure`, `style_secure_fields`). In the default system font it is 21 with a
  placeholder, 20.333 with text, and 34 when `roundedBorder` either way (`field_system_font`).
- A placeholder in the system font takes its line rounded up to a whole point: an empty field in a 34 point system
  font is 41 high. One in a registered face takes it up to a pixel (`field_system_font`,
  `placeholder_styled_prompt`).
- `roundedBorder` is at least 34 high. In a 34 point system font it is 50.333 with text and 49 with a placeholder
  only, and 37 where only the prompt has a 24 point system font (`field_system_font`).
- `UIHostingController.sizeThatFits(in:)` answers a field in whole points: its text's or prompt's width under the
  greatest and infinite offers, 0 under a zero offer, and 22, 19 and 17 high for an empty, a filled and a secure field
  (`layout_widths`).
- The placeholder is the prompt when one is given, even an empty one (which leaves none); otherwise the label's first
  text, and none for a label without text (`placeholder_prompt_over_title`, `placeholder_empty_title`,
  `placeholder_label_views`, `placeholder_secure`). A styled prompt leaves `textColor` alone (`placeholder_styled_prompt`).
- A vertical field is a text view, as high as its lines (17 each in the test face, 22 each in the default font:
  `field_system_font`) and no higher than offered; `axis: .horizontal` is as no axis (`axis_vertical_one_line`,
  `axis_vertical_many_lines`, `axis_vertical_placeholder_tree`, `axis_horizontal_like_none`).
- A rounded vertical field is its lines and 8 points high, with no least height (25 and 59 in the test face, 30 and 74
  in the default font), or the height it is given. Its text view stands 6 points in from each side, as high as its
  lines and at most the field's height less 8, centered, unscrolled without the focus; no view around it has a border,
  a corner radius or a background (`axis_vertical_many_lines`).
- The field takes the font, `foregroundStyle` as `textColor`, the tint, the alignment (leading reads `natural`) and
  `disabled`, under which it keeps the label color and refuses the focus (`inherit_font`, `inherit_color_and_tint`,
  `inherit_alignment`, `inherit_disabled`).

Binding and submission:

- Taking the focus writes the field's text to the binding twice, and each `insertText` or `deleteBackward`, an empty
  insertion too, writes it twice (`typing_writes_binding`, `typing_secure`, `typing_vertical_writes`).
- While focused the field keeps what was typed when the binding rejects or rewrites it, and takes a value the app sets;
  on losing the focus it shows the binding's value (`binding_rejects_typed`, `binding_rewrites_typed`,
  `binding_set_by_app`).
- The field has a delegate whose `textFieldShouldReturn` answers true. Neither that call nor a newline within inserted
  text runs `onSubmit`; a one-line field turns the newline into a space, a vertical one keeps it
  (`submit_delegate_return`, `submit_newline_text`, `submit_vertical_newline`, `submit_nested_actions`,
  `submit_secure_field`, `submit_search_trigger_only`). So no probe shows what a submit does.
- `submitLabel` sets the return key type, `return` being `default`; `onSubmit` alone changes none
  (`submit_label_values`, `submit_label_nested`, `submit_label_without_and_with_action`).
- `keyboardType` sets the field's, the nearest one winning; capitalization is `sentences` unless set, `nil` keeps the
  outer one, and `insertText` applies none (`keyboard_type_all`, `keyboard_type_nested`, `capitalization_nil_nested`,
  `capitalization_typed_text`). `TextInputAutocapitalization` is made from every UIKit type (`capitalization_from_uikit`).
- `SubmitTriggers` has an `Int` raw value, `text` 1 and `search` 4; `Axis.description` is the case's name
  (`trigger_and_axis_values`).

Focus:

- A state set in `onAppear` or after mounting reads its old value at once and moves the focus by the next turn, without
  evaluating a body that does not read it (`focus_set_at_appear`, `focus_set_after_mount`).
- The state follows the first responder; a removed or disabled field resets it, a field made transparent keeps it
  (`focus_follows_responder`, `focus_field_removed`, `focus_field_hidden_or_disabled`). A value no view carries is
  ignored (`focus_value_without_view`).
- Of two views with one value the last takes the focus, against D17's "first"; a container's state focuses its first
  field and is set while any field in it has the focus (`focus_two_views_one_value`, `focus_on_container`,
  `focus_two_bindings_one_field`).
- The keyboard's will and did show notifications (height 335) come with each focus, also when it moves from one field to
  another, and the hide ones when it goes (`keyboard_arrives_for_state`, `focus_moves_between_fields`,
  `focus_cleared_by_state`).
- A field in a `List`, focused by its state, keeps the focus, the state, the binding and the keyboard over two
  insertions (`styles_in_list`).

Accessibility:

- Without a client, a walk of the hosting view's UIKit elements finds no field (`element_*`).

The app recording of `Tests/TextFieldsApp` (`recorded-trees.json`), under a session:

- A field's element has no label, the text as value, or the placeholder while it is empty, and traits 262144, with
  2097152 more while it is focused and 16777216 more for a secure field, whose value is one `•` for each character. A
  vertical field reads the same. A tap focuses a field and brings the keyboard.
- Typing the return key into a one-line field runs `onSubmit` and takes the focus and the keyboard away. In a vertical
  field it is a newline in the text and runs nothing.
- A focused secure field with text is 22 high, as a plain field; without the focus it is 20.333 (one reading has 20).
- A vertical field 40 high that holds two lines of 22 has scrolled to the last: its content stands 4 points higher,
  44 high, with an insertion point 2 by 24 in the tint after the last character, one point above the line.

## Target behavior

- A field is a `UITextField`, or for a vertical axis a text view, at the origin of a view of its own, kept from pass to
  pass; focus, typing and the keyboard are UIKit's. A field that a pass does not draw leaves the screen and the focus.
- A touch reaches a field in a navigation stack as it reaches one outside, though the stack's views take no touches
  themselves: not one of a covered screen or of a tab that is not shown, nor one under a navigation bar, tab bar or
  bottom toolbar. Session tests of
  `Tests/NashiBuildTests/test_live_session.py` hold this for the containers of a stack.
- Rounded height is the plain height and 8 points more, at least 34.
- A newline that a session types into a one-line field is the keyboard's return key: it runs the `onSubmit` actions of
  `.text`, inner ones first, and ends the editing. Text after it goes to the input that has the focus then; with none,
  the request fails.
- A focused vertical field with more lines than its height shows the last ones, and has the insertion point as
  recorded after the typed text. A rounded one is laid out as recorded and draws the one-line field's border around the
  whole field.
- The field of `searchable` submits nothing, so it traps with `View.onSubmit(of:_:)` where an action of the `search`
  trigger reaches it. On another view such an action is kept and never runs.
- Traits that `accessibilityAddTraits` or `accessibilityRemoveTraits` write join or leave the field's own.
  `accessibilityElement(children: .combine)` of a field traps.

## Not probed

- The order of nested `onSubmit` actions, what an action reads of the focus, and a return key on a field without an
  action (taken to end the editing as with one).
- A field's size under a `nil` width proposal (`fixedSize`, which the target lacks).
- A rounded field whose placeholder is in a registered face.
- A field in a `Form`, and a vertical field under `lineLimit`.
- A vertical field with `roundedBorder`: its border in the dark style or disabled, where typed text sits inside its
  view (the target has no `textContainerInset` or `caretRect`), how it scrolls under the focus, and what a tap on its margins does.
- The insertion point of a vertical field in another font, and where it stands when the field is not scrolled.
- The traits written onto a field, and a field inside `accessibilityElement(children:)`.

`accessibilityAddTraits` and `accessibilityRemoveTraits` on a field, and a field inside
`accessibilityElement(children: .combine)`, are not observed: without a client a probe finds no element for a field
(see the accessibility answers), so only a recording of a test app under a session can give the traits, label and
value. None was made, and nothing above states a rule for them.

`keyboard_inset_field_enables_button` (beyond the area's bound, under the allowance of `HumanApp/Conversations`, ADR-0376) puts a field and a button that is disabled while the field is empty in a bottom `safeAreaInset`. At rest, with the field focused and after typing into it, it records the button's frame and `isEnabled`, the field's responder state and the hit test at the button's middle. No public call delivers a touch and the probe host is no accessibility client, so it observes no tap and no label. The oracle records a 301-point upward shift of the button when the field becomes first responder. Inserting text enables the button while preserving its frame and the field's focus. At all three readings the button-center hit test returns a view other than the field.

`keyboard_inset_scroll_content_fits` and `keyboard_inset_scroll_content_overflows` put a field and an image button in a bottom `safeAreaInset` of a vertical `ScrollView`, with 3 and 30 rows of 40 points. Both recordings keep the scroll view at the full window frame, the content inset at zero, the adjusted top inset at 62 and the vertical offset at −62 through focus, typing and resignation. The adjusted bottom inset grows from 84 to 385 points on focus, and the row and button move up by the same 301 points. Typing leaves those positions unchanged. Resigning restores the inset and row positions, while the field retains its edited height and remains centered in the row.

## Declarations

In `Sources/SwiftUI/TextFields.swift`, and the three trait properties in `Sources/UIKit/UITextField+Traits.swift`; implemented in the same file and in
`Sources/UIKit/HostedTextInput.swift`.

- `TextField`: the `String` initializers with a `LocalizedStringKey` or `StringProtocol` title, with and without
  `prompt` and `axis`, and the two `label:` ones. `SecureField`: the same without `axis`.
- `TextFieldStyle` with `automatic`, `plain`, `roundedBorder` and their three types. The protocol has no public
  requirement, so an app's own style has no effect to give and `textFieldStyle` traps for it.
- `SubmitLabel`, `SubmitTriggers`, `TextInputAutocapitalization`, `FocusState` with its `Binding`, `Axis` (not
  `Axis.Set`), and the seven `View` modifiers.
- `UITextField.keyboardType`, `returnKeyType` and `autocapitalizationType`, so that probes can read what the modifiers
  set.

The seven modifiers' `api-docs` entries are filed under `SwiftUI/View` with the other `View` modifiers; their probes,
behavior and compile, stay in this area.

Compile probes are named in the `api-docs` entries: `compile_field_initializers`, `compile_axis_initializers`,
`compile_styles`, `compile_submit`, `compile_input_traits` and `compile_focus` under `SwiftUI/TextFields/`. The
entries of `TextField.body` and `SecureField.body` name `compile_field_bodies`, which is not written: the two members
are not verified against the oracle ([gaps file](../../known-gaps/SwiftUI/TextFields.md), "Field bodies").
