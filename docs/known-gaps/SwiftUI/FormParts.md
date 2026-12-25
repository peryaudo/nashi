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

## Public probes left failing

27 of the 55 public probes pass. The frames, rows and separators of the form probes match; what differs is below, read 2026-12-24.

The substitute icons of the adopted set have other ink than Apple's symbols (PROMPT.md §2.2.10); frames of the parts match:

- `form_button_and_label_rows`, `toggle_symbol_form_row`: a list label's ink is 98 by 21 points (138.33 by 21) against 101 by 23
  (141.33 by 23). The recorded list icon is also larger than the one outside a list; which scale a list's label gives its icon is for
  `SwiftUI/SymbolImages`.
- `labeled_symbol_label_outside`, `toggle_image_only_label`, `toggle_symbol_outside_form`: the trash is 18.33 by 20.67 against 16.33 by 18.67.
  `labeled_symbol_label_in_form`: a band 1/3 point higher.
- `unavailable_symbol_title_parts`, `unavailable_title_without_description`, `unavailable_search_word`,
  `unavailable_search_empty_string`, `unavailable_search_environment`: the icon is up to 53.33 by 59.33 against 45.33 by 52.33, and the bold
  titles up to 9.33 points wider. `unavailable_search_environment` draws three pictures and can also pass the 10-second limit under load.

The substitute system font has other advances ([SystemFont](SystemFont.md)):

- `labeled_title_and_subtitle`, `toggle_title_and_subtitle`: the subtitle is 116 wide against 119.33.
- `unavailable_custom_text_styling`: the label is 126 wide against 123.33, the description 80.33 against 81.67, the action 27 against 27.67.
- `unavailable_long_texts_wrap`, `unavailable_missing_image_name`: bold title ink up to 12 points wider (335 against 323).
- `unavailable_search_spaces_and_quotes`: the title wraps as 315 and 87 points against 205 and 180; a title's lines appear to be balanced on
  iOS, which `SwiftUI/Text` does not do.

Single pixels of text and corner edges (PROMPT.md §7.6):

- `form_header_letter_case`, `labeled_form_title_value_colors`, `labeled_outside_value_color`, `labeled_percent_format_text`,
  `toggle_titled_form_row`: an ink box 1/3 point off.
- `form_colors_dark`: a card corner's pixel is 0.015686 against 0.031373.
- `toggle_long_title_wraps`: a row of glyph ink is counted as a sixth separator against five; frames and switches match.

Behavior of another area:

- `labeled_title_forms_agree`, `toggle_title_forms_agree`, `unavailable_title_forms_agree`: Markdown in a key is not styled
  ([Text](Text.md)), so the key `"**Title**"` is as wide as the string.
- `toggle_titled_binding_write`: the switches are 2/3 point higher (405 against 405.667). With a `Text` under the toggles the spacing matches;
  with the probe's measuring modifier, a `GeometryReader` preference read by `onPreferenceChange`, the stack gives that `Text` 8 points and
  not its text spacing. This is the general layout of modifiers, not the toggle.
