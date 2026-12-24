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
- The SwiftUI attributes `alignment`, `lineHeight`, `adaptiveImageGlyph` and `accessibility`, and the `uiKit`, `accessibility` and `appKit` scopes of attributed strings.
- The coding conformances (`DecodableAttributedStringKey`, `EncodableAttributedStringKey`) of the SwiftUI keys: an attributed string that holds them is not coded.
- `AttributedString(markdown:)` and its options are Foundation's and trap ([AttributedString](../../spec/Foundation/AttributedString.md), "Markdown").

- Line styles with a pattern trap where a line would be drawn. A gradient over text with a colored part traps.
- A bare URL or e-mail address in a literal is not made a link.
- A tap on a link traps as `OpenURLAction.callAsFunction(_:)`; `openURL` and `OpenURLAction` are not declared.

## Probes left failing

All are public probes under `conformance/probes/SwiftUI/TextContents/`.

### Waiting for a declaration

| Probe | Waits for |
|---|---|
| `attributed_intent_emphasis`, `attributed_intent_html_and_breaks` | `InlinePresentationIntent` and `inlinePresentationIntent` ([AttributedString](../../spec/Foundation/AttributedString.md)) |
| `format_date_zone`, `date_style_zone` | `EnvironmentValues.timeZone` |
| `markdown_in_button_and_label` | `Label`, and the title initializers of `Button` for these arguments |

### Differences

| Probe | Oracle | Target | What could settle it |
|---|---|---|---|
| `attributed_background_area`, `attributed_strikethrough_line`, `attributed_underline_line` | in a window 36 points high nothing is drawn; in one 60 high the rows 0 to 41 of two lines | content stands half the window's height lower: a window lower than the top safe area is laid out differently (the hosting view's safe area, not this area's) | the same pixels in windows at least 96 points high; the frames of content that ignores the safe area in low windows |
| `attributed_uikit_attributes`, `attributed_paragraph_style` | UIKit's font and background attributes of a bridged `NSAttributedString` show | `AttributedString(NSAttributedString)` keeps Foundation's attributes only; UIKit's scope is not declared. Both probes also draw in low windows (above) | the UIKit attribute scope (Foundation's and UIKit's areas) |
| `format_number_locale`, `date_style_time_forms`, `date_style_interpolation_key` | U+202F in BIZUDGothic at 20 points advances 12.33 | 4.33, from the system face Nashi falls back to | the face and advance the oracle uses for characters a registered font lacks |
| `markdown_emphasis` (`code.0` alone) | a code run in LiberationSans at 20 points is 23.33 high | 24, the system monospaced face; the target has no face with the recorded metrics | the name, ascender, descender, leading and advance of the font of a code run |
| `sum_wrapping` (`width60`, `width110`) | widths 60 and 110, the proposals, for the sum and the one string alike | 58 and 80.33, for both alike: the target moves a word down to a short last line, and does not clamp a line's trailing space ([Text](Text.md) gap on wrapping) | the lines of three and more words of different widths under a narrow proposal |

### Recordings asked for and not yet answered

The oracle has not recorded these since the probes changed: the pixel records of the probes above in windows 96 points high; the line strings of narrow wrapped texts
(`sum_wrapping`); the metrics of a code run and of candidate faces (`attributed_intent_emphasis`, which waits for `InlinePresentationIntent`); the rows of each line
pattern (`attributed_line_patterns`); U+202F (`CoreText/Typesetter/fallback_narrow_no_break_space`); and content ignoring the safe area in low windows
(`SwiftUI/Layout/ignored_safe_area_low_window`).

## Cannot be observed

- The accessibility label of a text in a probe, which runs without an accessibility client.
- A tap on a link.
- The pixels of glyphs, and so an italic or colored part by its pixels (PROMPT.md §7.1).
- The whole set of words of the date styles over locales and dates.
