<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/TextFields

What the area leaves out. The memo is [TextFields](../../spec/SwiftUI/TextFields.md).

## Failing probes

- `field_system_font`: its snapshot records the `text` of a `UITextField` node. The target's probe host
  (`conformance/ProbeKit/Sources/UIKitSnapshot.swift`, under `NASHI_TARGET_PROBE_HOST`) records text for labels only.
- `inherit_font`, `placeholder_styled_prompt`: they use `Font.custom("LiberationSans-Bold", ...)` without registering the
  face, which the oracle's host has and the target's does not, so the target falls back to the system font: 35.333 and 36
  points high where the recordings have 34 and 34.667.

## Behavior

- A field with a vertical axis takes no border style, no submit label and no keyboard traits; its `UITextView` is one
  only for text, focus and typing. `SecureField` does not clear on editing again.
- A field in a row of a `List` that is scrolled out of sight loses the focus.
- A label of a field without a prompt is read through `Text`, the stacks, groups and layout modifiers; another view
  around the text traps. A gradient foreground on a field traps.
- Under a session, a secure field that holds text traps, as does a list row holding a field where a modifier writes.

## Not declared

Nothing below is declared, so code that uses it does not build.

## Initializers

- The `LocalizedStringResource` initializers of both fields.
- `TextField` with a value: `value:format:` and `value:formatter:`, with and without `prompt`.
- `TextField` with a `selection` binding, and `TextSelection`.
- The deprecated ones with `onEditingChanged` or `onCommit`, of both fields.

## Modifiers and types

- `autocorrectionDisabled(_:)`, `disableAutocorrection(_:)`, `textContentType(_:)`, `submitScope(_:)`,
  `textSelection` and `textInputBorderShape(_:)`.
- `focusable`, `defaultFocus`, `focusedValue` and the rest of the focus system; `scrollDismissesKeyboard` belongs to
  `SwiftUI/ScrollPosition`.
- `Axis.Set`, and `Axis`'s `RawRepresentable` conformance, whose raw type the pages read do not give.
- `BorderedTextFieldStyle` and `textFieldStyle(.bordered)`, from iOS 27.0, after the oracle's 26.2.
  `SquareBorderTextFieldStyle`, which is for macOS.
- An app's own `TextFieldStyle`: the protocol's requirement is not public.
- `onSubmit(of: .search)` for the field of `searchable` is not part of this area
  ([Searchable](Searchable.md)).

## Not observed by the probes

The target declares none of these, so no probe uses them and the oracle records nothing about them:

- a field in a `Form` (U1; the styles are recorded in a stack and a `List`);
- a vertical field under `lineLimit` (U3);
- a focus state set from `task` (U10; `onAppear` and a set after mounting are recorded);
- `sendActions(for: .editingDidEndOnExit)` on the found field (U7; the delegate's return and a typed newline are
  recorded).

A tap and the software keyboard's return key need a recorded app session.
