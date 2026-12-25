<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/TextContents

The behavior this area covers is in [the memo](../../spec/SwiftUI/TextContents.md). The following is not covered. Unless marked "declared", the name has no declaration on the
target. "Declared" here means that it traps when used.

## Members beside the item's goal

- `Text.init(_:formatter:)` and the interpolation with `formatter:`.
- `Text.init(timerInterval:pauseTime:countsDown:showsHours:)`, its interpolation, the initializers and interpolations for `ClosedRange<Date>` and `DateInterval`,
  `TimeDataSource` formats, `Text.SystemFormatStyle`.
- Interpolation of an `Image`, of a `LocalizedStringResource`, and `appendInterpolation(accessibilityName:)`. `Text` from a `LocalizedStringResource`.
- `Text.accessibilityLabel(_:)`, `accessibilityHeading(_:)`, `accessibilityTextContentType(_:)` and the speech modifiers.
- `Text.customAttribute(_:)`, `TextAttribute`, `Text.Layout`, `attributedTextFormattingDefinition(_:)`, `typesettingLanguage`.
- `View.foregroundColor(_:)`.
- `EnvironmentValues.calendar`: a date style and a date format cannot be given a calendar by the environment.
- The SwiftUI attributes `alignment`, `lineHeight`, `adaptiveImageGlyph` and `accessibility`, and the `uiKit`, `accessibility` and `appKit` scopes of attributed strings.
- The coding conformances (`DecodableAttributedStringKey`, `EncodableAttributedStringKey`) of the SwiftUI keys: an attributed string that holds them is not coded.
- `AttributedString(markdown:)` and its options are Foundation's and trap ([AttributedString](../../spec/Foundation/AttributedString.md), "Markdown").

- A line style whose pattern is none of the five traps where it would be drawn. A gradient over text with a colored part traps, and so does a text in a sum or interpolation whose gradient, or paint
  under a gradient, differs from the whole text's (`Text.foregroundStyle(_:) with a gradient on part of a text`).
- A text whose parts differ in style traps where `minimumScaleFactor` would act on it, and under a reserving or ranged
  `lineLimit` of two lines or more. Its underlines and strikethroughs are drawn as an attribute's are, a little apart from where a plain text's are.
- `GraphicsContext` text and a `TextField` prompt draw one style: a text whose parts differ from the whole's style traps there (`GraphicsContext.resolve(_:) with a
  text of several styles`, `TextField prompt with a text of several styles`).
- A bare URL or e-mail address in a literal is not made a link.
- Under an accessibility client, a screen with no accessibility modifier lists its texts only when it holds texts alone; beside controls, images or shapes, in lists,
  and on screens presented over another, it lists nothing.
- A tap on a link traps as `OpenURLAction.callAsFunction(_:)`; `openURL` and `OpenURLAction` are not declared.

## Probes left failing

All are public probes under `conformance/probes/SwiftUI/TextContents/`.

### Waiting for another area

| Probe | Waits for |
|---|---|
| `attributed_intent_emphasis`, `attributed_intent_html_and_breaks` | `InlinePresentationIntent` and `inlinePresentationIntent` ([AttributedString](../../spec/Foundation/AttributedString.md)) |
| `attributed_uikit_attributes`, `attributed_paragraph_style`, `attributed_uikit_line_and_spacing` | UIKit's attribute scope (Foundation's and UIKit's areas): `AttributedString(NSAttributedString)` keeps Foundation's attributes only, so UIKit's font, background, kern, baseline offset, lines and paragraph style of a bridged string do not show |
| `date_and_time_styles_in_more_locales` | a font with Hangul: a navigation title under `ko_KR` cannot be measured (`NSString.size(withAttributes:)`, [UIFontTextStyles](../UIKit/UIFontTextStyles.md)); its other strings match |

### No rule found (PROMPT.md §7.6, "When no rule explains the recordings")

| Probe | Recorded | The target gives | Would settle it |
|---|---|---|---|
| `date_style_relative_other_locales` | under `ja_JP` an `offset` 5 days past is "5日以上" ("−3時間" ahead, and "+5 Tage" under `de_DE`) | "+5日" | past `offset` strings in more locales |

### Single pixels (PROMPT.md §7.6, "Single pixels in a line of an app")

Sizes, line breaks and the runs of color match. These differ only where an edge is antialiased.

| Probe | Largest difference |
|---|---|
| `attributed_background_area` | a background ends one column further (77 against 76) |
| `attributed_line_patterns` | a dash of `dash` and of `dashDotDot` starts one column later |
| `attributed_underline_line` | the alpha of the line's row at 20 points is 1.0 against 0.921569 |
| `attributed_strikethrough_line` | the alpha of the line's middle row is 0.509804 against 0.709804 |
| `attributed_lines_and_fill_over_text_color` | the alpha of a strikethrough's middle row is 0.556863 against 0.721569; at 26 points an underline lies a row lower, 26 to 27 against 25 to 26 |
| `sum_wrapping` | the rows where two lines' backgrounds meet blend differently, so a line is first seen one row later or earlier; a word's edge differs by one column |

## Cannot be observed

- The accessibility label of a text in a probe, which runs without an accessibility client; `Tests/TextContentsApp` records it.
- A tap on a link.
- The pixels of glyphs, and so an italic or colored part by its pixels (PROMPT.md §7.1).
- The whole set of words of the date styles over locales and dates.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TextContents.swift`:814: Right-to-left text with differently styled parts (Text(_:) with Markdown or a sum of texts in Hebrew or Arabic): the visual order of the parts and the place of a link's tap area are not verified.
- Review finding open, not verified against the oracle: `conformance/probes/SwiftUI/TextContents/markdown_links.swift`:1: Text(LocalizedStringKey) with an interpolation inside a Markdown link destination followed by another interpolation, as in [open](https://example.com/\(1)) item \(2): which argument the text after the link shows is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TextContents.swift`:1001: Text modifiers (kerning, underline, strikethrough, lineLimit, lineSpacing, textCase) on a text of differing parts, such as a sum or Markdown with a bold word: the sizes, line breaks and lines drawn are not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TextContents.swift`:250: Text(_:format:) under a written \.timeZone with a date format other than Date.FormatStyle itself (such as .dateTime.hour().attributed, .iso8601 or a verbatim date format): which zone is shown is not verified against the oracle; the target keeps the format's own.
- Open, not verified against the oracle: `Text(_:style: .relative)` whose second unit is zero is recorded only beside minutes ("0 sec" is shown) and days (a zero hour is not shown). For 2 h 0 min 30 s, 1 year 0 months and 3 months 0 days ahead under `en_US` nothing is recorded: the target keeps "0 min" beside hours and shows no zero unit beside years, months and days. The navigation-title strings of these three dates would settle it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TextContents.swift`:1084: A `Text` of styled parts, or a literal with Markdown characters, under a view effect (`scaleEffect`, `rotationEffect`) where its layout rectangle reaches outside the window: what is drawn is not verified against the oracle.
- Disputed probe finding 47535af5b70ca0c0, open: `Text(_:style: .relative)` for a date months and days ahead of now shows numbers that change with the day of the run, so no fixed string is verified. The oracle records, for a date at least 70 days ahead on a day of the month up to 28, that the string is the calendar's month and day count from the date back to now (`date_style_relative_two_units`); the target gives that count. For dates on the 29th, 30th or 31st, where the month counted back to may lack that day, the month and day counts are not verified; the target gives the calendar's count there too. Recordings of that comparison for such dates would settle it.
