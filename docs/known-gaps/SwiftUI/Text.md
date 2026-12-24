<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Text

The behavior this area covers is in [the memo](../../spec/SwiftUI/Text.md). The following is not covered. Unless marked "declared", the name has no
declaration on the target. "Declared" here means that it traps when used. Page: https://developer.apple.com/documentation/swiftui/text, read 2026-12-20.

## Left out by the item's goal

Line limits, truncation, scaling, `fixedSize`, `textCase`, `kerning`, underline and strikethrough have since been declared under
[TextModifiers](TextModifiers.md).

- Styled runs: Markdown in a localized string or key, which [the page of the initializer](https://developer.apple.com/documentation/swiftui/text/init(_:tablename:bundle:comment:)) says is
  styled; concatenation with `+`; interpolation of a `Text` or an `Image` into a key.
- Attributed strings: `Text.init(_:)` for `AttributedString`, the interpolation of `AttributedString` and `AttributedSubstring`, `Text.customAttribute(_:)`, and the SwiftUI attribute scope.
- Truncation modes: `truncationMode(_:)`, `Text.TruncationMode`, `lineLimit` in all its forms, `allowsTightening(_:)`, `minimumScaleFactor(_:)`, and the default truncation of text in
  too little height.
- Dynamic type sizes: content size categories other than the default, `dynamicTypeSize`, `Font.custom(_:size:)` and `custom(_:size:relativeTo:)`, which scale with them.

## Not named by the goal

- Glyph rasterization: the target rasterizes no glyphs of a mounted `Text`. It allocates the measured layout space, which contains no visible text. `multilineTextAlignment` reaches only the computed line rectangles used to determine the text's bounds; visible lines are not drawn.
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

- Where visible lines lie under `multilineTextAlignment`: PROMPT.md §7.1 allows no sampling of glyphs. The target `test_swiftui_text_line_alignment` verifies only the computed line rectangles for all three alignments and both layout directions. Glyph placement and rasterization remain unimplemented, and oracle line positions remain unverified.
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

## Open questions

The set of probes of the item is closed. The public goldens do not settle the following; each names the inputs that would.

- Wrapping: when the space at a break counts in the width under each alignment, and whether a paragraph after a line break moves a word down
  as a text of its own does (the target does). Inputs: the two-line cases of the memo under the three alignments, and after a line break.
- The face that `bold()` selects for a custom font: the two registered faces have equal advances. Input: a family whose bold face has other advances.
- The fallback face for an unknown font name.
- `Bool` interpolation in a locale other than English, and a `Character` of several scalars.
- `specifier:` for `Bool` and `Character`.
- Body evaluation for a view storing a Text value across unrelated parent updates that preserve its text and inherited environment. Inputs: two successive unrelated state changes with equal Text inputs; record the child's body counts.
- Markdown in a looked-up string or key: whether it is styled in the measured size.

## Public probe results and remaining gaps

`wrap_short_end_spaced_mark`, `wrap_short_end_wider_word` and `wrap_short_end_two_words` break their lines as recorded and differ by up to
1/3 point in the ink boxes (PROMPT.md §7.6, "Single pixels in a line of an app").

The final target Text run reported 52/53 passing. The four Bool and Character runtime probes pass, as do the previously failing `custom_bold`, `environment_defaults` and `number_locale`.

- `height_constraint` (default truncation, outside the goal): the oracle records a 50-by-40-point inner frame at a 45-point proposed height. The target measures the two fitting lines as 30 by 40. The golden remains unchanged.
- Direct Bool and Character interpolation is implemented with the `%@` format and string arguments from the runtime observations. Alternate explicit `specifier:` conversions for these two types remain unobserved.

See [SystemFont](SystemFont.md) for the additional system-font probe results.

- Review finding open, not verified against the oracle: `Sources/UIKit/UIFont.swift`:222: The line height and frame of SwiftUI Text in a named font with nonzero leading (for example LiberationSans-Bold through Font.custom) are not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIFont.swift`:184: `Text` in `Font.custom(_:fixedSize:)` with a registered face that has a line gap (Liberation Sans), one and several lines: the line height is not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Fonts.swift`:274: Text("a").bold(false) inside a view with .fontWeight(.heavy): the target drops the view's weight and draws the regular face.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Fonts.swift`:326: View.fontWeight(_:) on Text and on TextField: only its effect on symbol images is recorded, and the target ignores it on TextField.

- `LazyVStack` is here only as far as the stack spacing needs it. `pinnedViews` other than the empty set and `PinnedScrollableViews.sectionHeaders` and
  `sectionFooters` trap with their names; lazy mounting, pinned headers and the cases under "Not probed in `LazyVStack`" in the memo are open.
- Open, not verified against the oracle: the default distances beside a text inside a frame that constrains its height (`frame(height:)`, `minHeight`, `maxHeight`). The target drops them.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Modifiers.swift`:193: `VStack` default spacing between two `Text`s when one is inside `frame(width:)`, `frame(maxWidth:)` or `frame(minWidth:)`, and between a `Text` in `frame(maxWidth:)`, `frame(minWidth:)` or `frame(idealHeight:)` and a view that is no text.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Modifiers.swift`:193: `VStack` default spacing between an `HStack` of only `Text`s, one or more of them inside `frame(width:)` or `frame(maxWidth:)`, and another such row or a `Text`.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/LazyStacks.swift`:9: The raw type of `PinnedScrollableViews` (`rawValue`, `init(rawValue:)`); the target takes `UInt32`.

`default_spacing_beside_named_font` fails in its three `LiberationSans` cases. The probe does not register that face, so
the oracle drew its face for an unknown name (ascender 0.77, cap height 0.717 of the size; at 20 points the space is 6.60
above and 7.65 below) and the target its system fallback (7.49 and 12.44). The three `BIZUDGothic-Regular` cases agree.
It waits for the fallback face of an unknown name, named above, or for the probe to register the face.