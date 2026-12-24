<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/KeyboardNotifications

The area covers the eleven constants of [the memo](../../spec/UIKit/KeyboardNotifications.md) and declares, without behavior, the
public types of text entry.

The target build completed with zero errors and warnings, and `make conform FILTER=UIKit/KeyboardNotifications`
reported 190/190 PASS, including the compile probes of the declarations. No public probe in this area remains failing.

## Left to `UIKit/TextInput`

- Apart from the four show and hide notifications of SwiftUI's text fields
  ([SwiftUI/TextFields](../../spec/SwiftUI/TextFields.md)), the target posts none of the six notifications: its keyboard is only drawn in the picture of the screen
  ([KeyboardLook](KeyboardLook.md)), so an observer is called only for what the app posts itself. Open with it: which of the six are posted when a text input gains and loses focus, their order, their
  object, and the frames, duration, curve and locality in their user info.

## Declared and unimplemented

Every body ends in `nashiUnimplemented`. They have compile probes and no value probe; their behavior is open with `UIKit/TextInput`.

- `UITextView`: neither initializer works, so no instance can be made and no subclass can be used. `UIControl` is made by `init(frame:)` since
  [FormControls](../SwiftUI/FormControls.md), and `UITextField`, which declares no initializer, inherits it; `init(coder:)` traps in both.
  `text`, `delegate` of the field, `hasText`, `insertText(_:)` and `deleteBackward()` trap.
- `UIKeyboardType`, `UIKeyboardAppearance`, `UIReturnKeyType`, `UITextAutocapitalizationType`, `UITextAutocorrectionType`,
  `UITextSpellCheckingType`, `UITextInlinePredictionType`, `UITextSmartQuotesType`, `UITextSmartDashesType`, `UITextSmartInsertDeleteType`,
  `UIWritingToolsBehavior`, `UITextMathExpressionCompletionType` and `UITextField.DidEndEditingReason`: the cases exist; `init(rawValue:)`,
  `rawValue`, `UIKeyboardType.alphabet` and `UIKeyboardAppearance.alert` trap, since no page gives the numbers.
- `UITextInputTraits`: a class can adopt it; the trait properties remain unimplemented. `UIKeyInput` and the field delegate’s acquisition eligibility are implemented by [TextInput](TextInput.md).

## Not declared

- Members whose types the target lacks. Of `UITextInputTraits`: `textContentType`, `passwordRules`, `conversationContext`,
  `allowedWritingToolsResultOptions`. Of `UITextFieldDelegate`: the two methods about the edit menu's appearance, the two that supply a
  menu, and `textField(_:insertInputSuggestion:)`. Of `UITextView`: `delegate` and `init(frame:textContainer:)`, among others.
- `UITextInputTraits.grammarCheckingType`, with its enumeration, is from iOS 27.0, after the oracle's 26.2.
- The traits as members of the two classes: `UITextField` and `UITextView` adopt the protocol, whose properties are optional, and declare
  none of them, so setting such a trait on a field does not build. `UITextField` alone declares `keyboardType`, `returnKeyType` and
  `autocapitalizationType` ([SwiftUI/TextFields](../../spec/SwiftUI/TextFields.md)).
- The remaining members of `UIControl`, `UITextField` and `UITextView`, and their other conformances, `UITextInput` among them.
- Focus and direct key-input behavior are covered by [TextInput](TextInput.md).

## Outside the area

- `UIKeyboardLayoutGuide`, which the page of `keyboardFrameEndUserInfoKey` recommends for following the keyboard, and
  `UIView.keyboardLayoutGuide`: see [UIView](UIView.md).
- The rest of `UIResponder`: see [TouchEvents](TouchEvents.md).
