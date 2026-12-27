<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/TextInput

Spec memo for first-responder focus on `UIResponder` and for direct text entry through `UIKeyInput` on `UITextField`,
as far as the `focus_*`, `key_input_*` and `application_send_nil_target_focused` probes of `UIKit/TouchEvents` and typing
into a focused field need it. "Documented behavior" summarizes the cited pages in my own words. The numbered rules R1–R9
state as oracle answers only what the goldens cited in each rule's evidence line record (under
`conformance/goldens/UIKit/TouchEvents/` and `conformance/goldens/UIKit/TextInput/`). What neither settles is listed
under each rule as "Unspecified: confirm with a probe", or under "Not probed", with the inputs that would settle it. Left-out parts are in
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
| [enabled] | U/uicontrol/isenabled |
| [shouldBegin] | U/uitextfielddelegate/textfieldshouldbeginediting(_:) |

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
`open`. `UITextField` inherits the public eligibility getter from `UIResponder`; its field-specific default is supplied internally. Previously declared by KeyboardNotifications: `UIKeyInput` with `hasText`, `insertText(_:)`,
`deleteBackward()`; `UITextField : UIControl, UIKeyInput` with `text`, `hasText`, `insertText(_:)`, `deleteBackward()`.
`UITextField(frame:)` is `UIControl.init(frame:)` inherited; every `key_input_*` and `focus_text_field` probe constructs the
field that way, so that initializer must work for them. The `UIKeyInput` pages give the platforms but no version, so their
entries keep an empty availability.

