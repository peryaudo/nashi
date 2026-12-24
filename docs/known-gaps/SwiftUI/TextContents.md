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

## Probes waiting for a declaration

These public probes under `conformance/probes/SwiftUI/TextContents/` do not build for the target.

| Probe | Waits for |
|---|---|
| `attributed_intent_emphasis`, `attributed_intent_html_and_breaks` | `InlinePresentationIntent` and `inlinePresentationIntent` ([AttributedString](../../spec/Foundation/AttributedString.md)) |
| `format_date_zone`, `date_style_zone` | `EnvironmentValues.timeZone` |
| `markdown_in_button_and_label` | `Label`, and the title initializers of `Button` for these arguments |

## Cannot be observed

- The accessibility label of a text in a probe, which runs without an accessibility client.
- A tap on a link.
- The pixels of glyphs, and so an italic or colored part by its pixels (PROMPT.md §7.1).
- The whole set of words of the date styles over locales and dates.
