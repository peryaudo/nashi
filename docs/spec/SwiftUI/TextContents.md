<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TextContents

Spec memo for what a `Text` can show besides a plain or looked-up string: a value with a format, a date with a style, an `AttributedString`, Markdown in a literal, a `Text` inside
an interpolation and a sum of texts, with the styles of each part, for the locale of the session. Strings, keys, fonts, wrapping and sizes are in [Text](Text.md); Foundation's
attributed strings in [AttributedString](../Foundation/AttributedString.md); what is left out in [the gaps file](../../known-gaps/SwiftUI/TextContents.md).

The oracle has run for this area. "Oracle answers" states what its goldens record; an item of "Unspecified" without an answer there is open.

## Sources

Read 2026-12-24, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`, F for `https://developer.apple.com/documentation/foundation`, I for S/localizedstringkey/stringinterpolation. Each entry of
`api-docs/SwiftUI.json` carries the page of its member.

| Tag | Page |
|---|---|
| [Text] | S/text |
| [key] | S/text/init(_:tablename:bundle:comment:) |
| [attr] | S/text/init(_:) |
| [fmt] [fmtA] | S/text/init(_:format:)-3mxzg, S/text/init(_:format:) |
| [style] [DS] | S/text/init(_:style:), S/text/datestyle and the pages `date`, `time`, `relative`, `offset`, `timer` |
| [plus] | S/text/+(_:_:) |
| [color] | S/text/foregroundcolor(_:) |
| [I.text] [I.attr] [I.sub] | I/appendinterpolation(_:)-4qyfo, -60fbr, -1sn9p |
| [I.fmt] [I.fmtA] [I.date] | I/appendinterpolation(_:format:)-9rpuy, I/appendinterpolation(_:format:), I/appendinterpolation(_:style:) |
| [scope] | F/attributescopes/swiftuiattributes and the pages of its attributes and keys |
| [lookup] | F/attributedynamiclookup/subscript(dynamicmember:)-3q4ap |
| [intent] | F/inlinepresentationintent |
| [line] | S/text/linestyle, S/text/linestyle/pattern, S/text/linestyle/init(pattern:color:), S/text/linestyle/init(nsunderlinestyle:) |

## Documented behavior

### Formatted values

- C1. `init(_:format:)` shows the string the format style makes of the value (iOS 15) [fmt]. With a style whose output is an `AttributedString` it shows that, with its attributes
  (iOS 18) [fmtA]. A change of the value changes the string shown [fmt]. The value is `Equatable`.
- C2. In an interpolation the same two forms append the formatted representation [I.fmt] [I.fmtA].

### Dates

- C3. `init(_:style:)` shows a date or time localized in the style (iOS 14) [style]; in an interpolation it appends the formatted date [I.date].
- C4. The five styles and the pages' sample outputs: `date` a date with the month's name, day and year; `time` the time only; `relative` the distance from now in words, with two
  units (hours and minutes, or years and months); `offset` a signed distance from now with one unit; `timer` a running count from now in clock form, with minutes and seconds,
  or hours, minutes and seconds [DS]. The samples are one example each and give no rule for rounding, units or sign.
- C5. In a widget, `relative`, `offset` and `timer` take all the width offered [style]. The page says this of widgets only.

### Attributed strings

- C6. `init(_:)` for an `AttributedString` shows its styled content. An attribute of the string wins over the same style set by a modifier of the text or of a view around it [attr] [Text].
- C7. A modifier's style and the string's combine where possible: a run that is strongly emphasized inside red text is bold and red [attr].
- C8. Of Foundation's attributes, `inlinePresentationIntent` (all values but `lineBreak` and `softBreak`), `writingDirection` and `link` are honored; the others are ignored [attr].
  Strong emphasis shows as bold. The intents are emphasized, strongly emphasized, code, strikethrough, line break, soft break, inline HTML and block HTML [intent].
- C9. A link is styled as a link, and a tap opens it, through the `openURL` action of the environment [attr].
- C10. The SwiftUI attributes (`font`, `foregroundColor`, `backgroundColor`, `strikethroughStyle`, `underlineStyle`, `kern`, `tracking`, `baselineOffset`) win over the equal
  attributes of other frameworks, UIKit's among them [attr] [scope]. The background color fills the area behind the run; kerning adjusts pairs and tracking spaces every character
  [scope]. An underline or strikethrough style carries a pattern (solid, dot, dash, dash-dot, dash-dot-dot) and an optional color [line].
- C11. `LineStyle.init(nsUnderlineStyle:)` is nil when the value holds a style `LineStyle` has not [line].

