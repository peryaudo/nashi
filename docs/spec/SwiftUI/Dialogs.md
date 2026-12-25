<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Dialogs

Spec memo for `alert` and `confirmationDialog` on iPhone: a view asks the system to show a title, an optional message and a set of buttons (an alert also a text field) over the screen,
either while a Boolean binding is true or, with `presenting:`, while it is true and a value is there. The parts left out are in [the gaps file](../../known-gaps/SwiftUI/Dialogs.md).
Evaluation and identity are in [ViewCore](ViewCore.md) and [Updates](Updates.md), button roles in [Buttons](Buttons.md), a text field's binding in [TextFields](TextFields.md), and the other modal
presentations in [Sheet](Sheet.md) and [Covers](Covers.md).

No oracle answer is recorded for this area yet. Everything below is either documented (with its page) or listed under "Unspecified" as not probed.

## Scope

What must match: the tree while an alert or dialog is open, the texts and buttons in it and their order, what a button does when it is activated, the writes to the binding, the text a field
writes, and closing. The look has only to be plausible ([ADR-0301](../../../DECISIONS.md)): the open alert or dialog has a soft shadow where iOS has one and no glass material, and single pixels
are bounded by PROMPT.md §7.6, "Single pixels in a line of an app". Each part drawn, texts included, is in the picture of a session at its place. At most 50 public probes, apart from those the
rule of PROMPT.md §7.4 (ADR-0355) adds.

## Sources

Fetched 2026-12-25, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/...`. S stands for `https://developer.apple.com/documentation/swiftui`, and H for
`https://developer.apple.com/design/human-interface-guidelines`. A tag such as [alert] stands for the page and its overloads (the overload URLs are in `api-docs/SwiftUI.json`).

| Tag | Page |
|---|---|
| [modal] | S/modal-presentations, S/view-presentation |
| [alert] | S/view/alert(_:ispresented:actions:) and S/view/alert(_:ispresented:actions:message:) |
| [alert-data] | S/view/alert(_:ispresented:presenting:actions:) and the form with `message:` |
| [dialog] | S/view/confirmationdialog(_:ispresented:titlevisibility:actions:) and the form with `message:` |
| [dialog-data] | S/view/confirmationdialog(_:ispresented:titlevisibility:presenting:actions:) and the form with `message:` |
| [error] | S/view/alert(ispresented:error:actions:) and the form with `message:` |
| [role] | S/buttonrole |
| [visibility] | S/visibility |
| [hig-alert] | H/alerts |
| [hig-sheet] | H/action-sheets |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2): they write `ContentBuilder` where the oracle's SDK has `ViewBuilder`. The declarations on the target keep `@ViewBuilder`.

## The forms

Both modifiers take the title as `LocalizedStringKey`, `Text`, a `StringProtocol` value or `LocalizedStringResource`, each with or without `message:`, and each with or without `presenting:`. That
is 16 forms of `alert` and 16 of `confirmationDialog` [alert] [alert-data] [dialog] [dialog-data]. The key, `Text` and string forms are listed from iOS 15.0, the resource forms from iOS 16.0.
`titleVisibility` is a `Visibility` (`automatic`, `visible`, `hidden`) with the default `automatic` [dialog] [visibility]. The builder closures are not `@escaping` in the declarations.

## Documented behavior

Presentation and closing:

- D1. The app presents nothing itself. SwiftUI watches the condition and presents when it changes; because it holds a binding, it can write it back on dismissal [modal].
- D2. An alert shows while `isPresented` is true. Activating any of its actions makes the system set the value to false and dismiss [alert].
- D3. All actions of an alert or dialog dismiss it after the action runs [alert] [dialog]. A cancel button does not have to dismiss anything in its own action [dialog].
- D4. With `presenting:`, the alert or dialog appears only when `isPresented` is true and the value is not `nil`. The actions and the message are built from the value. The value should not
  change while presented; later changes are ignored [alert-data] [dialog-data].

Buttons:

- D5. The system may reorder buttons by role and prominence [alert] [dialog]. The page gives no order.
- D6. The default button is more prominent; a `keyboardShortcut` of `defaultAction` chooses it [alert] [dialog].
- D7. An alert without actions gets a standard "OK" action. It gets no cancel action by default; a button with role `cancel` gives one [alert].
- D8. A confirmation dialog has a standard dismiss action by default, and a button with role `cancel` takes its place [dialog].
- D9. In a regular size class, iOS shows a confirmation dialog as a popover that is dismissed by a tap outside, without the standard dismiss action [dialog]. The oracle's iPhone in portrait
  has a compact width, so this is outside the scope.
- D10. A `destructive` role says that the button destroys data [role].
- D11. Only controls whose label is `Text` are supported; content of another kind is left out [alert] [dialog].
- D12. The message of an alert supports unstyled text only [alert].

Error form (declared as a trap, see the gaps file): the title comes from the error's `errorDescription` [error].

## Design guidance, not behavior

[hig-alert] and [hig-sheet] tell app authors what to do. They do not state what the framework does, so nothing here is taken as a rule without a golden. They say: an alert has a title,
optional informative text and up to three buttons, and on iOS can hold a text field, a secure one too; the likeliest button is on the trailing side of a row or at the top of a stack, a cancel
button on the leading side or at the bottom; on an action sheet destructive buttons are at the top and cancel at the bottom; a SwiftUI confirmation dialog includes a cancel button by default.

## What a probe can do

