<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/TextInput

What the area leaves out. The memo is `docs/spec/UIKit/TextInput.md`.

## Editing interaction

- The editing state of `UITextField`: `isEditing`, the delegate's begin/end/should-change/return/clear messages, the
  `.editingDidBegin`, `.editingChanged`, `.editingDidEnd` and `.editingDidEndOnExit` control events, and
  `UITextField.textDidBeginEditingNotification` and its siblings. The delegate's should-begin and should-end decisions
  are consulted for acquisition and resignation respectively.
- Focus by tapping a field (memo D12, U12): the target delivers no touch to a field's control tracking.
- `attributedText`, `attributedPlaceholder`, `clearButtonMode`, `clearsOnBeginEditing` and the overlay views are not
  declared.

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

- `textRect(forBounds:)` and `placeholderRect(forBounds:)` are unimplemented for `line`, `bezel` and `roundedRect`, so a
  field with a border traps when it draws a text, a placeholder or the insertion point. Without a border they are the
  bounds, which is not verified against the oracle.
- The `textfield_*` probes of this area (memo, "Drawing") have no golden yet: the rectangles, the default appearance, the
  font after `nil` and the placeholder's color are open, not verified against the oracle. Those that read a bordered
  field's rectangles, or `BorderStyle.rawValue`, stop at `nashiUnimplemented` on the target until they are implemented.
- `textColor = nil` is documented to raise and traps here; it is not probed.
- `editingRect(forBounds:)`, `drawText(in:)`, `drawPlaceholder(in:)` and `borderRect(forBounds:)` are not declared; the
  text stays in `textRect(forBounds:)` while the field is edited.
- A long text is clipped without an ellipsis; `natural` alignment does not follow a right-to-left text or layout.
- A disabled field looks like an enabled one. The insertion point does not blink, and there is no selection.
- The borders, the insertion point and the vertical place of the line are our own look (ADR-0301).
- The field of SwiftUI's search bar draws nothing itself; SwiftUI shows its text.

## `UITextView`

- Declared with `UIKeyInput` (KeyboardNotifications) and unimplemented; no probe covers it.

## Not verified against the oracle

The goldens record the eligibility passes that follow a successful acquisition by a key-input view only in the setups
that memo R4 cites. Outside those setups the target does the fewest reads the recorded goldens allow. It is not
verified against the oracle, and nobody may count it as matching:

- Memo O1. When focus moves to a non-control view that adopts `UIKeyInput`, the order of eligibility reads against the
  incumbent's resignation, counted apart from the reads of the first acquisition. The order is recorded only for a
  key-input incumbent among sibling views of one container. A field or plain incumbent is open, and so is an incumbent
  in another container.
- Memo O2. The eligibility reads of hidden and ineligible key-input views under a visible plain parent. They are
  recorded only for childless views and a plain parent that is visible and opaque. Open: whether the walk descends
  below a hidden or ineligible key-input view; a transparent parent, or one under a hidden grandparent; a view that
  changes during the passes; and, under a key-input parent, whether such children are filtered out or the walk stops
  at the parent.

A review finding that would need a new probe is listed here as open.

## Not established

The memo's Not probed section records the remaining focus and cursor cases. U10 and U12 remain outside the rules.
In particular, reentrant eligibility and resignation callbacks that acquire or resign another responder remain open.
The target preserves an acquisition already completed by such a callback without repeating its cursor placement or
eligibility passes.
