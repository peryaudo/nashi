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
- A6. In the system font a Japanese character's advance does not depend on its neighbours: runs and pairs of kana, kanji,
  punctuation, brackets and Latin are the sums of their parts, with no tightening of adjacent punctuation and no space
  between Latin and Japanese (`japanese_advance_neighbour_*`). The one exception recorded is A9.
- A7. Every whole size from 10 to 60 and 28 other sizes follow the advance rule below (`japanese_advance_sweep_*`,
  `japanese_advance_fractional_*`). The weights give the same widths, medium, semibold and bold at every recorded size
  (`japanese_advance_weight_*`), except black at 17: there ten kana are 166.879302 and ten half-width katakana
  84.180817, against 161.262047 and 81.3721 for the other weights; at 34 black is like them.
- A8. `…` is not set as Japanese text: it is 9.65625 at 12 and 13.248047 at 17 (`japanese_advance_chars_marks`).
- A9. A full-width `Ａ` that follows `あ` in one string advances as kana do, not as alone: `あＡ` is 22.788435 at 12
  (`japanese_advance_neighbour_classes`), and so does the `Ａ` of `あア東、「」ＡｱっーA` (`japanese_advance_line_carets`).
- A10. A SwiftUI `Text` in the system font has the same advances, in one line and wrapped, and the height of a line of
  Latin text (`japanese_advance_text_*`). `boundingRect` wraps the kana, kanji and punctuated strings with them
  (`japanese_advance_wrap_bounding_rect`).

## The advance rule

The advance of a character in the system font is `(base + t) / units` of the point size. `base` and `units` belong to the
class of the character, `t` to the size alone.

| Class | Characters | base | units below 20 pt | units from 20 pt |
|---|---|---:|---:|---:|
| Kana | U+3040–U+30FF | 2070 | 2179 | 2179 |
| Half-width katakana | U+FF65–U+FF9F | 1046 | 2179 | 2179 |
| Half-width punctuation | U+FF61–U+FF64 | 522 | 1028 | 1064 |
| Punctuation, ideographs, full-width forms | U+3000–U+303F, CJK ideographs, U+FF01–U+FF60, U+FFE0–U+FFE6 | 1022 | 1028 | 1064 |

`t` is a whole number. It is interpolated linearly between these points and rounded down, and stays at the first and
last value outside them:

| Size | 11 | 13 | 16 | 17 | 20 | 22 | 28 | 33 | 36 | 37 | 39 | 40 | 43 | 44 | 46 | 47 |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| `t` | 0 | -2 | -2 | -3 | -3 | -9 | -9 | -14 | -14 | -15 | -15 | -16 | -16 | -17 | -17 | -18 |

The points were read from the whole sizes of the hiragana sweep. The same `t` with each class's `base` and `units` gives
the other classes' sweeps and, at sizes between whole ones, the `fractional_*` probes, to the recorded precision.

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

## Advance probes

The probes `japanese_advance_*` ask how the advance depends on the character, the size and the weight. Widths are
recorded unrounded as text measurements under keys that name the string and the size, so they compare with the
`SystemFont/` tolerances while the golden keeps the exact value. No holdout probe covers them. Where runs, sweeps and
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
- In the system font, `UIFont`'s, SwiftUI's or a `CTFont` that is not the Helvetica stand-in, the advances of the BIZ
  UDGothic glyphs are those of the advance rule; the outlines stay the face's, placed at the pen. A font asked for by
  name and the monospaced system design keep the face's full and half em.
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
- The line spacing of a `CTFramesetter` for Japanese strings.
- Sizes below 10 and above 60, where the rule keeps the `t` of the nearest recorded size.
- `･` (U+FF65), `｣` and `､`, taken with their neighbours in the table; characters of the face outside the table, such as
  `①`, which keep the face's advance.
- Black below 34 pt other than 17 (A7), which the target sets as the other weights; `black` at every size from 10 to 33.
- Which characters follow A9 (full-width letters, digits or signs, after which characters): recordings of strings with
  each of them after kana, kanji and punctuation. The target takes the advance of the character alone.
- Japanese text in an italic or monospaced system font.
- Which face serves each character: the public values above are sizes and metrics only.
- Characters that BIZ UDGothic lacks, such as Hangul and emoji.
