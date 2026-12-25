<!-- SPDX-License-Identifier: Apache-2.0 -->
# Japanese text in the system font

What the system font does for a string with kana and kanji, and what the target does in its place.

## Sources

Read 2026-12-22.

- `UIFont`: https://developer.apple.com/documentation/uikit/uifont
- `lineHeight`: https://developer.apple.com/documentation/uikit/uifont/lineheight
- `NSString.size(withAttributes:)`: https://developer.apple.com/documentation/foundation/nsstring/size(withattributes:)
- `CTFontCreateForString`, which documents that another face can serve characters a font lacks:
  https://developer.apple.com/documentation/coretext/ctfontcreateforstring(_:_:_:)
- `CTLineGetTypographicBounds`: https://developer.apple.com/documentation/coretext/ctlinegettypographicbounds(_:_:_:_:)

The metrics of a `UIFont` are properties of the font and take no string. The pages do not say which face serves Japanese
text, nor whether such a face changes the measured height of a line.

## Oracle answers

From the goldens of the `japanese_*` probes of `UIKit/SystemFont`. Sizes are in points.

- A1. `ascender`, `descender`, `lineHeight` and `leading` of the system font and of the preferred fonts do not depend on
  the strings, and the height `NSString.size(withAttributes:)` gives for the kana, kanji and mixed strings is the Latin
  string's, the font's `lineHeight` (`japanese_system_17`: 20.287109; `japanese_preferred_body`).
- A2. Kana in the system font are narrower than one em, by an amount that is not the same at every size: the eight kana
  are 91.15374 at 12, 129.009637 at 17 and 256.646168 at 34. The six kanji are 71.509728, 101.107004 and 193.263158. Regular
  and bold give the same kana and kanji widths (`japanese_system_*`, `japanese_bold_system_*`).
- A3. At 17, five half-width katakana are 40.686095, four punctuation marks 67.404669 and three full-width Latin letters
  50.553502 (`japanese_halfwidth_katakana`, `japanese_punctuation_marks`, `japanese_fullwidth_latin`).
- A4. `CTFontCreateWithName` with a name that finds no font gives Helvetica, not the system font: PostScript name
  `Helvetica`, ascent 13.090332, descent 3.909668 and leading 0 at 17 (`japanese_ctline_17`).
- A5. In a `CTLine` of that font, kana and kanji advance by one em. The typographic bounds are those of the faces that
  serve the line, each of ascent, descent and leading the largest among them, and the line's own font counts only where it
  serves a character. At 17 the kana line has 14.96, 2.04 and 8.5, the kanji line 18.02, 5.78 and 0, and the mixed line
  18.02, 5.78 and 8.5 (`japanese_ctline_*`).

## Probes

Under `conformance/probes/UIKit/SystemFont/`, so compared with the `SystemFont/` tolerances. The strings are "Tokyo",
"ひらがなカタカナ", "東京都渋谷区" and "Tokyo 東京のかな".

- `japanese_system_<size>` and `japanese_bold_system_<size>` at 12, 17 and 34, and `japanese_preferred_<style>` for body,
  headline and caption1: the font's `ascender`, `descender`, `lineHeight` and `leading`, and the size of each string.
- `japanese_ctline_<size>` at 12, 17 and 34: the `CTFont` of a name that finds no font, its PostScript name, ascent,
  descent and leading, and the typographic bounds of a `CTLine` of each string.
- `japanese_halfwidth_katakana`, `japanese_punctuation_marks` and `japanese_fullwidth_latin`: sizes at 17.

The holdout covers the regular and bold system factories, the `CTFont` with its lines, and the widths of the three other
character classes, with other sizes and strings. It has no preferred font.

## Advance probes (no oracle answer yet)

The probes `japanese_advance_*` ask how the advance depends on the character, the size and the weight. Widths are
recorded unrounded as text measurements under keys that name the string and the size, so they compare with the
`SystemFont/` tolerances while the golden keeps the exact value. The rule for each class of character is fitted on some
sizes of the sweeps and checked on the others. No holdout probe covers them. Where runs, sweeps and
fractional sizes need one hiragana, it is ぬ.

