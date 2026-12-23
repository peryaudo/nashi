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

None yet: the probes below wait for their first oracle run.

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

## The target

The face is BIZ UDGothic (ADR-0295); this is a choice of Nashi's, not an observation.

- The system font (`UIFont`'s system factories and text styles, a `CTFont` whose name finds no registered font, SwiftUI's
  system `Font`) draws each character with Liberation Sans if it has it, else with BIZ UDGothic. A SwiftUI named font
  goes to its own face, then Liberation Sans, then BIZ UDGothic. A `UIFont` or `CTFont` by name does not cascade.
- Semibold and heavier weights take BIZ UDGothic Bold, the others Regular; a `CTFont` takes Regular.
- A width is the sum of the widths of the runs, each shaped in its own face. No kerning or shaping crosses two faces.
- `ascender`, `descender`, `leading`, `lineHeight` and the typographic bounds of a line stay those of the Latin face.
- The faces are the ones `nashi build` stages, or those `NASHI_SYSTEM_FONT_JAPANESE_REGULAR` and
  `NASHI_SYSTEM_FONT_JAPANESE_BOLD` name.

## Ended the process

No precondition of Apple's. A character that no face of the cascade has reaches `nashiUnimplemented` with the member that
measures or draws it; `UILabel` drawing instead draws the Latin face's missing glyph.

## Not probed

Each would be settled by one record on the simulator.

- Japanese text in weights other than regular and bold, and in an italic system font.
- Which face serves each character: the public values above are sizes and metrics only.
- Characters that BIZ UDGothic lacks, such as Hangul and emoji.
- `CTFontCreateUIFontForLanguage`, which the target does not declare.