### Markdown

- C12. A localized string, or the key standing in for it, that holds Markdown is shown styled; a translation's Markdown is used in its language [key].
- C13. Only inline styling: no line or soft breaks, no block or paragraph forms (lists, quotes, code blocks, tables), no images. White space is kept as by
  `inlineOnlyPreservingWhitespace` [key]. The pages of `init(verbatim:)` and `init(_:)` for a `String` do not speak of Markdown ([Text](Text.md) D5).

### Texts inside texts

- C14. `Text("... \(text)")` looks up a key with `%@` at that place and puts the interpolated text there with its own styles [Text] [I.text]. The same holds for an
  `AttributedString` and an `AttributedSubstring`, which keep their attributes where the translation puts them [I.attr] [I.sub].
- C15. `a + b` is a `Text` with the contents of both, in that order; it is deprecated from iOS 26 in favor of interpolation, which lets a translation order the parts [plus].
- C16. `foregroundColor(_:)` sets the color of the text; deprecated at 27.3 [color].

## Declarations

- The new members are in `Sources/SwiftUI/TextContents.swift`.
- `init(_:)` for `AttributedString` is disfavored on the target, so that a literal keeps going to the key initializer.
- The pages show the styles as `static let`; the target declares computed ones. `DateStyle` has explicit requirement witnesses, as `LineStyle` has for equality and hashing.
- The `Value` of each attribute key is taken from the pages' examples (`Font`, `Color`, `LineStyle`) and, for `kern`, `tracking` and `baselineOffset`, is assumed `CGFloat`.
  The pages state no types. The `name` of each key is not documented; U23 has the recorded ones.
- The attribute keys do not conform to the coding protocols the pages list (gaps file).
- The types not transcribed whole, and the types nested in `Text`, are under areas that are not targets: `SwiftUI/TextType`, `SwiftUI/StringInterpolation`, `SwiftUI/AttributeScope`.
- `underline`, `strikethrough` and `kerning` as modifiers of `Text` belong to `SwiftUI/TextModifiers`; a sum or an interpolation here has to keep what they set on a part.
  The target does: a part's own setting wins over the views', and an attribute's line or spacing over both. Parts that come out alike are laid out as one plain
  text, with every text modifier; parts that differ take case, line limit and line spacing (not probed).

## How to observe

- **Size.** As in [Text](Text.md), "How to observe": the test fonts by `Font.custom(_:fixedSize:)` and frames by `GeometryReader`. A string is learned by equal size with
  `Text(verbatim:)` of each candidate in the same face, and candidates of different widths. LiberationSans has proportional digits and italic is not registered, so equal widths
  can leave more than one candidate.
- **The string itself.** Under an accessibility client the hosting view lists one element per text with its label
  ([AccessibilityModifiers](AccessibilityModifiers.md), "Under an accessibility client"). This is the only public way to read the string, so record the label for every content of
  this area, by the means of that area.
- **Styles of parts.** Sizes separate bold, another font, kerning, tracking and baseline offset. Color, underline, strikethrough and background are seen only in pixels:
  solid areas (a background color, a line of an underline) within PROMPT.md §7.6, "Single pixels in a line of an app"; no glyph pixel is sampled (§7.1).
- **Pixel windows.** The oracle drew nothing in a window 36 points high and cut off rows in one 60 high, so pixel records are taken in windows at least 96 high.
- **Lines and faces.** The line strings of a wrapped text are read from background colors behind clear glyphs, one color to a word (`sum_wrapping`). SwiftUI exposes no
  font of a run: the face of a code run is compared by size and by the metrics of candidate faces (`attributed_intent_emphasis`).
- **Locale.** Set `\.locale` explicitly, and record the session's time zone and calendar beside each date.
- **Time.** Fixed dates for `date` and `time`. For the relative styles give a date at a stated distance from now, away from a unit boundary.

## Oracle answers

Probe names are under `SwiftUI/TextContents/`.

- U1: the environment's locale replaces the format's own, `fr_FR` under `de_DE` too (`format_number_locale`, `contents_strings_in_title`).
- U1, time zone: `\.timeZone` moves date styles and a date format into its zone (`date_style_zone`, `format_date_zone`); a written zone replaces the format's own,
  and where none is written the format keeps its own and a date style takes the process's default. `\.calendar` is not declared.
- U2, U3, U4: a formatted value is the format's string, its Markdown marks shown, and the attributed output has the size of the plain one (`format_against_verbatim`,
  `format_markdown_characters`, `format_attributed_output`).
