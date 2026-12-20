<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/TextInput

Spec memo for first-responder focus on `UIResponder` and for direct text entry through `UIKeyInput` on `UITextField`,
as far as the `focus_*`, `key_input_*` and `application_send_nil_target_focused` probes of `UIKit/TouchEvents` and typing
into a focused field need it. "Documented behavior" summarizes the cited pages in my own words. "Oracle answers" states
only what a cited public golden under `conformance/goldens/UIKit/TouchEvents/` records. What neither settles is listed
under "Unspecified" or "Not probed" with the inputs that would settle it. Left-out parts are in
`docs/known-gaps/UIKit/TextInput.md`.

## Sources

Read 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/uikit/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`.

| Tag | Page |
|---|---|
| [become] | U/uiresponder/becomefirstresponder() |
| [resign] | U/uiresponder/resignfirstresponder() |
| [canBecome] | U/uiresponder/canbecomefirstresponder |
| [canResign] | U/uiresponder/canresignfirstresponder |
| [isFirst] | U/uiresponder/isfirstresponder |
| [keyInput] | U/uikeyinput |
| [hasText] | U/uikeyinput/hastext |
| [insert] | U/uikeyinput/inserttext(_:) |
| [delete] | U/uikeyinput/deletebackward() |
| [field] | U/uitextfield |
| [text] | U/uitextfield/text |

The responder chain and nil-target actions are in `docs/spec/UIKit/TouchEvents.md` ([chain] there); the declarations of
`UIKeyInput`, `UITextInputTraits`, `UITextField` and its delegate come from `docs/spec/UIKit/KeyboardNotifications.md`.

## Declarations

Added to `UIResponder` (all `open`, entries in `api-docs/UIKit.json` with area `UIKit/UIResponder`, availability iOS 2.0,
iPadOS 2.0, Mac Catalyst 13.1, visionOS 1.0, read from the five pages):

| Member | Shape | Compile probe |
|---|---|---|
| `canBecomeFirstResponder` | read-only `Bool` | `UIKit/TouchEvents/compile_UIResponder_canBecomeFirstResponder` |
| `canResignFirstResponder` | read-only `Bool` | `UIKit/TouchEvents/compile_UIResponder_canResignFirstResponder` |
| `isFirstResponder` | read-only `Bool` | `UIKit/TouchEvents/compile_UIResponder_isFirstResponder` |
| `becomeFirstResponder()` | method returning `Bool` | `UIKit/TouchEvents/compile_UIResponder_becomeFirstResponder` |
| `resignFirstResponder()` | method returning `Bool` | `UIKit/TouchEvents/compile_UIResponder_resignFirstResponder` |

The probes override the three properties and `resignFirstResponder()` in app subclasses of `UIView`, so all five must stay
`open`. Already declared and unimplemented (KeyboardNotifications): `UIKeyInput` with `hasText`, `insertText(_:)`,
`deleteBackward()`; `UITextField : UIControl, UIKeyInput` with `text`, `hasText`, `insertText(_:)`, `deleteBackward()`.
`UITextField(frame:)` is `UIControl.init(frame:)` inherited; every `key_input_*` and `focus_text_field` probe constructs the
field that way, so that initializer must work for them. The `UIKeyInput` pages give the platforms but no version, so their
entries keep an empty availability.

`UIControl.isEnabled` is also needed for U11. The public oracle golden
`conformance/goldens/UIKit/TextInput/focus_field_eligibility.json` confirms the field accepts assignment of a
Boolean and distinguishes disabled from enabled eligibility. The inventory lists the inherited read-write Boolean
property ([isEnabled](https://developer.apple.com/documentation/uikit/uicontrol/isenabled)) with availability left
empty pending documentation confirmation. The member compile probe checks both accessors on `UIControl` itself.
`control_enabled_default` records true on a fresh `UIControl(frame:)`. `control_enabled_assignment` records false after assigning false and true after assigning true. `compile_UIControl_isEnabled` records successful compilation.

## Documented behavior

- D1 [become]. The call asks the system to make the receiver its window's first responder and answers whether it now is.
  It is a request: the current first responder is first asked to give up the role and may refuse. Only after it gives way
  is the receiver's `canBecomeFirstResponder` consulted. A responder that succeeds gets the events aimed at the first
  responder, and the system tries to show its input view. Overrides must call `super`.
- D2 [become]. Call it only on views in the active hierarchy, that is with a non-nil `window`. Since iOS 13 the root of
  the responder chain is the window scene's key window. For a text field, a text view or any `UIKeyInput` view the software
  keyboard appears only when its window is key; with a hardware keyboard, only the key window's first responder gets keys.
- D3 [canBecome]. `false` unless a subclass overrides it. Asking it of a view outside the active hierarchy has an undefined
  result (see O3 and O11 for what the oracle answered).
- D4 [canResign]. `true` unless overridden; a responder may return `false` to keep the role (the page's example: a field
  with invalid content).
- D5 [resign]. Tells the receiver it is asked to give up the role. The page says the base implementation answers `true`
  and gives the role up; an override may answer `false` to keep it and must call `super`. O2 and O5 disagree for a
  receiver that is not first responder; the oracle wins.
- D6 [isFirst]. Whether the receiver is the first responder; some events, motion among them, go there first.
- D7 [keyInput]. A `UIResponder` subclass adopts `UIKeyInput` for simple text entry; while such an object is first
  responder the system keyboard shows, with only part of the keyboards and languages available.
- D8 [hasText]. Whether the backing store holds any text.
- D9 [insert]. Adds the given text to the backing store at the cursor's index and redisplays.
- D10 [delete]. Removes the character before the cursor from the backing store and redisplays.
- D11 [text]. The field's string; `nil` is its documented default. Setting it also replaces `attributedText` with the
  same characters styled from the field's font, colour and style properties. O13 records that the getter answers `""`,
  not `nil`, on a fresh field and after `nil` is assigned; the oracle wins.
- D12 [field]. A field becomes first responder by itself when tapped, or by `becomeFirstResponder()`; becoming first
  responder shows the keyboard and enters the editing state with delegate messages, resigning leaves it. Tapping a control
  without keyboard input dismisses the keyboard. None of this is probed (see the gaps file).

## Oracle answers

The probe views are app subclasses of `UIView` adopting `UIKeyInput` whose `canBecomeFirstResponder` and
`canResignFirstResponder` are set per probe, placed in a fresh window made key and visible. Each golden is
`conformance/goldens/UIKit/TouchEvents/<probe>.json`.

- O1 `focus_acquisition`. Before: eligible, not focused, `canResignFirstResponder` true. `becomeFirstResponder()` answers
  true; the view is focused and a second view in the window is not. A repeated call on the focused view answers true and
  it stays focused.
- O2 `focus_default_responder`. A plain view, unfocused: `canBecomeFirstResponder` false, `canResignFirstResponder` true,
  `becomeFirstResponder()` false, `isFirstResponder` false, `resignFirstResponder()` **false**.
- O3 `focus_detached`. A willing view not in a window: `canBecomeFirstResponder` true (its override), acquisition false,
  not focused.
- O4 `focus_refusal`. A view whose `canBecomeFirstResponder` is false: acquisition false, neither view focused.
- O5 `focus_resignation`. Acquire true, resign true, then unfocused; a second `resignFirstResponder()` answers false.
- O6 `focus_resignation_refused`. A focused view whose `canResignFirstResponder` is false: `resignFirstResponder()`
  answers false and the view stays focused. So the base `resignFirstResponder()` consults `canResignFirstResponder`.
- O7 `focus_transfer`. A focused view, then a second willing view acquires: true; the first loses focus, the second has it.
- O8 `focus_transfer_blocked`. The incumbent refuses resignation: the candidate's acquisition answers false; the incumbent
  stays focused and the candidate is not.
- O9 `focus_transfer_candidate_refuses`. The candidate's `canBecomeFirstResponder` is false: false; the incumbent keeps
  focus. With D1's order the incumbent would have resigned before the candidate is asked; the golden shows it keeps focus.
- O10 `focus_remove_from_window`, `focus_remove_ancestor`. A focused view whose `canResignFirstResponder` and
  `resignFirstResponder()` count their calls, removed from its superview (or its superview removed from the controller's
  view). Willing: after removal the view has no window and is unfocused, with exactly one `canResignFirstResponder` query
  and one `resignFirstResponder()` call; after it is added back it is in the same window, still unfocused, with no further
  query or call. Refusing: after removal it has no window and **is still focused**, with two queries and two calls; after
  reattachment it is still focused with no further query or call. Both probes give the same values.
- O11 `focus_text_field`. A `UITextField(frame:)` with no window: eligible, not focused. In a shown key window: eligible,
  unfocused, `becomeFirstResponder()` true, focused, `canResignFirstResponder` true, `resignFirstResponder()` true,
  unfocused. After `removeFromSuperview()`: eligible, not focused.
- O12 `application_send_nil_target_focused`. With a focused view, a nil-target `sendAction` of a selector the focused view
  implements answers true and reaches it once, not the sender's branch; a selector only the sender's parent implements
  answers false with no call; the view stays focused through both (TouchEvents memo, Q11).
- O13 `key_input_nil_text`. A detached field: `text` is `""` and `hasText` false at first; after `"previous"` then `nil`
  is assigned, `""` and false; after `insertText("")`, `""` and false; after `nil` and `deleteBackward()`, `""` and false;
  after `nil` and `insertText("é")`, `"é"` and true.
- O14 `key_input_insert`. A detached field with `text = ""`: `hasText` false; after `insertText("café")`, text `"café"`,
  `hasText` true.
- O15 `key_input_empty_delete`. A detached field with `text = ""`: after `deleteBackward()` text `""`, `hasText` false;
  after `insertText("")`, `hasText` false.
- O16 `key_input_unicode_delete`. A detached field with `text = ""`: after `insertText("a👩‍💻")` text `"a👩‍💻"`; one
  `deleteBackward()` leaves `"a"` (`hasText` true), a second leaves `""` (`hasText` false). The ZWJ sequence of
  several scalars went in one deletion, as one extended grapheme cluster.

The `key_input_*` probes never put the field in a window or focus it: on the oracle, the `UIKeyInput` methods of a
`UITextField` edit `text` without focus.

## Follow-up oracle answers

The goldens in `conformance/goldens/UIKit/TextInput/` give these answers to the earlier unspecified questions.

- U1 `focus_transfer_queries`: initial acquisition and successful transfer each query the candidate five times. Candidate refusal queries it once and does not ask the incumbent. Incumbent refusal queries the candidate once, calls resignation once and queries resignation eligibility once. Successful transfer also calls resignation and queries its eligibility once each.
- U2 `focus_repeat_queries`: repeat acquisition returns true with no eligibility queries or resignation calls, even after eligibility becomes false.
- U3 `focus_removal_callback_order`: refusing removal logs resign, canResign, resign, canResign, willDetach, didDetach in order.
- U4 `focus_after_refusing_removal`: acquisition by another view succeeds, the detached incumbent loses focus without further resignation calls or eligibility queries.
- U5 `focus_across_windows`: both windows retain independent focus across key-window changes. `focus_move_between_windows`: a focused view moved to a shown second window retains focus.
- U6 `focus_window_visibility`: acquisition fails in a hidden window and succeeds in a shown non-key window. `focus_hidden_view`: a hidden view in a shown window acquires. `focus_non_view_responder`: a plain eligible responder without a window fails to acquire.
- U7 `key_input_insertion_position`: assigning `ab` to a detached field and inserting `c` gives `cab`. `key_input_focused_field`: inserting `ab` then `c` into a focused empty field gives `abc`; deleting gives `ab` and focus remains.
- U8 `key_input_cluster_deletion`: deleting the last cluster of a string beginning with `a` followed by precomposed or decomposed é, a flag, CRLF or skin-tone emoji leaves `a` with one scalar in each case.
- U9 `key_input_line_breaks`: both assignment and insertion of LF in `a\nb` give `a b`; CR alone gives one space.
- U11 `focus_field_eligibility`: a disabled field and a field whose delegate refuses beginning editing each report false eligibility and acquisition. A hidden enabled field reports true for both and becomes focused.

- U5 follow-up `focus_move_to_occupied_window`: when both windows have focus, moving the first focused view into the second window preserves the mover's focus and clears the incumbent's focus. Neither responder receives a resignation call or eligibility query.
- U7 follow-up `key_input_assigned_before_focus` and `key_input_assigned_during_focus`: in both cases the assigned text `abcd` becomes `abcdXY` after insertion, then `abcdX`, `abcd`, and `abc` after successive deletions. Focus stays acquired. Acquisition and focused assignment place the insertion position at the end.
- U11 follow-up `focus_field_delegate_queries`: direct eligibility, successful acquisition and refused acquisition each consult the begin-editing delegate once. Repeated acquisition returns true without calling it. The five eligibility queries seen for the custom input view in U1 therefore do not imply five delegate calls for a text field.

## Unspecified

- Follow-up to U11: the delegate call counts do not establish how many times a field's overridable eligibility
  getter is queried. `focus_field_override_queries` counts calls to a `UITextField` subclass override that returns
  `super.canBecomeFirstResponder`, separately from its delegate's calls, for a direct eligibility query and
  successful, repeated and refused acquisition. The probe also records the acquisition results and focus flags.
  Its oracle answer is pending.
- U10: editing events, notifications and change delegate calls during insertion and deletion. Count each for a focused and detached field. Editing interaction remains in the gaps file.
- U12: automatic focus on a real tap and its callback phase requires injected oracle touch delivery.

## Not probed

- Disabling a focused field, or changing the enabled state of a control during a touch. Record focus, resignation calls and control events. The target stores the enabled state and consults it during field acquisition.

- A candidate whose eligibility changes during acquisition, or overrides that acquire or resign another responder reentrantly. Record callback order, results and both responders' flags. The target checks eligibility on every query for custom responders and checks window ownership before installing focus. Query counts for a field subclass overriding eligibility remain unobserved.
- Inserting strings that join grapheme clusters at the insertion boundary. Record the resulting strings and cursor-relative edits. The target tracks the insertion position in grapheme clusters.
- Assignment and insertion of other Unicode newline characters and CRLF as text. Record scalar values; the target replaces each newline cluster with a space.

- Typing through the system keyboard or a hardware keyboard into a focused field; the own-source scenario of
  `harness/tests/minimal_scenario.py` (TouchEvents memo) is the only route, through XCUITest. It would settle which text
  reaches `insertText(_:)` per typed key (whole string or per character) by logging each call's argument.
- `attributedText` after `text` is set (D11), and the field's display of the text.
- `inputView`, `inputAccessoryView`, `reloadInputViews()`, and the keyboard showing on acquisition (D1, D2).

## Probe coverage

The existing member and type compile probes in TouchEvents and KeyboardNotifications remain the compile probes
referenced by `api-docs/UIKit.json`. TextInput additionally checks subclass override signatures for the five responder
members and construction of a field with the inherited frame initializer.

Public TextInput probes exercise U1–U9 and U11: transfer and repeat query counts, removal callback order, acquisition
after refusing removal, key-window changes and movement between windows, acquisition in hidden or non-key windows,
hidden views and non-view responders, insertion position, grapheme deletion, line breaks and field eligibility.
Direct key input into a focused field also records the resulting text and whether focus survives editing.
The existing TouchEvents probes cover ordinary acquisition, resignation, refusal, transfer and removal and direct
key input on detached fields. U10 is outside the editing interaction scope of this item. U12 requires injected touch
delivery and remains in the gaps file. The follow-up goldens record the answers above. The target judge reported 23/23 PASS for TextInput and 213/213 PASS for TouchEvents.

## Holdout coverage

The protected sources under `conformance/holdout/` sample candidate refusal during focus transfer, insertion into
non-empty text and deletion of extended grapheme clusters, each with a public counterpart using different inputs.
