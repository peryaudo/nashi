<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/FormParts

Spec memo for `Form` with sections, `LabeledContent`, `Toggle` with a title and with an image, and `ContentUnavailableView` in all its forms.
A list and its sections are in [List](List.md), the switch and its value in [FormControls](FormControls.md), `Label` and symbol images in
[SymbolImages](SymbolImages.md), a key and a string in [Text](Text.md). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/FormParts.md). The oracle has not run for this area.

## Scope

What must match is the global frame of each part and row, sample points, the accessibility that a probe reads, the `body` counts, and what a tap
changes, for views at rest and ordinary sizes. In landscape a form's background reaches the edges of the screen. At most 60 public probes. How
single pixels come out is bounded by PROMPT.md §7.6, "Single pixels in a line of an app".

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

- `Sources/SwiftUI/FormParts.swift` declares every member below; all of them trap. `Toggle` itself and `init(isOn:label:)` were there before.
- The string and resource forms are marked disfavored, as `Text.init(_:)` is, so that a literal makes a key. A compile probe should show that
  `Toggle("a", isOn:)`, `Toggle("a", systemImage: "b", isOn:)`, `LabeledContent("a", value: "b")` and
  `ContentUnavailableView("a", systemImage: "b")` are unambiguous.
- `Section`'s footer initializers are not declared by this item: `SwiftUI/ListStyling` owns the footer. Probes of this area therefore use
  headers only; a footer in a form follows from that item.
- Entries: `ContentUnavailableView` and `SearchUnavailableContent` are under `SwiftUI/FormParts`. The types not transcribed whole, with their
  members, are under areas that are not targets: `SwiftUI/Form`, `SwiftUI/LabeledContent`, `SwiftUI/Toggle`.

## Unspecified: confirm with a probe

Form and sections

- U1. Which list style a form takes: compare the frames of the rows of a `Form`, of a `List` with `.listStyle(.grouped)` and of a `List` with no
  style, holding the same content of fixed size (horizontal margin, first row's top, sample points at a row's corners for rounding).
- U2. Height and place of a section header, of a section without one and of the gap between sections; whether the header's text is shown as
  written or in capitals (width of a lowercase header against the same text outside, and its accessibility label).
- U3. Height and insets of a row holding a `Text`, a `Toggle`, a `LabeledContent` and a `Button`; where the separator starts and ends.
- U4. Colors of the form's background and of a row, light and dark (sample points).
- U5. Whether a form whose rows fit is a scrolling container, and its content size and insets alone and in a `NavigationStack`.
- U6. The `body` counts of the form's owner and of a row after a bound value changes, for one row of three.
- U7. What a `Button` and a `Label` look like in a form row against the same in a `List` (color, icon column).
- U8. Views that are not in a section, mixed with sections; a `ForEach` and a false `if` among them (row and group frames).

LabeledContent

- U9. In a form row: the frames of label and value (leading and trailing edges, or a fixed gap), the value's color, and where a value that is a
  color of fixed size stands.
- U10. Outside a form (in a `VStack`, in an `HStack`, under `fixedSize()`): whether it takes all the offered width or label plus gap plus value,
  the gap, and the value's color.
- U11. A label and a value too long for one line: which wraps or truncates, and how the width is divided.
- U12. Title and subtitle in the label: their spacing, fonts and colors, and the value's vertical place beside the pair.
- U13. A `Label` with a symbol as the label, in a form and outside: the icon's place and color.
- U14. The string that `value:format:` shows for `.number` and `.percent`, in the oracle's locale.

Toggle

- U15. A titled toggle in a form row: the frame of title and switch, and the switch's distance from the row's trailing edge; outside a form,
  whether `Toggle(_:isOn:)` lays out as `Toggle(isOn:label:)` with that `Text` does.
- U16. `Toggle(_:systemImage:isOn:)` and a toggle whose label is an `Image`: icon frame, gap to the title and color, in a form and outside.
- U17. A title and a subtitle: spacing, fonts, colors and the switch's vertical place.

ContentUnavailableView

- U18. Its size under a fixed frame, under `fixedSize()`, in a `VStack` with a sibling and as the overlay of a list: all of the offer on both
  axes, on one, or its content's size.
- U19. The frames of icon, title, description and actions: their sizes, spacing, side margins and alignment, fonts and colors; how two actions
  stand, and how a long title or description wraps.
- U20. What an omitted description or actions leave out: whether the other parts stand as if the slot did not exist.
- U21. The same view with a custom `label:` that is not a `Label`, against the title forms (font and color applied to it or not).
- U22. The title, description and symbol of `search(text:)` for a word, for the empty string and for a string with spaces and quotes, read as
  accessibility labels and frames; whether it has actions.
- U23. `search` outside a searchable hierarchy, and inside one with the empty query and with a query set through the binding: its strings.
- U24. `image:` with an asset image of a known size: whether it is drawn at its own size or scaled, and tinted or not.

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

## What a tap changes (not probed)

Unit tests on the target show: a tap on a toggle's switch writes the opposite value to the binding, with a title, a symbol and inside a form
(D9), and the views that read it update; a tap on a button among the actions of a `ContentUnavailableView` or in a form row runs its action
once. Whether a tap on the title of a toggle row counts is not on the pages; [FormControls](FormControls.md) holds the choice for the toggle.
