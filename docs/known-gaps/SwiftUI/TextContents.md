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

## Cannot be observed

- The pixels of glyphs, and so an italic or colored part by its pixels (PROMPT.md §7.1).
- The whole set of words of the date styles over locales and dates.
