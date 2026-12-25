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

## Not observed

The memo's "Unspecified" list holds the open points. The oracle records no accessibility element of an open alert or dialog, so the probes read its texts from the labels of the view tree. These answers have no probe:

- Q4, whether a change of the binding is in the tree in the same step as the write: the probe that asked did not record the same in three runs.
- Q12, the default button chosen by `keyboardShortcut(.defaultAction)`: the member is not declared, so no probe names it.
- Q27, a tap on the dimming area: no public call delivers a touch.
