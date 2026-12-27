<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/TextInput

What the area leaves out. The memo is `docs/spec/UIKit/TextInput.md`.

## Editing interaction

- The editing state of `UITextField`: `isEditing`, the delegate's begin/end/should-change/return/clear messages, the
  `.editingDidBegin`, `.editingChanged`, `.editingDidEnd` and `.editingDidEndOnExit` control events, and
  `UITextField.textDidBeginEditingNotification` and its siblings. The delegate's should-begin and should-end decisions
  are consulted for acquisition and resignation respectively.
- Focus by tapping a field (memo D12, U12): the target delivers no touch to a field's control tracking.
- `attributedText`, `attributedPlaceholder`, `clearButtonMode`, `clearsOnBeginEditing` and the overlay view properties are
  declared and unimplemented.

## Selection

- The full `UITextInput` conformance, marked text, and touch selection. The field exposes the range and
  position operations used by [FieldEditingViews](../spec/UIKit/FieldEditingViews.md).
- The target places a focused secure field's insertion point using the centers of the rendered dots. The oracle's
  touch placement remains unverified. The goal's
  16 public probes are used up. A recording could settle it: in a six-character field, the UTF-16 offset of
  `selectedTextRange.start` after a tap just before and just after one dot, then the same with the leading dots clipped.

## Keyboards

- No software or hardware keyboard takes input: the picture of the screen shows a drawn one
  ([KeyboardLook](KeyboardLook.md)), and acquiring focus posts no keyboard notification
  (`docs/known-gaps/UIKit/KeyboardNotifications.md`). The `UITextInputTraits` properties stay declared and unimplemented, but for the three of `UITextField` that SwiftUI sets (SwiftUI/TextFields).
- `UITextField.inputView` and `inputAccessoryView` are declared and unimplemented.
  `reloadInputViews()`, `textInputMode`, key commands and `UIPress` delivery to the first responder are not declared.
- The text a typed key delivers to `insertText(_:)` is not observed (memo, "Not probed").

## The text field's drawing

- A `UITextField` whose `borderStyle` has a raw value other than 0 to 3 traps in its rectangles and its drawing.
- `textColor = nil` is documented to raise and traps here; it is not probed.
- `editingRect(forBounds:)`, `drawText(in:)`, `drawPlaceholder(in:)` and `borderRect(forBounds:)` are unimplemented; the
  text stays in `textRect(forBounds:)` while the field is edited.
- A long text is clipped without an ellipsis; `natural` alignment does not follow a right-to-left text or layout.
- A disabled field's text looks like an enabled one's, as do its `line` and `bezel` borders. The insertion point
  stays steadily visible while editing.
- The `line` and `bezel` borders and the vertical place of the line of text are our own look
  (ADR-0301).
- `look_border_corner_light` and `_dark`: the antialiased pixels of the rounded corner differ by up to 9/255. No
  further recording would settle how the curve is antialiased.
- `look_secure_dots_17` and `_34`: one proportion does not give all three recorded pitches (p/size from 0.604 to
  0.616). In pixels, three to a point, the `layer.render(in:)` readings of one, three and six dots are:
  - 17 points: every dot is 21 wide and high where 22 are recorded (rows 50-71, recorded 50-72), and the second to
    sixth begin a pixel late (36, 67, 98, 129, 160; recorded 35, 66, 97, 128, 159). The largest difference is 1
    pixel; the comparator fails the fourth dot's beginning, 0.333334 point off.
  - 34 points: every dot has the recorded size, a pixel lower (rows 70-112, recorded 69-111). The third to sixth
    begin early (134, 196, 259, 321; recorded 135, 198, 261, 324). The largest difference is 3 pixels, at the sixth.
  `_51` passes. The text color and the absence from `drawHierarchy` match at all three sizes. Six dots at further
  sizes could show the rule.
- Not asked, the goal's 16 probes being used up: a disabled field with a `backgroundColor` of its own (the target
  leaves that color unshaded). Open, not verified against the oracle.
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

- Review finding open, not verified against the oracle: `Sources/UIKit/UITextEntryTypes.swift`:270: `UITextField.editingRect(forBounds:)` with `borderStyle` `.none`, `.line` or `.bezel`: the target answers the same rectangle as `textRect(forBounds:)`.