- U5, U13, U31, U32: an interpolated formatted value, date, `Text` or attributed string is `%@`; a translation moves, repeats or omits it, and an interpolated text is
  looked up with its own bundle in the environment's locale (`format_interpolation_key`, `date_style_interpolation_key`, `interpolated_*`).
- U6, U24, U34: texts are equal for equal values, formats, styles and attributes; a sum is equal to a sum of the same grouping only (`format_equality`,
  `date_style_equality`, `attributed_equality`, `sum_equality`). An empty attributed string is 0 by 14 (`attributed_empty_and_breaks`).
- U7: `date` is the long form, `time` the short one with U+202F before PM under `en_US` (`date_style_date_forms`, `date_style_time_forms`). They are those of
  `DateFormatter`: 07:05 is "07:05" under `it_IT`, `nl_NL` and `zh_CN`, "7:05" under `es_ES` (`date_and_time_styles_in_more_locales`).
- U8: `relative` shows the largest unit that is not zero and the next one even at zero, short, truncated, without a direction: "1 min, 0 sec", "2 hr, 23 min"
  (`date_style_relative`, `date_style_updates`). Beside days a zero hour is not shown: "1 day", "17 days" (`date_style_unit_boundaries`).
  A zero second unit beside hours, months or years is not recorded ([gaps file](../../known-gaps/SwiftUI/TextContents.md)).
  Years and months are counted by the calendar from the shown date to now, so that of two dates equally far ahead and back the lengths of different months count
  (`date_style_relative_two_units`, which for months and days records whether the string is that count, since the numbers change with
  the day of the run; it asks only for dates whose day of the month is 28 or less).
- U9: `offset` shows one full unit, "−2 hours" for a date ahead (U+2212) and "+5 seconds" for one past; "+0 seconds" at the date (`date_style_offset`, the titles).
- U10: `timer` counts down to and up from the date without a sign, "m:ss" under an hour, else "h:mm:ss" past a day too (`date_style_timer`).
- U11, U12: the strings change with the clock while `body` is not evaluated, and take their own width only (`date_style_updates`, `date_style_offered_width`).
- U14: the attribute's font wins; `bold()` and `fontWeight` of the text reach a run with its own font (`attributed_font_precedence`, `attributed_weight_on_own_font`).
- U15: a line is as high as the greatest ascent and descent of its runs, a baseline offset counted (`attributed_line_metrics`).
- U16: `kern` and `tracking` add to every character, the last too; `tracking` replaces `kern` (`attributed_kern_and_tracking`).
- A line keeps room for a shifted run where it would stand unshifted, a lone one too. `Text.tracking(_:)` replaces an attribute's `kern` and `Text.kerning(_:)` does
  not; an attribute's `tracking` or `baselineOffset` wins over the modifier; a part's modifier wins over the whole's (`attributed_spacing_against_modifiers`).
- Under `lineLimit(1)` a text of several styles is cut in the middle as a plain one is (`styled_parts_under_line_limit`).
- U17 (in part): emphasis is the italic face, strong emphasis the bold one, code a fixed-width face (`markdown_emphasis`). In a registered font a code run has the metrics of
  Menlo at the font's size (at 20 points ascender 18.564453, descender 4.716797, advance 12.041016); in the system font it is the system monospaced face
  (`attributed_intent_emphasis`, `markdown_emphasis`). The target lays a code run out with Menlo's metrics and draws its glyphs with its own monospaced face.
- A character a registered font lacks, U+202F before PM in BIZUDGothic, comes from Menlo and takes its advance (`CoreText/Typesetter/fallback_narrow_no_break_space`,
  `date_style_time_forms`); the target adds that advance for U+202F only, and other fallbacks keep the face Nashi finds.
- U22 (in part): at 40 points in LiberationSans an underline is the rows 39 to 41, and at 20 points row 20. A pattern repeats from the line's start in units of the
  thickness rounded to a pixel: dot 3 on 3 off, dash 10 and 5, dash-dot 10, 3, 3, 3, dash-dot-dot 10, 3, 3, 3, 3, 3 (`attributed_line_patterns`); spaces alone take no line.
  The target centers an underline its thickness below the font's offset and starts it on a whole point, which gives those rows (`attributed_underline_line`).
- U23: the names are `SwiftUI.` with `Font`, `ForegroundColor`, `BackgroundColor`, `StrikethroughStyle`, `UnderlineStyle`, `Kern`, `Tracking`, `BaselineOffset`
  (`attribute_names`, `attribute_values_read_back`).
