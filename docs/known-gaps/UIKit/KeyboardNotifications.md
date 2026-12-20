<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/KeyboardNotifications

The area covers the eleven constants of [the memo](../../spec/UIKit/KeyboardNotifications.md). Until they are implemented and
their probes pass, reading one on the target stops the process.

## Left to `UIKit/TextInput`

- The target posts none of the six notifications: it has no keyboard that would appear, so an observer is called only for what the
  app posts itself. Open with it: which of the six are posted when a text input gains and loses focus, their order, their
  object, and the frames, duration, curve and locality in their user info.

## Outside the area

- `UIKeyboardLayoutGuide`, which the page of `keyboardFrameEndUserInfoKey` recommends for following the keyboard, and
  `UIView.keyboardLayoutGuide`: see [UIView](UIView.md).
- The rest of `UIResponder`: see [TouchEvents](TouchEvents.md).
