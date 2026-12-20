<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/TextInput

What the area leaves out. The memo is `docs/spec/UIKit/TextInput.md`.

## Editing interaction

- The editing state of `UITextField`: `isEditing`, the delegate's begin/end/should-change/return/clear messages, the
  `.editingDidBegin`, `.editingChanged`, `.editingDidEnd` and `.editingDidEndOnExit` control events, and
  `UITextField.textDidBeginEditingNotification` and its siblings. The delegate is consulted for acquisition eligibility.
- Focus by tapping a field (memo D12, U12): the target delivers no touch to a field's control tracking.
- `attributedText`, `placeholder`, `font`, `textColor`, `textAlignment`, `clearButtonMode`, `clearsOnBeginEditing` and the
  overlay views are not declared.

## Selection

- `UITextInput`, `UITextPosition`, `UITextRange`, `selectedTextRange`, marked text and the cursor. `insertText(_:)` and
  `deleteBackward()` act on a field without a settable selection; the insertion position follows memo U7.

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

The memo's Not probed section records remaining focus and cursor edge cases. The public `focus_field_eligibility` probe requires `UIControl.isEnabled`, which has no API inventory entry or member compile probe yet. Disabled-field eligibility awaits those declarations.

## Public probe build configuration

`make conform FILTER=UIKit/TextInput` reported 0/16 PASS (16 FAIL), all with `no such module 'UIKit'`. The same built target passed 213/213 TouchEvents probes. The new area's judge must provide UIKit before these probes can verify its implementation:

- `compile_field_initializer`, `compile_responder_overrides`
- `focus_across_windows`, `focus_after_refusing_removal`, `focus_field_eligibility`, `focus_hidden_view`, `focus_move_between_windows`, `focus_non_view_responder`, `focus_removal_callback_order`, `focus_repeat_queries`, `focus_transfer_queries`, `focus_window_visibility`
- `key_input_cluster_deletion`, `key_input_focused_field`, `key_input_insertion_position`, `key_input_line_breaks`