`UIControl.isEnabled` is also needed for R5. The public oracle golden
`conformance/goldens/UIKit/TextInput/focus_field_eligibility.json` confirms the field accepts assignment of a
Boolean and distinguishes disabled from enabled eligibility. The inventory lists the inherited read-write Boolean
property ([isEnabled](https://developer.apple.com/documentation/uikit/uicontrol/isenabled)) with the availability that
page gives (iOS 2.0, iPadOS 2.0, Mac Catalyst 13.1, visionOS 1.0). The member compile probe checks both accessors on `UIControl` itself.
`control_enabled_default` records true on a fresh `UIControl(frame:)`. `control_enabled_assignment` records false after assigning false and true after assigning true. `compile_UIControl_isEnabled` records successful compilation.

## Drawing

The members the field draws with, and where the documentation puts its picture (read 2026-12-23; `U` as above).

| Member | Page | Documented |
|---|---|---|
| `font: UIFont?` | U/uitextfield/font | The whole text and the placeholder; the body style of the system font by default. |
| `textColor: UIColor?` | U/uitextfield/textcolor | Black by default; setting `nil` raises. |
| `textAlignment` | U/uitextfield/textalignment | Text and placeholder; left by default. |
| `borderStyle: UITextField.BorderStyle` | U/uitextfield/borderstyle-swift.property | `none` by default; the cases are `none`, `line`, `bezel`, `roundedRect` (U/uitextfield/borderstyle-swift.enum). |
| `textRect(forBounds:)` | U/uitextfield/textrect(forbounds:) | Where the text is drawn: derived from the bounds without the border and the overlay views. A subclass may override it. |
| `placeholderRect(forBounds:)` | U/uitextfield/placeholderrect(forbounds:) | Where the placeholder is drawn; not called for a `nil` or empty placeholder. |
| `endOfDocument` | U/uitextinput/endofdocument | The text position after the final character. |
| `caretRect(for:)` | U/uitextinput/caretrect(for:) | The insertion caret rectangle for the supplied text position. |
| `isSecureTextEntry` | U/uikit/uitextinputtraits/issecuretextentry | `false` by default; a field with `true` obscures what is entered. |

What the oracle recorded (public probes of this area; screen scale 3):

- `textfield_default_appearance`: a fresh field's `textColor` resolves to black in the light style and white in the dark
  one (the target gives `UIColor.label`), against the documented black. The font has 17 points and is not `==` to
  `preferredFont(forTextStyle: .body)`, against the documented body style (the target gives `systemFont(ofSize: 17)`).
  The alignment is `natural` (raw value 4), against the documented left, the border style `none` (raw value 0) and
  `isSecureTextEntry` false.
- `textfield_font_after_nil`: after `nil`, `font` again has 17 points and is not the body style's, on a fresh field and
  after another font. Neither probe records the font's name, which the target does not match (UIFontTextStyles T7).
- `textfield_border_edges`: `line`, `bezel` and `roundedRect` have the raw values 1, 2 and 3, and `init(rawValue:)` makes
  a value of every integer from -1 to 4 with that raw value, as an imported C enumeration does. `placeholderRect` of a
  subclass is placed by its own `textRect`, in every border style.
- `textfield_border_rects`, `textfield_large_font_rects`, `textfield_content_rects`, `textfield_editing_rects`: the two
  rectangles. `textRect` is the bounds less these insets; neither font, alignment, text, secure entry nor focus changes it.

  | Border style | Left and right | Top | Bottom |
  |---|---|---|---|
  | `none` | 0 | 0 | 0 |
  | `line` | 2 | 2 | 2 |
  | `bezel` | 7 | 4 | 1 |
  | `roundedRect` | 7 | 2 | 2 |

  Where two insets would cross, both edges stand half way between them, rounded outward to pixels: a width of 8 under
  side insets of 7 gives no width at the middle, and a `bezel` field 1, 3 and 4 points high gives y 2, 3 and 3⅓ with the
  heights 0, 0 and ⅓ (`textfield_border_edges`). Zero bounds give a zero rectangle.
- The same probes: `placeholderRect` has the x and width of `textRect`. Its height is the font's line height rounded up to
  a pixel and at most the bounds' height, or 0 for a `nil` placeholder. It is centered on the `textRect`, the offset
  rounded to a pixel with halves away from zero, so with a tall font it reaches above and below the `textRect`.
- `textfield_placeholder_pixels`: the darkest or lightest pixel of a placeholder is that of `UIColor.placeholderText` over
  white and black, within the sample tolerance.

What the target does beyond the records:

- One line in `font`, centered in its rectangle, `natural` and `justified` aligned as left, clipped to the rectangle. An
  empty field shows the placeholder, also while it is first responder. Secure text is one dot for each character.
- While first responder, the line shifts left when needed to keep its insertion position inside the rectangle (R9).
  The caret and selection views follow [FieldEditingViews](FieldEditingViews.md).
- The `line` and `bezel` borders are a look of our own (ADR-0301). The rounded border's line is one pixel of the screen wide, in the
  one-line field, the vertical field and SwiftUI's fields alike.
- Setting `textColor` to `nil` traps, as the documentation says it raises.

Look of the field, recorded at three pixels to a point. The one-line, vertical and SwiftUI fields share one border,
and every field one kind of dot.

- `look_border_edges_{light,dark}_{enabled,disabled}`: the rounded border's line is one pixel inside the edge, the
  same over a white, a black and a blue background. Its gray lies 0.2 of the way from the style's background to the
  label color (204 and 51 of 255), and 48/255 of the way when disabled (207 and 48). The inside is the background (255
  and 0), shaded by 5/255 toward the label color when disabled (250 and 5). The hosted `look_rounded_border_line`,
  `_line_dark` and `_secure` of `SwiftUI/TextFields` record the same.
- `look_border_corner_{light,dark}`: the corner is that of `UIBezierPath(roundedRect:cornerRadius:)` with radius 5,
  and the inside's with a radius one pixel less. Antialiased pixels differ by up to 9/255 (the gaps file).
- `SwiftUI/TextFields/look_rounded_border_vertical` and `_vertical_dark`, `_vertical_disabled`,
  `_vertical_disabled_dark`: the vertical field's line is one pixel wide, centered on the edge, and translucent: each
  half takes its shade from what lies under it. The target strokes (60, 60, 67) at alpha 0.29 in the light style and
  (84, 84, 88) at 0.6 in the dark one, enabled or not. The inside is shaded as a one-line field's when disabled.
- `look_secure_dots_{17,34,51}`: `layer.render(in:)` has one filled circle a character in the text color, and
  `drawHierarchy` has nothing of them. In pixels, for 17, 34 and 51 points: a dot is 22, 42 and 63 wide and high; six
  begin at 5, 35, 66, 97, 128, 159; 10, 72, 135, 198, 261, 324; and 15, 108, 201, 295, 388, 482; the rows are 50-72,
  69-111 and 90-153. The target takes the diameter as 0.412 of the font size and the pitch as 0.611, with the dot in
  the middle of its pitch and its center 0.345 of the size above the baseline; these are one proportion each, fitted
  over the three sizes. Dot k begins floor(k × pitch) whole pixels after the first.

Measured on the simulator's picture, at three pixels to a point: `Tests/TextFieldLookApp`, with the lines and
rectangles of `Tests/app-recordings/UIKit_TextFieldLook.json`, numbers in `Tests/TextFieldLookApp/recorded-pixels.json`.

- Border: one pixel wide, on the top, left and bottom edges and in the corner rows as in the `look_border_*` probes.
  Grays 204 (light), 207 (light, disabled), 51 (dark), 48 (dark, disabled), the same over blue; inside 255, 250, 0
  and 5.
- Dots: the screen shows them in the text color, black and red. Every dot of a line is antialiased alike, so each
  begins on a whole pixel: after the first, at 30, 61, 92, 123, 154 pixels for 17 points; 62, 125, 188, 251, 314 for
  34; 93, 186, 280, 373, 467 for 51. These are floor(k × p) with p in [30.8, 31), [62.8, 62.83) and [93.4, 93.5).
  The painted area of six dots gives diameters of 21.55, 41.9 and 62.85 pixels. A rounded field's dots begin 7 points
  further in, as its `textRect` does.

## Documented behavior

- D1 [become]. The call asks to make the receiver its window's first responder and answers whether it now is. The
  current first responder is asked to give the role up first and may refuse; the receiver's own eligibility decides too.
  A responder that succeeds gets the events aimed at the first responder and the system tries to show its input view.
  Overrides must call `super`.
- D2 [become]. Only views in the active hierarchy (non-nil `window`) should be asked. Since iOS 13 the key window of the
  window scene roots the chain; the software keyboard appears for a text field or `UIKeyInput` view only in a key window.
- D3 [canBecome]. `false` unless a subclass overrides it; asking a view outside the active hierarchy is left undefined.
- D4 [canResign]. `true` unless overridden; a responder answers `false` to keep the role (the page's example is a field
  with invalid content).
- D5 [resign]. Asks the receiver to give up the role; an override may answer `false` to keep it and must call `super`.
- D6 [isFirst]. Whether the receiver is the first responder.
- D7 [keyInput]. A `UIResponder` subclass adopts `UIKeyInput` for simple text entry; while first responder the system
  keyboard shows.
- D8 [hasText]. Whether the backing store holds any text.
- D9 [insert]. Adds the given text to the backing store at the cursor and redisplays.
- D10 [delete]. Removes the character before the cursor and redisplays.
- D11 [text]. The field's string; the page names `nil` as its default. Setting it also replaces `attributedText`.
- D12 [field]. A field becomes first responder when tapped or by `becomeFirstResponder()`, which shows the keyboard and
  enters editing with delegate messages; resigning ends editing.
- D13 [enabled]. Controls start enabled; a disabled control ignores touches and its `state` gains `.disabled`.
- D14 [shouldBegin]. The field's delegate decides whether editing may begin; without an implementation the answer is
  `true`. The page does not say when, relative to acquisition, it is asked.

Where the documentation and a golden below disagree (D5 for a receiver that is not first responder, D11 for the getter's
value after `nil`), the golden is right.

## Rules

Each rule is stated for every responder and view kind it names, every order of calls it names, empty and non-empty
text, and a view in and out of a window. The evidence line cites the goldens (TouchEvents goldens are under
`conformance/goldens/UIKit/TouchEvents/`, TextInput goldens under `conformance/goldens/UIKit/TextInput/`). What a rule
does not settle is listed under it as "Unspecified: confirm with a probe", phrased so that a probe can tell the answers
apart.

"Custom view" below means an app subclass of `UIView` that adopts `UIKeyInput` and overrides `canBecomeFirstResponder`
and `canResignFirstResponder`; "field" means `UITextField(frame:)` or an app subclass of it.

### R1 Defaults of the responder members

- `canBecomeFirstResponder` on a plain `UIView` (or a `UIResponder` that does not override it) is `false`;
  `canResignFirstResponder` is `true`; `isFirstResponder` is `false` until a successful acquisition.
- A field's `canBecomeFirstResponder` is `true` whether or not it is in a window, while it is enabled and its delegate
  (if any) does not refuse (R5). Its `canResignFirstResponder` returns the end-editing delegate's decision, defaulting to true.
- `becomeFirstResponder()` on an ineligible receiver answers `false` and changes no responder's state.
- `resignFirstResponder()` on a receiver that is **not** first responder answers `false` (in both a plain view and a
  custom view that was first responder and has already resigned).
- Evidence: TouchEvents `focus_default_responder`, `focus_resignation`, `focus_text_field`, `focus_refusal`; TextInput
  `focus_field_eligibility`.
- `focus_plain_kinds` confirms false eligibility, true resignation eligibility and no focus for plain responder,
  control, label and image view. `focus_never_focused_field` confirms resignation returns false attached or detached.

### R2 Where acquisition can succeed

- An eligible receiver acquires when it has an attached view (including a view controller's view) in a window. The key
  status of the window does not matter, and neither does the window's or view's own `isHidden` when already attached.
- Fails (answers `false`, nothing focused): a custom view with no window; a plain `UIResponder` subclass that is eligible
  (it has no window); a custom view whose controller's window has never been shown and whose view is still detached.
- Succeeds: a custom view in a shown key window; in a shown non-key window; a custom view with `isHidden == true` in a
  shown window; a hidden enabled field in a shown key window.
- A detached field stays eligible (R1) but is not focused.
- Evidence: TouchEvents `focus_detached`, `focus_acquisition`, `focus_text_field`; TextInput `focus_window_visibility`,
  `focus_hidden_view`, `focus_non_view_responder`, `focus_field_eligibility`.
- `focus_hidden_ancestor` and `focus_zero_alpha` confirm successful acquisition and focus in both cases.
  `focus_detached_field_acquisition` confirms eligibility true, acquisition and focus false.
- `focus_attached_controller` confirms an eligible controller whose view is attached acquires focus and reports itself focused.
- `focus_detached_acquisition_queries` and `focus_hidden_window_acquisition_queries` record failed acquisition with
  zero eligibility reads on the custom view and field, and zero field delegate calls. In the hidden-window setup the
  probes record that both views are detached.
- `focus_previously_shown_window_queries` confirms views remain attached after hiding a shown window, and both custom
  view and field acquire successfully with one eligibility read each and one field delegate call.

### R3 One first responder per window, and repeat acquisition

- Each window holds at most one first responder; first responders of different windows are independent. Making another
  window key, acquiring in another window, or making the first window key again changes neither window's focus.
- A receiver that already is first responder of its window answers `true` to `becomeFirstResponder()` again, stays
  focused, and its `canBecomeFirstResponder`, `canResignFirstResponder` and `resignFirstResponder()` are not called — even
  when its eligibility has become `false` meanwhile. For a field, its delegate's begin-editing method is not called either.
- Evidence: TouchEvents `focus_acquisition`; TextInput `focus_across_windows`, `focus_repeat_queries`,
  `focus_field_delegate_queries`, `focus_field_override_queries`, `focus_repeated_field_delegate_refusal`,
  `focus_independent_mixed_windows`.

### R4 Transfer within a window: order and refusal

When a candidate asks while another responder of the same window is first responder:

1. The candidate's `canBecomeFirstResponder` is read first. If `false`, the call answers `false` and the incumbent is not
   asked at all (no `resignFirstResponder()`, no `canResignFirstResponder` read); the incumbent stays focused.
2. Otherwise the incumbent's `resignFirstResponder()` is called once; the base implementation reads its
   `canResignFirstResponder` once. If the incumbent refuses, the candidate's call answers `false`, the incumbent stays
   focused, and the candidate's eligibility is not read again after the refusal.
3. If the incumbent gives way, it is no longer focused and the candidate is; the call answers `true`.

- The base `resignFirstResponder()` on the first responder answers what `canResignFirstResponder` answers: `true` gives
  the role up, `false` keeps it.
- A successful acquisition by a key-input view, including a text field, includes four passes over the visible hierarchy in the same
  window, reading custom key-input views in subview order and stopping descent at those views. Hidden views and their
  descendants, including views of a hidden window, are skipped. Visible ineligible custom key-input views are read
  in each pass; their refusal does not change focus. Plain views, text fields and views of other windows receive no reads.
  An acquisition by a plain view makes no such passes. The passes follow successful incumbent resignation on transfer.
  The acquisition's return value reflects the receiver's focus after the eligibility callbacks, as required by D1.
  The initial eligibility read is the only candidate read on refusal. `focus_control_candidate_refusal` confirms 5
  candidate reads for an acquisition without an incumbent and 1 when the incumbent refuses. For a field subclass
  whose override returns `super.canBecomeFirstResponder`, 1 for a successful acquisition and 1 for a refused one, with one
  delegate begin-editing call each time. A direct read of a field's `canBecomeFirstResponder` makes one delegate call.
- Evidence: TouchEvents `focus_transfer`, `focus_transfer_blocked`, `focus_transfer_candidate_refuses`,
  `focus_resignation_refused`; TextInput `focus_transfer_queries`, `focus_field_delegate_queries`,
  `focus_field_override_queries`.
- `focus_plain_candidate_order` records one eligibility read before resignation for a non-key-input view.
  `focus_control_candidate_order` and `focus_view_candidate_order` record five before resignation and four after, but both
  accumulate the candidate's log across the incumbent's initial acquisition and the subsequent transfer.
  `focus_transfer_key_input_bystanders` isolates the transfer: one candidate read before resignation, none during,
  and four reads each of the incumbent, candidate and other same-window key-input view after resignation, with
  incumbent and candidate in alternating order. The plain view, field and other-window view receive none.
  `focus_transfer_plain_bystanders` records the initial candidate read and incumbent resignation only, with no
  post-resignation eligibility reads. These observations explain the combined logs together with
  `focus_transfer_queries`, which records five total candidate reads in an isolated successful transfer.
- What these goldens leave open about the passes is listed under "Open" (O1, O2) below.
- `focus_nested_eligibility_traversal` records one initial candidate read and then four repeats of parent, sibling;
  after reordering, four repeats of sibling, parent. The candidate and its siblings under the key-input parent and
  the child of a hidden plain container receive no further reads. Hidden and ineligible key-input views under that
  parent are also omitted; this setup does not distinguish a filter on those views themselves from stopping descent.
- `focus_plain_parent_eligibility_order` and `focus_plain_parent_eligibility_reversed` confirm a directly reachable
  hidden custom key-input view receives no reads, while a visible ineligible custom key-input view receives four.
  The four passes follow sibling order in both arrangements, and the candidate remains the only focused view.
- `focus_plain_field_bystander_queries` and `focus_subclass_field_bystander_queries` confirm that both plain fields and
  field subclasses cause four passes over the visible custom key-input views after acquisition, with or without an
  incumbent. The field's begin-editing delegate is consulted once; the subclass's eligibility getter is read once.
  On transfer these initial reads precede the incumbent's resignation, and the passes follow its return.
- `focus_field_transfer_delegate` records one should-end-editing call per transfer attempt, refusal keeping focus,
  permission transferring it, and one should-begin-editing call on transfer back.

### R5 Field eligibility

- A field is eligible exactly when it is enabled (`isEnabled`, default `true`) and its delegate, if set and implementing
  the begin-editing method, answers `true`. A disabled field and a field whose delegate refuses answer `false` to
  `canBecomeFirstResponder` and `false` to `becomeFirstResponder()` and stay unfocused. Its own `isHidden` does not
  matter.
- `UIControl.isEnabled` starts `true` on `UIControl(frame:)` and reads back what was last assigned.
- Evidence: TextInput `focus_field_eligibility`, `focus_field_delegate_queries`, `control_enabled_default`,
  `control_enabled_assignment`.
- `focus_disabled_delegate_queries` records no begin query on either eligibility or acquisition while disabled.
  `focus_detached_delegate_queries` records one begin query per eligibility read, with the delegate's answer returned.
  As R2 records, attempted acquisition makes no delegate call when the field is detached (including the never-shown
  window setup), and makes one when the field remains attached to a previously shown, now hidden window.
  `focus_disable_incumbent` records loss of focus upon disabling a focused field, with one resignation eligibility
  read, a resignation call, and another resignation eligibility read in that order.
- `focus_disable_refusing_field` confirms that reading `canResignFirstResponder` asks the end-editing delegate once and
  returns its refusal even when disabled. Disabling a focused refusing field reads eligibility once, makes no resignation
  call, and retains focus.

### R6 Leaving a window, and moving between windows

- When the first responder leaves its window because it or an ancestor is removed from the hierarchy (window becomes
  nil), its `resignFirstResponder()` is called before its `willMove(toWindow: nil)`.
  - If it gives way: one call, one `canResignFirstResponder` read, and it is no longer focused.
  - If it refuses: the call is repeated once (two calls, two reads, in the order resign, read, resign, read), then the
    window callbacks run, and the view stays `isFirstResponder == true` though it has no window.
  - Adding the view back to its window afterwards restores no focus that was lost, keeps a focus that was kept, and
    makes no further call or read.
- A view that kept its focus that way loses it, with no call or read made on it, when another view of its former window
  acquires focus; that acquisition answers `true`.
- Moving the first responder directly into another window (adding it to a view of that window) keeps its focus, with no
  resignation call or read. If that window already has a first responder, the moved view keeps focus and the other one
  loses it, again with no resignation call or read on either.
- Evidence: TouchEvents `focus_remove_from_window`, `focus_remove_ancestor`, `focus_text_field`; TextInput
  `focus_removal_callback_order`, `focus_after_refusing_removal`, `focus_move_between_windows`,
  `focus_move_to_occupied_window`.
- `focus_removal_willing_order` and `focus_remove_field_order` record resignation, willingness read, window detach,
  then no focus. `focus_hide_incumbent_window` and `focus_move_same_window` record retained focus and no calls.

### R7 Nil-target actions reach the first responder

- With a focused view, a nil-target `sendAction` whose selector the focused view implements answers `true` and calls it
  once; a selector only the sender's parent implements answers `false` with no call. Focus is unchanged.
- Evidence: TouchEvents `application_send_nil_target_focused` (TouchEvents memo, Q11), TextInput
  `focus_action_field_receiver`, `focus_action_field_sender_parent`.

### R8 Field text storage

- The `text` getter answers `""`, not `nil`, on a fresh field and after `nil` is assigned. `hasText` is `true` exactly
  when `text` is non-empty.
- Assigning a string or inserting it replaces every line feed (U+000A) and every lone carriage return (U+000D) with one
  space (U+0020); other characters are kept as given.
- Evidence: TouchEvents `key_input_nil_text`, `key_input_insert`, `key_input_empty_delete`; TextInput
  `key_input_line_breaks`, `key_input_insertion_position`.
- `key_input_separator_scalars` confirms both assignment and insertion replace CR LF with one space and preserve
  U+2028, U+2029, U+0085, U+000B, U+000C and tab. `key_input_storage_transitions` confirms the getter and `hasText`
  across successive assignments, including normalized whitespace and nil.

### R9 Insertion and deletion through `UIKeyInput` on a field

- `insertText(_:)` and `deleteBackward()` change `text` whether or not the field is in a window or focused, and leave
  focus unchanged.
- An insertion point is kept in grapheme clusters. Inserting places the string at the insertion point and moves the
  point to the end of the inserted string. `deleteBackward()` removes the one extended grapheme cluster before the point
  (a precomposed or decomposed accented letter, a flag, CR LF, an emoji with a skin-tone modifier or a ZWJ sequence goes as
  a whole); at the start of the text, or on empty text, it does nothing. Inserting `""` changes nothing.
- Where the insertion point lies:
  - After `text` is assigned to a field that is not first responder: at the start (`"ab"` then insert `"c"` gives
    `"cab"`).
  - After a successful acquisition, and after `text` is assigned to the first responder: at the end (`"abcd"` then
    insert `"XY"` gives `"abcdXY"`, and three deletions give `"abcdX"`, `"abcd"`, `"abc"`).
  - On empty text: at the start, which is also the end.
- Evidence: TouchEvents `key_input_nil_text`, `key_input_insert`, `key_input_empty_delete`, `key_input_unicode_delete`;
  TextInput `key_input_insertion_position`, `key_input_focused_field`, `key_input_cluster_deletion`,
  `key_input_assigned_before_focus`, `key_input_assigned_during_focus`.
- `key_input_unfocused_cursor` confirms deletion at the start leaves text unchanged and two insertions advance the
  point. `key_input_cursor_after_resignation` confirms insertion at the former end after resignation.
  `key_input_joining_scalar` confirms an inserted combining accent joins the preceding cluster, deleted together;
  `key_input_zwj_empty_insert` confirms empty insertion preserves text and deletion removes a whole ZWJ cluster.
- `key_input_leading_combining_mark` confirms that inserting a base before an initial combining mark advances the
  insertion point past the joined cluster. Deletion removes both scalars, and the next insertion is at the start.

## Open: eligibility passes not settled by the goldens

The R4 passes are recorded only for the setups below. Everything outside them is open: it is not verified against the
oracle, and nobody may treat the target's answer there as matching. Where a point is open, the target makes the fewest
eligibility reads that every recorded golden still allows. It never adds reads to cover a case nobody observed.

- O1 Transfer to a non-control view that adopts `UIKeyInput`, counted apart from the first acquisition.
  Recorded: `focus_transfer_key_input_bystanders` resets its counts after the incumbent's acquisition. It shows one
  candidate read before the incumbent's resignation, none during it, and four passes after it returns. In those passes
  the incumbent and the candidate alternate, and the other key-input view of the same container is read. The incumbent
  there is itself a key-input custom view, and every view is a direct subview of the controller's view with a zero frame.
  `focus_view_candidate_order` adds up the logs of both acquisitions, so it does not separate them on its own.
  Unspecified: confirm with a probe. Two cases are open. (a) The incumbent is a field or a plain eligible view: are
  there still four passes after resignation, and are any of the incumbent's reads among them? (b) The incumbent is in
  another container, deeper than the candidate: what is the order of reads? A probe tells these answers apart by
  logging each read against the incumbent's resignation (before, during or after it). It resets the log after the first
  acquisition, and it records the counts for each view.
- O2 Hidden key-input views, and ineligible ones, under a visible plain parent.
  Recorded: `focus_plain_parent_eligibility_order` and `focus_plain_parent_eligibility_reversed` cover one plain parent
  that holds the candidate, a hidden key-input view and an ineligible key-input view. Leaves only, with no window
  change during the call. In both sibling orders the hidden view gets no read and the ineligible view gets four.
  Unspecified: confirm with a probe. Four cases are open. (a) The hidden or ineligible key-input view has key-input
  children of its own: does the walk descend below a hidden key-input view, or below an ineligible one? (b) The plain
  parent itself is visible but has `alpha == 0`, or it lies under a hidden plain grandparent. (c) The view becomes
  hidden or eligible during one of the four passes. (d) Under a key-input parent, `focus_nested_eligibility_traversal`
  cannot tell two answers apart: are hidden and ineligible children filtered out themselves, or does the walk stop at
  the key-input parent? A probe for each case records the order of reads per view and which view ends up focused.

The gaps file names O1 and O2 under "Not verified against the oracle".

## Unspecified (outside the rules)

- U10: editing events, notifications and change delegate calls during insertion and deletion; count each for a focused
  and a detached field. Editing interaction is in the gaps file.
- U12: automatic focus on a real tap and its callback phase; needs injected touch delivery on the oracle.

## Not probed

- Touch placement of the insertion point in a focused secure field. Tap on both sides of a dot in a six-character
  field, then repeat with the leading dots clipped. Record the offset of `selectedTextRange.start` after each tap.
  The target uses each rendered dot center as the boundary between the insertion positions before and after it.
- A candidate whose eligibility changes during acquisition, or overrides that acquire or resign another responder
  reentrantly: record the call log, the answers and both responders' `isFirstResponder`.
- Typing through the system or a hardware keyboard into a focused field (only via the XCUITest route of
  `harness/tests/minimal_scenario.py`, see the TouchEvents memo): log each `insertText(_:)` argument per typed key.
- `attributedText` after `text` is set (D11), and the field's display of the text.
- `inputView`, `inputAccessoryView`, `reloadInputViews()`, and the keyboard showing on acquisition (D1, D2).
- `textColor` after `nil`: U/uitextfield/textcolor says the assignment raises, and a probe cannot go on past an
  Objective-C exception, so none assigns it.
- Drawing: the rectangles of a `borderStyle` whose raw value is not 0 to 3 (they trap); bounds of which only one of width
  and height is 0 (taken by the rule for crossing insets); an empty placeholder (taken as `nil`).

## Probe coverage

The member and type compile probes in TouchEvents and KeyboardNotifications stay the compile probes that
`api-docs/UIKit.json` names. TextInput adds compile probes for subclass overrides of the five responder members, for
the field's inherited frame initializer, and for `UIControl.isEnabled`. The public behavior probes in each rule's
evidence line cover R1–R9. The set of public probes is closed. Points that would need a new probe go under "Open",
"Unspecified" or "Not probed", and the gaps file names them.

The public cases beyond the first evidence line of each rule, all with oracle goldens under
`conformance/goldens/UIKit/TextInput/`:

| Rule | Public cases |
|---|---|
| R1 | `focus_plain_kinds`, `focus_never_focused_field` |
| R2 | `focus_hidden_ancestor`, `focus_zero_alpha`, `focus_detached_field_acquisition`, `focus_attached_controller`, `focus_detached_acquisition_queries`, `focus_hidden_window_acquisition_queries`, `focus_previously_shown_window_queries` |
| R3 | `focus_repeated_field_delegate_refusal`, `focus_independent_mixed_windows` |
| R4 | `focus_plain_candidate_order`, `focus_control_candidate_order`, `focus_view_candidate_order`, `focus_control_candidate_refusal`, `focus_transfer_key_input_bystanders`, `focus_transfer_plain_bystanders`, `focus_nested_eligibility_traversal`, `focus_plain_parent_eligibility_order`, `focus_plain_parent_eligibility_reversed`, `focus_plain_field_bystander_queries`, `focus_subclass_field_bystander_queries`, `focus_field_transfer_delegate` |
| R5 | `focus_disabled_delegate_queries`, `focus_detached_delegate_queries`, `focus_disable_incumbent`, `focus_disable_refusing_field` |
| R6 | `focus_removal_willing_order`, `focus_hide_incumbent_window`, `focus_move_same_window`, `focus_remove_field_order` |
| R7 | `focus_action_field_receiver`, `focus_action_field_sender_parent` |
| R8 | `key_input_separator_scalars`, `key_input_storage_transitions` |
| R9 | `key_input_unfocused_cursor`, `key_input_cursor_after_resignation`, `key_input_joining_scalar`, `key_input_zwj_empty_insert`, `key_input_leading_combining_mark` |