- U35, U37: each text is one element whatever it is made of, its label the characters shown without marks (an image description by itself); a link in a text adds no
  element and no trait, and differing styles change nothing. The traits are static text (`Tests/TextContentsApp/recorded-trees.json`).
- U36: the label is the string shown, the timer's too; the `relative`, `offset` and `timer` styles add `updatesFrequently` (the same recording). The target lists a
  screen that holds texts alone without any accessibility modifier, as the recording does.
- `Text.LineStyle(nsUnderlineStyle:)` is nil for no bits and with the thick, double or by-word bit; a pattern without the single bit and bits it does not name make a
  style equal to none of the others (`line_style_from_underline_style`).
- The date styles encode as `{"storage": n}`: time 0, date 1, relative 2, offset 3, timer 4 (`date_style_coding`).
- U25, U26, U27, U28: emphasis, strikethrough, code, links and image descriptions are styled or shown without marks; block marks, inline HTML, escapes and unmatched
  marks stand as written, entities are read, white space is kept; a bare URL or address takes no other size; only the key or translation is read as Markdown, never an
  argument, a `String` variable or `verbatim:` (`markdown_*`).
- A mark on part of a link's label shows nothing, "[tide **chart**](…)"; one around the link applies to it (`markdown_styled_link_labels`). The target keeps a mark
  that covers the whole label inside the brackets.
- U30: what a part sets wins over the whole's (`nested_style_precedence`, `sum_foreground_colors`).
- U33: a sum wraps and kerns as the one string (`sum_wrapping`): words fill each line in turn, a short last word stays alone after two or more full lines, and the width
  is not more than the proposal when only a line's trailing space passes it.

The target numbers a format's specifiers in the order of the source before it reads the Markdown, so that one in a link's destination, which is not shown, still takes
its argument. `markdown_links` holds one: its size matches both "open item 2" and "open item 1", which are as wide as each other in both faces, so the golden does
not show which value stands there (U25a).

## Painted texts

The target's own, with nothing an app can observe: a `Text` in one view keeps the picture of its glyphs while its
lines, their frames, its fonts, colors, lines under or through them and pixel size stay as they are, and paints it
again when one of them changes (`UIKitTests.SwiftUIAppSceneTests/testUnchangedTextIsPaintedOnce` counts the
paintings). CoreGraphics likewise keeps the coverage of the tiles of a filled path, by what the rasterizer is given
(`UIKitTests.UIKitImportTests/testRepeatedOutlineIsRasterizedOnce`).

## Unspecified: confirm with a probe

Where a set of outputs follows no rule (the words of a date style per locale), the values probed are only samples of a domain that the probes do not record whole; the target
takes the general forms from the locale data of ICU and Foundation, and the probes settle which form.

### Formatted values

- U1. The locale: with `\.locale` `de_DE` and a style that has no locale of its own (`.number`), is the output German or the session's; with a style that set `.locale(fr_FR)` under
  `\.locale` `de_DE`, which of the two wins. Same for the time zone against `\.timeZone` and the calendar against `\.calendar`.
- U2. `Text(value, format:)` against `Text(verbatim: format.format(value))` for `.number`, `.percent`, `.currency(code:)`, `.dateTime` and a list: equal size and label.
- U3. Markdown characters in a formatted string (`**`): shown as they are, or styled.
- U4. The `attributed` styles: which attributes of the output change the size (none expected for number and date fields).
- U5. `"\(value, format:)"`: the key (`%@`), found by a table that maps `"n %@"` and `"n %lld"` to texts of different widths.
- U6. `Text(a, format:) == Text(a, format:)`, and against the verbatim string.

### Date styles

- U7. `date` and `time` under `en_US`, `de_DE`, `ja_JP`: which form (long, medium, short), with or without a space before AM/PM, narrow no-break spaces included.
- U8. `relative`: the units for distances of 5 s, 90 s, 2 h 23 min, 3 days, 13 months; past against future (a word or a sign, or none); two units or one; rounding or truncating.
- U9. `offset`: the sign for past and future, the unit chosen, zero.
- U10. `timer`: a date in the past against one in the future (counting up, down or absolute value); leading zeros; over 24 hours.
- U11. Updates: after the clock advances 1 s and 61 s with no state change, whether the label of `relative`, `offset` and `timer` changes, how often, and whether any `body`
  is evaluated again.
- U12. Width: whether `relative`, `offset` and `timer` in an app take only their string's width or the width offered (C5), and whether their digits are monospaced.
- U13. `"In \(date, style: .time)"`: the key, and the equality of `DateStyle` values.

