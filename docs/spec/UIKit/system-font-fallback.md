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

None yet: no probe records Japanese text in the system font.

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

- `ascender`, `descender`, `lineHeight` and `leading` of `UIFont.systemFont(ofSize:)` and of the preferred fonts, and
  `CTFontGetAscent`, `CTFontGetDescent` and `CTFontGetLeading` of the system `CTFont`.
- The size of `NSString.size(withAttributes:)` for a kana string, a kanji string and a mixed string, at several sizes and
  in regular and bold: the width, and whether the height differs from that of a Latin string.
- The typographic bounds of a `CTLine` of the same strings: width, ascent, descent and leading.
- Widths of half-width katakana and of Japanese punctuation.
