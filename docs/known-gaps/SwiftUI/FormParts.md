<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/FormParts

The behavior this area covers is in [the memo](../../spec/SwiftUI/FormParts.md). The following members and behavior are not covered; none of the
members is declared by this item. Pages read 2026-12-24, under https://developer.apple.com/documentation/swiftui.

## Members beside the item's goal

- `Toggle(_:image:isOn:)` with an `ImageResource` (key, string and resource titles): the target has no `ImageResource`.
- `Toggle`: the `sources:` initializers, those with an App Intent, and `init(_:)` for a `ToggleStyleConfiguration`.
- `toggleStyle(_:)` and the toggle styles (see [FormControls](FormControls.md)).
- `Form.init(_:)` for a `FormStyleConfiguration`, `formStyle(_:)`, `FormStyle` and its types.
- `LabeledContent.init(_:)` for a `LabeledContentStyleConfiguration`, `labeledContentStyle(_:)`, `LabeledContentStyle`, and `labelsHidden()`.
- `Section`: the initializers with a footer belong to `SwiftUI/ListStyling`; those with `isExpanded:` and `collapsible(_:)` are left out.

## Behavior not covered

- Selecting the text of a `LabeledContent` value.
- `LabeledContent` and `ContentUnavailableView` in a toolbar, and the forms' layouts in a regular width (iPad).
- The list modifiers applied to a `Form` (`SwiftUI/ListStyling`), and controls that are not this area's: pickers in other than the segmented
  style, and text fields.

## Not verified against the oracle

- `ContentUnavailableView(_:image:description:)` with an image set that exists: the probes' host holds no asset catalog.
- The wording of `search` and `search(text:)`: no public call reads it, so the probes record only its ink and a screenshot.
- A destructive `Button` in a form row: `Button(role:action:label:)` belongs to `SwiftUI/Buttons`.
- What a tap changes: the switch of a toggle, its row's title, and the buttons of a form row or of `ContentUnavailableView`.

## Controls in rows

