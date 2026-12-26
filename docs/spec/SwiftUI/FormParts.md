<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/FormParts

Spec memo for `Form` with sections, `LabeledContent`, `Toggle` with a title and with an image, and `ContentUnavailableView` in all its forms.
A list and its sections are in [List](List.md), the switch and its value in [FormControls](FormControls.md), `Label` and symbol images in
[SymbolImages](SymbolImages.md), a key and a string in [Text](Text.md). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/FormParts.md). The oracle's answers are under "Recorded behavior".

## Scope

What must match is the global frame of each part and row, sample points, the accessibility that a probe reads, the `body` counts, and what a tap
changes, for views at rest and ordinary sizes. In landscape a form's background reaches the edges of the screen. At most 60 public probes, and 12 more for
[Controls in rows](#controls-in-rows). How single pixels come out is bounded by PROMPT.md §7.6, "Single pixels in a line of an app".

## Sources

Fetched 2026-12-24, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`. The URL of each initializer is in `api-docs/SwiftUI.json`.

| Tag | Pages |
|---|---|
| [Form] | S/form, S/form/init(content:) |
| [Section] | S/section and the pages of its initializers with a footer |
| [LC] | S/labeledcontent and the pages of its initializers |
| [Toggle] | S/toggle and the pages of its title and symbol initializers |
| [CUV] | S/contentunavailableview and the pages of its initializers |
| [search] | S/contentunavailableview/search, S/contentunavailableview/search(text:) |
| [SUC] | S/searchunavailablecontent, and its pages `label`, `description`, `actions` |

The pages write `ContentBuilder`, which the pinned compiler does not have; the declarations write `ViewBuilder`.

## Documented behavior

### Form and sections

- D1. A form groups controls for data entry. SwiftUI gives the views inside it the styling of the platform, buttons, toggles, labels and lists
  among them [Form].
- D2. On iOS a form appears as a grouped list [Form]. The page does not say which grouped style.
- D3. `Section` groups the content of a form, and may have a header and a footer [Form] [Section]. The header forms are as in
  [List](List.md), D11 to D13.

### LabeledContent

- D4. It attaches a label to a view that carries a value, read-only or writable [LC].
- D5. Its layout matches that of other framework controls and adapts to its container, a form or a toolbar; in a form the label lines up as a
  picker's label does [LC].
- D6. The label may be any view, a `Label` with a symbol among them. With two `Text` views in the label builder, the first is the title and the
  second the subtitle [LC].
- D7. The title forms make a `Text`: a key is looked up, a string is not. The forms with `value:` show the string as a `Text`; the forms with
  `format:` show what the format style makes of the value [LC].
- D8. Where possible the value's text can be selected [LC]. Selection is left out.

### Toggle

- D9. A toggle switches between on and off and writes the state through `isOn` [Toggle].
- D10. `Toggle(_:isOn:)` makes its label a `Text`, from a key or a string as `Text` does; `Toggle(_:systemImage:isOn:)` makes a
  `Label<Text, Image>` with the system image of that name [Toggle].
- D11. With two `Text` views in the label builder, they are a title and a subtitle [Toggle].
- D12. The default style depends on the platform and on the context [Toggle]. That it is a switch on iOS is recorded in
  [FormControls](FormControls.md).

### ContentUnavailableView

- D13. It is shown where a view's content cannot be: a failure, an empty list, a search without results [CUV].
- D14. It has a label, a description and actions; the last two are `EmptyView` when not given [CUV].
- D15. The forms with a title and `systemImage:` or `image:` have a `Label<Text, Image>`, a `Text?` description and no actions. `systemImage:`
  names a system symbol, `image:` an image resource [CUV].
- D16. `search` is meant to stand inside a searchable view hierarchy, from which the query enters its description. `search(text:)` is given the
  query [search].
- D17. The three types of `SearchUnavailableContent` are views that only SwiftUI creates [SUC].
- D18. The pages' example puts `ContentUnavailableView.search` in an overlay of a list with no rows [search].

## The background in landscape

The rule is that of `SwiftUI/LandscapeBackgrounds`, recorded in [List](List.md), "The background in landscape": the background of a form's
screen goes past the safe area on every side where the form meets it, to the edge of the screen or of the sheet that hosts it, while rows,
headers and separators stay between the insets. It holds alone, in a `NavigationStack`, on a pushed screen, in a tab and in a sheet. No
frame changes for it. The decision of how far a background reaches is shared, not repeated here.

## Declarations

- `Sources/SwiftUI/FormParts.swift` declares and implements every member below. `Toggle` itself and `init(isOn:label:)` were there before.
- The string and resource forms are marked disfavored, as `Text.init(_:)` is, so that a literal makes a key. A compile probe should show that
  `Toggle("a", isOn:)`, `Toggle("a", systemImage: "b", isOn:)`, `LabeledContent("a", value: "b")` and
  `ContentUnavailableView("a", systemImage: "b")` are unambiguous.
- `Section`'s footer initializers are not declared by this item: `SwiftUI/ListStyling` owns the footer. Probes of this area therefore use
  headers only; a footer in a form follows from that item.
- Entries: `ContentUnavailableView` and `SearchUnavailableContent` are under `SwiftUI/FormParts`. The types not transcribed whole, with their
  members, are under areas that are not targets: `SwiftUI/Form`, `SwiftUI/LabeledContent`, `SwiftUI/Toggle`.

## Recorded behavior

Each answer names the public probe under `conformance/probes/SwiftUI/FormParts/` that shows it. Frames are on a 402 by 874 screen.

Form and sections

- U1. A form is laid out as a `List` with no style, an inset grouped one: the same card and rows; `.listStyle(.grouped)` differs
  (`form_against_list_styles`).
- U2. Header, headerless gap and card places are those of a list. A lowercase header is as wide as the same text outside, so it is shown as
  written (`form_section_header_frames`, `form_section_headless_gap`, `form_header_letter_case`).
- U3. Rows are at least 52 points, content plus 30; the separator starts at the row's first text (`form_row_kind_heights`,
  `form_separator_extent`).
- U4. Background and row are the grouped background colors, light and dark (`form_colors_light`, `form_colors_dark`).
- U5. A form is a scrolling container even when its rows fit, and bounces vertically (`form_short_content_scrolling`,
  `form_short_content_in_stack`).
- U6. A write evaluates the owner and the row that reads the value once each (`form_bound_value_body_counts`).
- U7. A button and a label look in a form row as in a list (`form_button_and_label_rows`).
- U8. Loose views in a row share a section between the sections; a false `if` adds no row (`form_loose_views_and_groups`).

LabeledContent

- U9. In a row the label leads and the value trails, centered on each other; the value takes the secondary label color
  (`labeled_form_custom_views`, `labeled_form_title_value_colors`).
- U10. Outside a form it takes all the offered width; under `fixedSize()` it is label, 8 points and value (`labeled_outside_form_extent`,
  `labeled_outside_value_color`). Several value views stack in a row, leading and 8 points apart, and stand side by side outside
  (`labeled_content_two_views`). In a row where label and value do not fit on a line, the value stands 4 points under the label, both
  leading (`labeled_long_value_alignment`). The same holds for a title too long to stand beside a short value (the same probe).
- U11. Two long texts divide the width as an `HStack` with 8 points between does (`labeled_long_texts_share_width`).
- U12. In a row a subtitle is 4 points under the title, 18 points high and drawn at half the label's opacity
  (`labeled_title_and_subtitle`). Outside a form it is at the text spacing under the title, in the secondary label color
  (`labeled_outside_title_and_subtitle`).
- U13. In a list the frame of a `Label` used as the label is its title's, 40 points in; the icon stands in the column before it. Outside a
  list it is laid out as any label (`labeled_symbol_label_in_form`, `labeled_symbol_label_outside`).
- U14. `value:format:` shows what the format style makes of the value (`labeled_number_format_text`, `labeled_percent_format_text`).

Toggle

- U15. In a list row the toggle is as high as its label and the switch is centered on it, overhanging; outside, the titled form lays out as
  `Toggle(isOn:label:)` (`toggle_titled_form_row`, `toggle_title_outside_form`).
- U16. A symbol toggle's label is a list's `Label` in a row; an image label stands without a column (`toggle_symbol_form_row`,
  `toggle_image_only_label`).
- U17. Title and subtitle are as in U12, with the switch centered on the pair (`toggle_title_and_subtitle`).

ContentUnavailableView

- U18. It takes all of a finite offer on both axes; under `fixedSize()` it is its content with 32 points at the sides and 16 above and below
  (`unavailable_custom_slot_frames`, `unavailable_offer_in_stacks`).
- U19, U20. The parts are a centered column: the label, 3 points, then the description and 20 points where there is one, then the actions 15
  points apart. An empty `Text` still is a description (`unavailable_custom_slot_frames`, `unavailable_omitted_slot_placement`). A title
  `Label` has its icon 15 points over its title (`unavailable_label_parts_frames`), at a 48-point symbol in the secondary color with the title in bold `title2`; the description is
  `subheadline` in the secondary color unless a foreground style is set around the view; actions are `subheadline` and tinted
  (`unavailable_symbol_title_parts`, `unavailable_custom_text_styling`, `unavailable_long_texts_wrap`).
- U21. A custom `label:` that is a `Text` takes `title2`, not bold (`unavailable_custom_text_styling`).
- U22, U23. `search(text:)` has the title "No Results for “query”", spaces and quotes kept, the magnifying glass and "Check the spelling or
  try a new search." (`equalsQuotedCandidate` true in the word and the spaces probes). An empty query gives a shorter title;
  that it is "No Results" is inferred from the width of its ink and is unverified until
  `unavailable_search_empty_string` records `equalsPlainCandidate`. `search` takes the query of the searchable hierarchy around it, and outside one is
  as for an empty query (`unavailable_search_word`, `unavailable_search_spaces_and_quotes`, `unavailable_search_empty_string`,
  `unavailable_search_environment`). A long title wraps as a text does; a last line of one word and a spaced closing quote takes the word
  before it (`unavailable_search_spaces_and_quotes`, [Text](Text.md)).
- U24. A missing image name shows no icon and keeps the space under it (`unavailable_missing_image_name`). An existing image set is open.

## Controls in rows

Each control of a row of a `Form` or a plain `List` stands in the row's cell: `UITextField`, `UISwitch`, `UISlider`,
`UISegmentedControl` and `UIActivityIndicatorView`, alone and beside a text, in the window, a sheet and a pushed page
(`controls_form_window`, `controls_form_sheet`, `controls_form_pushed` and the three `controls_list_` probes).

- A row scrolled off keeps its controls in its cell, which is hidden, at the same place in the cell; scrolled back they
  are shown again (the same probes).
- The cell of the text field with the focus stays shown out of sight. The field keeps the focus, and state changed
  while the rows are off shows after they return (`controls_focus_and_state_across_scroll`).
- In a plain list a row with a slider is no higher than a row of text: the `UISlider` stands 10.67 points below the top
  of its cell, against 15 in a form (`controls_list_window`, `controls_form_window`). The target's slider takes 22
  points of a list's row, and 31 of a form's, and its control reaches 4.5 points beyond them. What `GeometryReader` reports for such a
  slider is not probed.
- A spinner's image view stands in its cell on the target as in the recorded trees, and leaves and returns with it; the
  target declares no `UIActivityIndicatorView` around it.
- The scroll indicator at rest, before any scroll, is 37 points above the bottom of a screen, over the bottom safe area of 34, in a list
  lower in a stack and in a sheet, and 65 points above it where the list reaches the top of the screen, in the window
  and in a pushed page (`indicator_rest_lower_in_stack`, `indicator_rest_sheet`, `indicator_rest_window`,
  `indicator_rest_pushed`). The `Tests/SwipeApp` recording has 59, at window (396, 808), in a form lower in a stack of
  a sheet; no rule found explains it, and the target gives 830 there. A scrolled indicator's track ends 65 points above
  the bottom of the screen also in a list below the top of the screen (`Tests/ControlsInRowsApp`, scrolled to the
  bottom: y 518, 291 long).

The session recording of `Tests/ControlsInRowsApp` shows the same in forms and plain lists in the window, lower in a
stack, in a pushed page and in a sheet, at rest, scrolled off and scrolled back: the target's controls, and the image views of
its spinners, have the recorded classes, frames and hidden flags, but for up to 1 point across beside a text. It also shows, and the target does not
follow ([known gaps](../../known-gaps/SwiftUI/FormParts.md#controls-in-rows)):

- a focused `UITextField` holds further `UIView`s for its cursor;
- a `UISwitch` turned by a tap holds two more `UIView`s in its thumb, its wide track image is hidden and the view
  around that image is green;
- the indicator at rest is at y 808 in a plain list lower in a stack and at y 918 in a pushed page, both reached from
  another screen of the app, where the probes record 830 and 802.

A row that was never in sight holds no controls on the target. Which cells iOS uses again for other rows belongs to
`SwiftUI/ListCells`.

## Not probed

Nashi does the following, which no recording shows.

- Outside a list row a toggle's second `Text` is not styled as a subtitle; `SwiftUI/FormControls/toggle_text_labels` records its frames,
  not its color.
- `value:format:` formats with the format style's own locale, not the environment's. `labeled_format_environment_locale` does not
  settle it: the English and German strings have the same ink box in the test font.
- The wording of `search` in another locale than English; an existing `image:` set.

## How to observe

- Parts a probe owns are read by a `GeometryReader` in their background. The oracle's host is no accessibility client
  ([TabView](TabView.md), A1), so what only SwiftUI draws is read from the window's picture: the bounding boxes of the ink
  in a region, the filled section cards and their separators, and the frames of the `UISwitch` views.
- The strings of `search` cannot be read. The probes record their ink, whether it equals that of a candidate wording,
  and a screenshot for a person to read.
- Content of fixed size and the test font answer layout questions that do not ask for a default font.
- No public call delivers a touch in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md)). A write of the bound value from the
  program is probed; what a tap changes is not.
- The probes' host holds no asset catalog, so U24 is probed with a missing name only.
- Holdout coverage: form rows against the list styles, dark colors, a form in landscape inside a `NavigationStack`, the
  short form in a stack, a header's letter case, `LabeledContent` outside a form, with long texts and with a format,
  titled and symbol toggles, a write of the bound value, custom slots of `ContentUnavailableView`, its symbol form and
  `search(text:)`.
- A key and a string are told apart by an interpolated `Int`: a key formats it for the locale with grouping
  ([Text](Text.md), K5), a `String` variable holds its plain digits. Markdown is `SwiftUI/Text`'s and is not used.
  A resource is told apart by a key no table holds with a `defaultValue:` of other words.
- How `ContentUnavailableView` lays out the icon and title of its label is read with a `Label` of custom views, apart
  from the symbol art and the default font. The title forms and `search` can only be read as ink, which shows both.
- `labeled_long_value_alignment` shows a row with a long value and, in a form of its own, a row with a long title and a
  short value, to show whether the value goes under the title in both.

## What a tap changes (not probed)

Unit tests on the target show: a tap on a toggle's switch writes the opposite value to the binding, with a title, a symbol and inside a form
(D9), and the views that read it update; a tap on a button among the actions of a `ContentUnavailableView` or in a form row runs its action
once. Whether a tap on the title of a toggle row counts is not on the pages; [FormControls](FormControls.md) holds the choice for the toggle.