### Attributed strings

- U14. `font` on one run against the text's `.font` and the environment's: which wins (C6 says the attribute), and whether a `bold()` or `fontWeight` of the text still reaches a run
  that has a font of its own.
- U15. Line height and baseline of a line with runs of two sizes, and with a `baselineOffset` above and below: height of the line, and `firstTextBaseline`.
- U16. `kern` and `tracking` 2 on `n` characters: the added width is `n` or `n - 1` times 2; both set on one run; ligatures with each.
- U17. `inlinePresentationIntent`: emphasized (italic face, or a slanted one for a custom family without italic), strongly emphasized in a family with and without a bold face,
  code (which monospaced font, its size), inline HTML and block HTML (shown, hidden or source), line and soft break.
- U18. A link's color with and without `tint`, its underline, and a tap on it: the call of `openURL` with the URL, and what a tap beside it does.
- U19. UIKit attributes on a string shown by `Text` (`uiKit.foregroundColor`): honored when no SwiftUI one is set.
- U20. A paragraph style or an alignment attribute: ignored or honored.
- U21. `backgroundColor`: the area filled, by line height or glyph box, including across a wrap and trailing spaces.
- U22. Underline and strikethrough: the line's y position and thickness, the color with `nil`, the patterns.
- U23. The `name` of each SwiftUI key, seen in the string description of an attributed string; the types of the `Value`s (compile probes).
- U24. An empty attributed string; one with line breaks; `==` of two texts of equal content and of different attributes.

### Markdown

- U25. In a literal: `**b**`, `_i_`, `***bi***`, `~~s~~`, `` `c` ``, `[t](url)`, a bare URL or e-mail address (made a link or not), an escaped `\*`, unmatched `**`, `# h`, `- item`,
  `![i](url)`, `<b>x</b>`, entities such as `&amp;`: label and width, each against the candidates.
- U26. An interpolated `String` holding Markdown inside a styled literal (`"**\(name)**"` with name `a_b_c` or `**x**`): the literal's styles apply around it, and whether the value's
  own marks are shown as they are.
- U27. A `String` variable and `verbatim:` with marks: shown as they are.
- U28. Markdown characters that come from a number or a formatted value.
- U25a. An interpolation in the destination of a link (`[open](https://example.com/\(1)) item \(2)`): whether the text after the link shows the second value (`markdown_links`).
- U29. A literal inside `Button`, `Label` and `navigationTitle`: styled or not.

### Texts inside texts and sums

- U30. Precedence in `"\(Text("a").bold()) b".font(...)`, and in `(a + b).bold().foregroundStyle(...)`: the part's own style or the whole's wins.
- U31. The key of an interpolated `Text` and `AttributedString` (`%@`), a translation that moves it, repeats it or omits it; positional specifiers.
- U32. An interpolated `Text` that is itself localized or holds an interpolation: looked up with which locale, table and bundle.
- U33. A sum of 3 texts that wraps: line breaks across the boundary of parts, against one string; and whether kerning joins across parts.
- U34. `a + b == c + d` for equal content, and for another grouping.

### Accessibility

- U35. The label of each content above: plain characters without marks; a sum or interpolation gives one element or several; a link gives one more element or a `link` trait.
- U36. The label of a date style and of a number against the string shown (spoken forms such as "2 hours, 23 minutes" for a timer, or the same characters).
- U37. The traits and label of a `Text` whose parts have different styles.

## Not probed

- Whether a bare URL or address is made a link (it has the size of plain text either way); the target makes none. Weeks in `relative` and `offset`; the target counts days. A zero second unit of `relative` other
  than "0 sec" after minutes and "0 hr" after days: the target drops it beside years, months and days and keeps it beside hours ("2 hr, 0 min"); `relative` at
  2 hours, 1 year and 3 months would settle it. Head truncation and `minimumScaleFactor` of a text of several styles. A mark that covers a whole link label
  from inside it, "[**chart**](…)". Where the underline and strikethrough lie in other fonts and at sizes other than 20 and 40
  points; the target takes the font's underline metrics, and half the x-height for a strikethrough. A character other than U+202F that a registered font lacks.
- A probe runs in a host window without an accessibility client, so no probe reads a label. The public probes learn a string by the size of the text against
  candidate strings, and read it from the title of a navigation bar given `navigationTitle("\(text)")`; the labels come from the app recording.
- A tap on a link and the call of `openURL` (U18): a probe cannot send a touch.
- Glyph pixels, and so the color of a link's letters; a part's color is read from its underline.
