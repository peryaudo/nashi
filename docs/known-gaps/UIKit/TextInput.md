<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/TextInput

What the area leaves out. The memo is `docs/spec/UIKit/TextInput.md`.

## Editing interaction

- The editing state of `UITextField`: `isEditing`, the delegate's begin/end/should-change/return/clear messages, the
  `.editingDidBegin`, `.editingChanged`, `.editingDidEnd` and `.editingDidEndOnExit` control events, and
  `UITextField.textDidBeginEditingNotification` and its siblings. The delegate's should-begin and should-end decisions
  are consulted for acquisition and resignation respectively.
- Focus by tapping a field (memo D12, U12): the target delivers no touch to a field's control tracking.
- `attributedText`, `placeholder`, `font`, `textColor`, `textAlignment`, `clearButtonMode`, `clearsOnBeginEditing` and the
  overlay views are not declared.

## Selection

- `UITextInput`, `UITextPosition`, `UITextRange`, `selectedTextRange`, marked text and the cursor. `insertText(_:)` and
  `deleteBackward()` act on a field without a settable selection; the insertion position follows memo R9.

## Keyboards

- No software or hardware keyboard is shown, and acquiring focus posts no keyboard notification
  (`docs/known-gaps/UIKit/KeyboardNotifications.md`). The `UITextInputTraits` properties stay declared and unimplemented.
- `inputView`, `inputAccessoryView`, `reloadInputViews()`, `textInputMode`, key commands and `UIPress` delivery to the first
  responder are not declared.
- The text a typed key delivers to `insertText(_:)` is not observed (memo, "Not probed").

## The text field's drawing

- A `UITextField` draws nothing of its text, border, placeholder or cursor; snapshots of a field are not compared.

## `UITextView`

- Declared with `UIKeyInput` (KeyboardNotifications) and unimplemented; no probe covers it.

## Not established

The memo's Not probed section records the remaining focus and cursor cases. U10 and U12 remain outside the rules.

`make conform FILTER=UIKit/TextInput` reported 52/54 public probes passing. Two transfer-order probes remain unresolved:

- `focus_control_candidate_order`
- `focus_view_candidate_order`

Both record a combined eligibility log across initial incumbent acquisition and transfer. R4 needs separate logs for
these calls to establish the order and count within each. These are probe findings, with no exemption from conformance.

`make conform FILTER=UIKit/TouchEvents` reported 213/213 public probes passing.
