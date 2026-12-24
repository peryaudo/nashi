<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TextFields

Spec memo for `TextField` and `SecureField` with a binding, a prompt and an axis; `textFieldStyle`, `submitLabel`,
`onSubmit`, `keyboardType` and `textInputAutocapitalization`; and `@FocusState` with `focused(_:)` and
`focused(_:equals:)`. The aim is typing through the session, focus by a tap and by the state, the keyboard's arrival and
the field's entry for accessibility. The backing UIKit field's direct editing is in [TextInput](../UIKit/TextInput.md),
the safe area under the keyboard in [KeyboardSafeArea](KeyboardSafeArea.md), and the session's `type`, `tap` and `focus`
requests in [SessionRequests](../NashiHost/SessionRequests.md). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/TextFields.md).

"Documented behavior" comes from documentation. No golden of this area exists yet, so nothing here is stated as an
oracle answer of a SwiftUI field; goldens under `conformance/goldens/SwiftUI/TextFields/` will decide where they differ.
The set is bounded to 70 public probes.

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

## Unspecified: confirm with a probe

How to reach the field: host the view in a visible window of the screen's size, walk the views with `as?` for
`UITextField` and `UITextView` by public API, and read class, frame, `text`, `placeholder`, `isSecureTextEntry`,
`isFirstResponder`, `borderStyle`, `font`, `textColor`, `textAlignment`, `keyboardType`, `returnKeyType` and
`autocapitalizationType`, with the structural snapshot. Text the probe places itself takes a test font; the field's own
text in the system font is probed with the whole snapshot.

No public call delivers a touch or a key in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md)). Focus is
therefore driven by the state and by `becomeFirstResponder()`, and typing by `insertText(_:)` and `deleteBackward()` on
the field found. A tap and a real return key can only be seen in a recorded app session.

Layout and drawing:

- U1. Size of each field offered more and less than it needs, for each style and for empty, short and long text: fills
  the width or hugs the text; the height; whether `plain`, `automatic` and `roundedBorder` differ in frame, and which
  `borderStyle` each gives. Record `automatic` beside `plain` in a stack, a `Form` and a `List`.
- U2. The placeholder when a prompt and a title are both given (prompt or title), when the prompt is `nil`, and when the
  title is empty; whether a `Text` prompt's font or color modifiers reach it; whether a `label:` view that is not a
  `Text` gives any placeholder.
- U3. Which view backs a field with `axis: .vertical` (`UITextField`, `UITextView` or neither), its height for one line,
  several lines and more than fit, and under `lineLimit`; whether `axis: .horizontal` equals no axis.
- U4. Font, color and alignment inherited from `font`, `foregroundStyle`, `multilineTextAlignment`, `tint` and
  `disabled` on a field.

Binding and submission:

- U5. Whether `insertText` and `deleteBackward` on the found field write the binding, how many writes one call with two
  characters makes, and whether an equal value writes. The same for a secure field, and what its `text` reads.
- U6. A binding set by the app while the field is focused and not: the field's `text` afterwards, and a binding setter
  that rejects or rewrites what was typed.
- U7. Whether `onSubmit` runs for `textFieldShouldReturn` called on the field's `delegate`, for
  `sendActions(for: .editingDidEndOnExit)` or for `insertText("\n")`; the order of nested actions; whether `.search`
  alone runs for a field; and whether focus and the keyboard remain after a submit, for one-line and vertical fields
  (a vertical one may take the newline as text).
- U8. The return key type each `submitLabel` gives, without one, without and with `onSubmit`, and whether the nearest of
  nested labels wins. `UIReturnKeyType`'s numbers are not documented; compare with its cases.
- U9. The `keyboardType` and `autocapitalizationType` the field reads for each modifier, without one, for nested ones
  and for `nil` (D14: the outer value, or `sentences`), and for `SecureField` without a modifier. Whether `insertText`
  applies capitalization to what is typed (`abc` stays or becomes `Abc`).

Focus:

- U10. A state set in `onAppear`, in a task, in `body`'s owner before mount and after: whether the field becomes first
  responder at once, in a later turn or not at all; the body counts.
- U11. A state after `becomeFirstResponder()` and `resignFirstResponder()` on the found field; after the field is
  removed, hidden or disabled; set to a value no view carries (stays or returns to `nil`); and moved from one field to
  another (whether `nil` is seen between).
- U12. Two fields with one value (D17), two bindings on one field, and `focused(_:)` on a stack around two fields.
- U13. Keyboard notifications, and the safe area under a field focused by the state.

Accessibility and construction:

- U14. Label, value, traits and frame of the element of each field, empty, with text and secure, at rest and focused,
  with and without a prompt and a `label:` view, read as `SwiftUI/AccessibilityModifiers` probes read elements. The
  value of a secure field with text, above all, is open.
- U15. `SubmitTriggers.RawValue` (declared `Int` here), the raw values of `text` and `search`, and whether
  `Axis.description` is the case's name.
- U16. `TextInputAutocapitalization(_:)` for each `UITextAutocapitalizationType`: `nil` or not.

## Declarations

In `Sources/SwiftUI/TextFields.swift`, and the three trait properties in `Sources/UIKit/UITextField+Traits.swift`; every
body that does anything is a trap until implemented.

- `TextField`: the `String` initializers with a `LocalizedStringKey` or `StringProtocol` title, with and without
  `prompt` and `axis`, and the two `label:` ones. `SecureField`: the same without `axis`.
- `TextFieldStyle` with `automatic`, `plain`, `roundedBorder` and their three types. The protocol has no public
  requirement, so an app's own style has no effect to give and `textFieldStyle` traps for it.
- `SubmitLabel`, `SubmitTriggers`, `TextInputAutocapitalization`, `FocusState` with its `Binding`, `Axis` (not
  `Axis.Set`), and the seven `View` modifiers.
- `UITextField.keyboardType`, `returnKeyType` and `autocapitalizationType`, so that probes can read what the modifiers
  set.

Compile probes are named in the `api-docs` entries: `compile_field_initializers`, `compile_axis_initializers`,
`compile_styles`, `compile_submit`, `compile_input_traits` and `compile_focus` under `SwiftUI/TextFields/`.
