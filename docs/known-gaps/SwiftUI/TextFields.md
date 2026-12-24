<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/TextFields

What the area leaves out. The memo is [TextFields](../../spec/SwiftUI/TextFields.md). Nothing here is declared, so code
that uses it does not build.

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
