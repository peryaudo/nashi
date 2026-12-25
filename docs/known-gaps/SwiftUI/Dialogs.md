<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Dialogs

The behavior this area covers is in [the memo](../../spec/SwiftUI/Dialogs.md). The list below is not covered. A name marked "declared" has a declaration on the target that traps when used.
Every other name has no declaration on the target. Pages read 2026-12-25 under https://developer.apple.com/documentation/swiftui; the topic lists of S/modal-presentations and
S/view-presentation name these.

## Beside the item's goal

- `alert(isPresented:error:actions:)` and `alert(isPresented:error:actions:message:)`: declared. The title comes from a `LocalizedError`.
- `alert(error:actions:)` and `alert(error:actions:message:)` with a binding to an error.
- The forms with `item:`: `alert(_:item:actions:)`, `alert(_:item:actions:message:)`, `confirmationDialog(_:item:titleVisibility:actions:)` and its form with `message:`. Their pages list iOS 15.0;
  whether the SDK of Xcode 26.3 has them is not checked.
- The deprecated `alert(isPresented:content:)`, `alert(item:content:)`, `Alert`, `Alert.Button`, `actionSheet(isPresented:content:)`, `actionSheet(item:content:)` and `ActionSheet`.
- `dismissalConfirmationDialog(_:shouldPresent:actions:)` and its form with `message:`.
- `dialogIcon(_:)`, `dialogSeverity(_:)`, `DialogSeverity`, both forms of `dialogSuppressionToggle` and `dialogPreventsAppTermination(_:)`, on views and scenes, and `AlertScene`.
- `keyboardShortcut(_:)` and `KeyboardShortcut`, which would choose the default button.

## Not matched

- The glass material of the plates and buttons, and the pixels behind it (ADR-0301).
- A confirmation dialog as a popover in a regular width.

- Markdown in a message, a button's title or a title resource: the marks show. It waits for the Markdown parser of `Text`, which the item SwiftUI/TextContents brings.
- An alert over a UIKit controller that is presented by the hosting controller traps.
- In a dialog, `modifier(_:)` with a modifier of the app's, `onChange(of:initial:_:)` with `initial: true`, `accessibilityAddTraits`, `accessibilityRemoveTraits`, `accessibilityHidden` and
  `accessibilityElement(children:)` trap.
- An accessibility identifier or hint on a part of a dialog is held by no view, as in the rest of the target.

## Public probes left failing

Markdown, waiting for SwiftUI/TextContents:

- `markdown_in_messages`, `markdown_in_button_titles`, `markdown_in_resources`: the oracle records the text without its marks, the target with them.

System-font widths (the target has another font, [Text gaps](Text.md)):

- `frames_dialog_anchor`, `trailing`: the dialog stands beside a text at the screen's trailing edge, so its x follows that text's width: 94 on iOS, 95 on the target.

Single pixels (PROMPT.md §7.6):

- `drawn_dimming`: one point of the dialog's shadow differs by 0.035 of a component.
- `drawn_around_plate`: points in the shadow and on the glyphs of the texts differ, the largest (a glyph's pixel) by 0.78 of a component.

## Not observed

The memo's "Not probed" list holds the open points. The oracle records no accessibility element of an open alert or dialog, so the probes read its texts from the labels of the view tree. Q4,
whether a change of the binding is in the tree in the same step as the write, has no probe: the one that asked did not record the same in three runs.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/DialogContent.swift`:115: What an accessibility client reads as the label and value of an alert button that has `accessibilityLabel` or `accessibilityValue` written on it: open, not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/DialogPresentation.swift`:60: Whether a tap on an alert button runs the action closure of the evaluation that opened the alert or of the latest one, when the closure captures a value computed in `body`: open, not verified against the oracle.
