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

- Markdown in a message, a button's title or a title resource: the marks show. It waits for styled Markdown runs in `Text` ([Text gaps](Text.md)).
- Alerts and dialogs taller than the screen do not scroll.
- An alert over a UIKit controller that is presented by the hosting controller traps.

## Public probes left failing

System-font widths (the target has another font, [Text gaps](Text.md)): button labels are centered, so their widths and x differ, by up to 4.4 points in width; centers agree within 1.2
points (`frames_dialog_anchor`; else within 0.2), and every y and height agrees. Only a probe that judges widths with the `SystemFont/` tolerance can pass these:

- `actions_from_containers`, `added_buttons_dialog`, `alert_tree_snapshot`, `button_label_kinds`, `contents_in_alerts_again`, `contents_in_dialogs_again`, `dialog_tree_snapshot`,
  `empty_dialog_actions`, `field_layout`, `frames_again`, `frames_alert_long_buttons`, `frames_alert_long_texts`, `frames_alert_many_buttons`, `frames_alert_short`,
  `frames_dialog_anchor`, `frames_dialog_long_texts`, `message_forms`, `order_again`, `order_alert_many`, `order_alert_pairs`, `order_alert_three`, `order_dialog`, `title_forms`,
  `title_visibility`, `title_visibility_again`, `two_cancel_alert`, `views_that_are_not_buttons`.

Markdown:

- `title_interpolation_and_markdown`: the oracle records "Strong and leaning", "Yes" and "Resource title"; the target shows the marks.
- `message_and_title_forms_again`: "See notes 8" against "See [notes](https://example.com) 8", and the widths above.

Single pixels (PROMPT.md §7.6):

- `drawn_dimming`: one point of the dialog's shadow differs by 0.035 of a component.
- `drawn_around_plate`: points in the shadow and on the glyphs of the texts differ, the largest (a glyph's pixel) by 0.78 of a component.

One input, no rule found yet:

- `alert_and_dialog_one_view`, `dialogInTurn.shutOne`: a dialog is open, an alert attached outside it is asked for, and the dialog's binding is written `false`. The oracle records `false` written
  twice to both bindings and the alert shown; the target writes only the dialog's and shows nothing, as in the other two orders. A recording of the same two on a parent and a child view, and of two
  dialogs, could settle it.

## Not observed

The memo's "Not probed" list holds the open points. The oracle records no accessibility element of an open alert or dialog, so the probes read its texts from the labels of the view tree. Also
without a probe: Q4, whether a change of the binding is in the tree in the same step as the write (the probe that asked did not record the same in three runs); `two_on_parent_and_child` is
quarantined for the same reason.

The texts of an open alert or dialog are in the system font, whose widths the target's substitute does not match. The probes record each label's center and height and not its width, so the widths of the texts and of the views only as wide as them are not judged.