Under `UIKit/SystemFont/`, with `NSString.size(withAttributes:)` unless said otherwise:

- `chars_hiragana`, `chars_katakana`, `chars_kanji`, `chars_marks`: single characters at 12, 17, 34 and 60, regular.
- `sweep_*` (hiragana, katakana, small kana and long vowel mark, kanji, punctuation, brackets, full-width Latin,
  half-width katakana): every whole size from 10 to 60, a character alone, ten copies of it and five different ones.
- `fractional_small`, `_middle`, `_large`: sizes that are no whole number between 10.25 and 59.9.
- `weight_medium`, `_semibold`, `_bold`: even sizes from 10 to 60 and 11, 17 and 23; `weight_nine`: the nine weights at
  17 and 34.
- `neighbour_classes`, `neighbour_punctuation`, `neighbour_latin`: pairs and runs beside their parts, regular and bold.
- `wrap_label` (`UILabel.sizeThatFits`), `wrap_bounding_rect`: three strings at five widths, line count and size.
- `line_carets`: typographic width and every caret offset of a `CTLine` with the system `UIFont`.

Under `SwiftUI/SystemFont/`: `text_sizes`, `text_weights`, `text_styles` and `text_wrapped` record the size of a `Text`.
The line count of a wrapped `Text` is its height over that of a one-line `Text` of the same font.

## The target

The face is BIZ UDGothic (ADR-0295); this is a choice of Nashi's, not an observation. Where it differs from A2, A4 and A5
is listed in [the gaps of SystemFont](../../known-gaps/UIKit/SystemFont.md).

- The system font (`UIFont`'s system factories and text styles, SwiftUI's system `Font`), and a `CTFont` whose name finds
  no registered font, which on the simulator is Helvetica and not the system font (A4) and takes the same faces here with
  Helvetica's names and vertical metrics ([NamedSystemFonts](../SwiftUI/NamedSystemFonts.md) R5), draws each character with Liberation Sans if it has it, else with BIZ UDGothic. A SwiftUI named font
  goes to its own face, then Liberation Sans, then BIZ UDGothic. A `UIFont` or `CTFont` by name does not cascade.
- Semibold and heavier weights take BIZ UDGothic Bold, the others Regular; a `CTFont` takes Regular.
- A width is the sum of the widths of the runs, each shaped in its own face. No kerning or shaping crosses two faces.
- `ascender`, `descender`, `leading`, `lineHeight` and the height of measured text stay those of the Latin face (A1).
- `CTLineGetTypographicBounds` takes ascent, descent and leading from the faces that serve the line (A5). Frames of a
  `CTFramesetter` keep the line spacing of the font. A5 is the record of that same call, a `CTFont` by an unknown name;
  it says nothing of a `CTFont` of the system font, for which the target has no constructor.
- The faces are the ones `nashi build` stages, or those `NASHI_SYSTEM_FONT_JAPANESE_REGULAR` and
  `NASHI_SYSTEM_FONT_JAPANESE_BOLD` name.

## Ended the process

No precondition of Apple's. A character that no face of the cascade has reaches `nashiUnimplemented` with the member that
measures or draws it; `UILabel` drawing instead draws the Latin face's missing glyph.

## Not probed

Each would be settled by one record on the simulator.

- The `CTFont` of the system font itself: the probes made a font by an unknown name, which is Helvetica (A4). Its values
  would be settled by the same records of `CTFontCreateUIFontForLanguage(.system, 17, nil)`.
- The line spacing of a `CTFramesetter` and the height of SwiftUI `Text` for Japanese strings.
- Japanese text in weights other than regular and bold, and in an italic system font.
- Which face serves each character: the public values above are sizes and metrics only.
- Characters that BIZ UDGothic lacks, such as Hangul and emoji.
