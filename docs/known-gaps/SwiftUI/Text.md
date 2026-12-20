<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Text

The behavior this area covers is in [the memo](../../spec/SwiftUI/Text.md). The following is not covered. Unless marked "declared", the name has no
declaration on the target. "Declared" here means that it traps when used. Page: https://developer.apple.com/documentation/swiftui/text, read 2026-12-20.

## Left out by the item's goal

- Styled runs: Markdown in a localized string or key, which [the page of the initializer](https://developer.apple.com/documentation/swiftui/text/init(_:tablename:bundle:comment:)) says is
  styled; concatenation with `+`; interpolation of a `Text` or an `Image` into a key.
- Attributed strings: `Text.init(_:)` for `AttributedString`, the interpolation of `AttributedString` and `AttributedSubstring`, `Text.customAttribute(_:)`, and the SwiftUI attribute scope.
- Truncation modes: `truncationMode(_:)`, `Text.TruncationMode`, `lineLimit` in all its forms, `allowsTightening(_:)`, `minimumScaleFactor(_:)`, and the default truncation of text in
  too little height.
- Dynamic type sizes: content size categories other than the default, `dynamicTypeSize`, `Font.custom(_:size:)` and `custom(_:size:relativeTo:)`, which scale with them.

## Not named by the goal

- Formatted content: `Text.init(_:style:)`, `init(_:format:)`, `init(_:formatter:)`, `init(timerInterval:pauseTime:countsDown:showsHours:)`, and the interpolations with `format:`, `formatter:`,
  `style:`, `timerInterval:` and `accessibilityName:`.
- `Text` from a `LocalizedStringResource`.
- `Text` modifiers: `bold(_:)`, `italic`, `underline`, `strikethrough`, `kerning`, `tracking`, `baselineOffset`, `monospaced`, `monospacedDigit`, `fontDesign`, `fontWidth`, `foregroundStyle`, `foregroundColor`,
  `textScale`, `textVariant`, `typesettingLanguage`, and those for speech and accessibility.
- The same modifiers on `View`, with `View.bold(_:)` and `View.fontWeight(_:)`; also `lineSpacing`, `textCase` and `fixedSize`.
- `Font`: `system(...)` in all forms, `init(_:)` from a `CTFont`, `italic`, small capitals, monospaced, `width`, `leading`, `pointSize`, `scaled`, `resolve(in:)`, `Font.default` (iOS 26.0), and the nested types `Design`,
  `TextStyle`, `Width`, `Leading`, `Context` and `Resolved`.
- `Font.Weight`: `ultraLight`, `thin`, `medium`, `heavy` and `black`.
- `Text.Layout`, `LayoutKey`, `Case`, `DateStyle`, `LineStyle`, `Scale`, `AlignmentStrategy` and `WritingDirectionStrategy`.

The entries of `Text`, `Font`, `Font.Weight` and `LocalizedStringKey.StringInterpolation` are under `SwiftUI/TextType`, `SwiftUI/Font` and `SwiftUI/StringInterpolation`, which are not target areas,
with `membersTranscribed` false. What is missing stays so until these areas are queued.

## Cannot be observed

- Where each line lies under `multilineTextAlignment`: the frame of the text does not change, and PROMPT.md §7.1 allows no sampling of glyphs. The target `test_swiftui_text_line_alignment` verifies the computed line origins for all three alignments and both layout directions. Oracle line positions remain unverified.
- A string catalog compiled by Xcode: the oracle's host has no resource build ([Resources](../nashi/Resources.md)). Probes look strings up in a bundle of `.strings` tables that they write themselves. The target `test_build_compiles_asset_and_string_catalogs` verifies localized interpolated Text sizing from compiled catalog resources in English and German.
  Plural and device variants of a catalog are refused by Nashi's resource build.
- Widths of text in the system font: the target has another font. They are judged by the tolerance of `SystemFont/` ([SystemFont](../UIKit/SystemFont.md)).

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: a text whose string is its own measured size.
- Non-finite and degenerate input: a font size of zero, below zero, NaN or infinity; a negative, NaN or infinite width; strings of extreme length.

## Signatures that differ

`appendInterpolation(_:)` for a value and `appendInterpolation(_:specifier:)` omit the constraint `_FormatSpecifiable` ([SignatureTypesInventory](SignatureTypesInventory.md)).
Its requirements and conforming types have no documentation.

## Public probe observations pending resolution

The last target Text run reported 41/45 passing.

- `custom_bold`: the oracle records only `testFontAvailable: false`. The target registers the two faces and records mounted frames, counts and a snapshot. A successful oracle setup is needed to compare the bold-face behavior.
- `environment_defaults`: the oracle records the mounted font as nil and alignment as leading. The target traps at the setup's `View.onAppear(perform:)`. Observation through an implemented entry point or the appearance lifecycle item is needed.
- `height_constraint` (default truncation, outside the goal): the oracle records a 50-by-40-point inner frame at a 45-point proposed height. The target measures the two fitting lines as 30 by 40, without truncation markers. The golden remains unchanged.

- `number_locale`: the exact-width English and German samples agree with the oracle. French grouping crosses into the system fallback face because the registered custom face lacks the grouping glyph. The oracle records a width of 246.333333, and the target now completes measurement with a width of 222.333333. The comparison needs a face covering the grouping glyph or a fallback-font measurement with an appropriate tolerance.

See [SystemFont](SystemFont.md) for the additional system-font probe results.