A probe can set the binding and the value from code and read the tree, so presentation and closing by code can be recorded at every step. No touch can be delivered
([TouchEvents](../../spec/UIKit/TouchEvents.md)). Whether `accessibilityActivate()` on a button's element runs the action of an alert is not known: an attempt on a tab bar found no element
([TabView](TabView.md)). A field's text might be set through the public text input methods of the `UITextField` found in the window; not tried. Where neither works, the behavior of a tap is held by
a session test of the target.

## Unspecified: confirm with a probe

Each entry names the answers that a probe has to tell apart. None has a golden.

Tree and presentation:

- Q1. Where an open alert, and an open dialog, stand in the window's tree: a second subtree beside the presenter's (as for the sheet) or a child of it; which public classes and frames it has; whether
  there is a dimming view and its color; and which of the texts and buttons appear as views, layers or accessibility elements. Whether the presenter's frames or accessibility elements change.
- Q2. Frames of the alert's plate, title, message, field and buttons for short and long texts: width fixed or following the content; button row side by side for two buttons and stacked otherwise, or
  decided by the length of the titles; where long texts wrap and whether the plate scrolls.
- Q3. The form of a confirmation dialog on the oracle's iPhone under iOS 26: a sheet at the bottom edge, a popover or plate anchored at the view that carries the modifier, or a centered plate;
  and whether the anchoring view's place changes the frames (two places of the modified view).
- Q4. Whether the change to the presented state is in the tree in the same step as the write or only after a run-loop turn, and the same for closing; `onAppear`/`onDisappear` of the presenter and
  any content (none expected to be called, not confirmed).
- Q5. When the `actions` and `message` closures and the presenter's `body` run: while not presented (never or on every evaluation), on presentation, and after a change of state the closures read
  while open (content updates or stays). The counts.
- Q6. Two presentation modifiers true at the same time (two alerts on one view or on parent and child, an alert with a dialog, an alert over a sheet or inside sheet content): which shows, what
  happens to the other binding (kept or written false), and whether the second shows after the first closes.
- Q7. Presented from the start (the binding true at mount): whether it shows and in which step.

Buttons and order:

- Q8. The order of buttons for each mix of roles: none, `cancel`, `destructive`, with two, three and more buttons, and for each declaration order (cancel first or last). Whether the order is the
  declaration order, or cancel moves to an end, or destructive moves; whether alerts and dialogs differ; the layout direction of a side-by-side pair.
- Q9. Two buttons with role `cancel`: both shown, one only, or a trap.
- Q10. The added buttons: the title of the standard "OK" of an alert with no actions, and whether a button list with only a destructive or only plain buttons gets a "Cancel" added in an alert (D7 says
  not) or in a dialog (D8 says so), and whether it is visible on the oracle's device or only dismissal by a tap outside (D9 style).
- Q11. An empty `actions` closure in a confirmation dialog: only the dismiss action, or nothing at all.
- Q12. Which button is prominent or bold: the cancel one, the first, the one with `defaultAction`, none; the text colors of default, cancel and destructive buttons, enabled and `.disabled(true)`.

Contents (D11, D12):

- Q13. A label that is not a single `Text` (`Label`, `Image` with text, a custom view): the button shown with its text only, left out whole, or shown; a non-button view among the actions (a `Text`,
  a `Toggle`): left out or shown; `Group`, `ForEach`, `if` around buttons: flattened.
- Q14. A message of styled `Text` (bold, color, font), of several `Text` views, and an empty one: the style dropped, the texts joined or only the first taken, no message row.
- Q15. A title that is empty, or a `Text` with modifiers: no title row or an empty one; the style kept or dropped.
- Q16. A title or message given as a string key with format arguments or Markdown: how it is shown.

Confirmation dialog title:

- Q17. For `automatic`, `visible` and `hidden` on the oracle's iPhone: whether the title shows, with and without a message; whether `hidden` hides the message too.

`presenting:`:

- Q18. `isPresented` true with a `nil` value: nothing shown, and the binding kept true or written false; whether it appears when the value arrives later.
- Q19. The value changed or set to `nil` while open: content stays, updates, or the alert closes (D4 says later changes are ignored).
- Q20. Which value the closures of a second presentation get.

Text fields:

- Q21. `TextField` and `SecureField` among the actions of an alert: the frame and place (above the buttons), the prompt as placeholder, one and two fields, the order when written after the buttons;
  whether a text field in a confirmation dialog is left out.
- Q22. Writes to the field's binding: on every change of the text, or on commit or on a button; the value shown when the binding already holds text; whether the field keeps the focus and shows a keyboard.
- Q23. A button disabled by the field's text (`.disabled(name.isEmpty)`): whether it updates while the alert is open.

Actions:

- Q24. On activation of a button: the order of the action's call, the write of `false` to the binding and the removal from the tree; the number of writes; and what `isPresented` reads inside the action.
  With `presenting:`, whether the value is still the presented one inside the action.
- Q25. An action that sets `isPresented` to true again, or presents another alert: the new one shows or the dismissal wins.
- Q26. Closing by code (`false` written while open): no action called, and no extra write by SwiftUI.
- Q27. Whether a tap on the dimming area closes an alert or a dialog on the oracle's device, and what it writes.

Look (read from the simulator's picture, not by probes of single pixels):

- Q28. Whether the open alert and dialog have a soft shadow on iOS, the color of the dimming, the corner radius of the plate and the plates of the buttons.