See [the memo](../../spec/SwiftUI/FormParts.md#controls-in-rows). Eight public probes stay failing:

- `controls_menu_picker_rows`: a `Picker` in the menu style is not in the target; it traps at `Picker.body`.
  `Tests/ControlsInRowsApp` leaves the menu picker out, so a screen with such a row does not run. The oracle records
  the picker as a `UIButton` in the row's cell, a `UIKit` class the target does not declare.
- `controls_form_window`, `controls_form_sheet`, `controls_form_pushed`, `controls_list_window`,
  `controls_list_sheet`, `controls_list_pushed` and `controls_focus_and_state_across_scroll`: the target declares no
  `UIActivityIndicatorView` (UIKit), so the probes, which look it up by name, record two controls fewer. The two
  pushed-page probes also miss the bar's `UIButton`, a class the target does not declare. The spinner itself is in the
  row's cell on the target: its `UIImageView` matches the recorded trees of `Tests/ControlsInRowsApp`.
- Besides that, in the six `controls_form_` and `controls_list_` probes the three controls beside a text of another
  width (`Slide`, `Field`, `Hidden`) start or end up to 1 point off, by the substitute font's advances
  ([SystemFont](SystemFont.md)). All other records of the controls the target has match.

Where the trees of `Tests/ControlsInRowsApp` differ from the recording (`tools/app-scenario --source-directory
Tests/ControlsInRowsApp` fails at every step):

- At every step: the widths beside a text, as above; in the pushed page the `SecureField` alone is 20.67 high against
  20.33.
- From the step that types: the cursor views of a focused `UITextField` (`UIKit`'s text input) are not on the target.
- From the step that taps the switch: iOS's thumb holds two more `UIView`s, its wide track image is hidden and the view
  around that image is green, where the target shows the image and leaves that view unpainted. Turning a switch by a tap is not this item's subject (see [FormControls](FormControls.md)).
- From the step that reaches the form below the buttons: the target keeps cells for rows out of sight in another number
  and order than iOS (`SwiftUI/ListCells`).
- The indicator after a scroll ends where iOS's does at the bottom and has another length (for example 142.7 on iOS and
  152.7 on the target in the form, 291 and 303 in the plain list); scrolled back to the top it also begins higher.
- At rest the indicator is at y 808 on iOS against a long one on the target in the plain list lower in a stack, and at
  y 918 against 830 in the pushed page. Both screens are reached from another one. `Tests/SwipeApp` records 808 too, in
  a form in a sheet presented at launch, where the target gives 830. No rule found explains 808 and 918: screens built
  alike record 830 and 802 in the probes and in this app's other steps. A recording that could settle it reads the
  indicator's frame of one list lower in a stack several times from its first appearance, after a launch, after a change
  from another scrolled list and in a sheet presented at launch.

Also open:

- The probe count of the item is used up, so these are not verified against the oracle: a menu `Picker` in a sheet or a
  pushed page, and a slider in a list of another style.
- A sheet whose presenter leaves the view hierarchy stays on the screen in the target. Seen while writing the test app,
  which keeps its sheet last; not verified against the oracle.
- A row never in sight holds no controls, and the target does not use cells again for other rows (`SwiftUI/ListCells`).

## Open: the locale of a formatted value

Disputed probe finding 6a28ff5652469145

`LabeledContent(_:value:format:)` under an environment locale that differs from the device's: whether the shown string follows the
environment locale or the format style's own is not verified against the oracle.

- The oracle records, in `labeled_format_environment_locale` (`.number`, `de_DE` on an `en_US` device), that the row's ink box equals that of
  the English string `1,234,567.891` and that of the German `1.234.567,891`: both have the same box in the test font.
- The target shows the format style's own locale, here `1,234,567.891`, and the probe passes.
- A recording of `.percent` under `de_DE`, whose string has a space before the sign, or a comparison of the two strings' pixels would
  settle it.

## Public probes left failing

42 of the 72 public probes pass; the eight controls probes that fail are above. The frames, rows and separators of the
other form probes match; what differs is below, read 2026-12-24.

The substitute icons of the adopted set have other ink than Apple's symbols (PROMPT.md §2.2.10); frames of the parts match:

- `form_button_and_label_rows`, `toggle_symbol_form_row`: a list label's ink is 98 by 21 points (138.33 by 21) against 101 by 23
  (141.33 by 23). The recorded list icon is also larger than the one outside a list; which scale a list's label gives its icon is for
  `SwiftUI/SymbolImages`.
- `labeled_symbol_label_outside`, `toggle_image_only_label`, `toggle_symbol_outside_form`: the trash is 18.33 by 20.67 against 16.33 by 18.67.
  `labeled_symbol_label_in_form`: a band 1/3 point higher.
- `unavailable_symbol_title_parts`, `unavailable_title_without_description`, `unavailable_search_word`,
  `unavailable_search_empty_string`, `unavailable_search_environment`: the icon is up to 53.33 by 59.33 against 45.33 by 52.33, and the bold
  titles up to 9.33 points wider.

The substitute system font has other advances ([SystemFont](SystemFont.md)):

- `labeled_title_and_subtitle`, `toggle_title_and_subtitle` (in a row): the subtitle is 116 wide against 119.33.
- `unavailable_custom_text_styling`: the label is 126 wide against 123.33, the description 80.33 against 81.67, the action 27 against 27.67.
- `unavailable_long_texts_wrap`, `unavailable_missing_image_name`: bold title ink up to 12 points wider (335 against 323).
- `unavailable_search_spaces_and_quotes`: the title breaks into the recorded two lines, whose bold ink is 215.67 and 185.33 wide against
  204.67 and 180.33.

Single pixels of text and corner edges (PROMPT.md §7.6):

- `form_header_letter_case`, `labeled_form_title_value_colors`, `labeled_outside_value_color`, `labeled_percent_format_text`,
  `toggle_titled_form_row`: an ink box 1/3 point off.
- `labeled_long_value_alignment`: the rows of glyph ink counted as separators differ by up to 2/3 point; the row's frame matches.
- `form_colors_dark`: a card corner's pixel is 0.015686 against 0.031373.
- `toggle_long_title_wraps`: a row of glyph ink is counted as a sixth separator against five; frames and switches match.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/FormParts.swift`:195: LabeledContent in a list row whose label nests a Label inside another view, such as an HStack of a Text and a Label with a system image: the position of the label and of the nested icon.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TextFields.swift`:353: A focused `TextField` in a `List` or `Form` row scrolled out of sight, whose bound text the app changes before more is typed: what the field shows and what is written to the binding.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/FormControls.swift`:275: The height that a `Slider` stacked vertically with other views, for example two sliders in a `VStack`, takes in a row of a plain `List`, and the row's height.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Lists.swift`:554: A focused `TextField` in a `List` or `Form` row scrolled out of sight, whose row then stops containing the field because of a state change: whether it keeps the focus and what the row shows.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TextFields.swift`:354: Setting a `FocusState` value to the field of a `List` or `Form` row that was shown before and is now scrolled out of sight: whether that field takes the focus.
