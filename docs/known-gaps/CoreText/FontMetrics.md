<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/FontMetrics

Documented API beside the area that has neither an entry nor a declaration, unless the line says so. Read from
https://developer.apple.com/documentation/coretext/ctfont on 2026-12-22. Font descriptors, traits, variations,
tables and features are named in [LineMeasure.md](LineMeasure.md).

- `CTFontCopyLocalizedName`: its language out-parameter is a pointer to `Unmanaged<CFString>?`
  (https://developer.apple.com/documentation/coretext/ctfontcopylocalizedname(_:_:_:)), which cannot be written
  while `CFString` is `String`, a value type. It waits for a `CFString` reference type.
- `CTFontDescriptor` is declared by name only, without members or its `Equatable` and `Hashable` conformances.
- `CTFontGetGlyphCount`, `CTFontGetGlyphWithName`, `CTFontGetOpticalBoundsForGlyphs`,
  `CTFontGetVerticalTranslationsForGlyphs`, `CTFontGetLigatureCaretPositions`, `CTFontGetMatrix`,
  `CTFontGetStringEncoding`, `CTFontCopyCharacterSet`, `CTFontCopySupportedLanguages`.

## Probes left failing

Each asks for the vertical rectangle of a composite glyph without an outline in Liberation Sans, which reaches
`nashiUnimplemented`: no known rule gives the recorded origin from the font file
([the memo](../../spec/CoreText/FontMetrics.md), "Not probed").

- `vertical_rects_liberation`
- `empty_glyph_units_liberation_regular`
- `empty_glyph_units_liberation_bold`

On the target, `CTFontGetBoundingRectsForGlyphs` with `vertical` ends the process through
`nashiUnimplemented("CTFontGetBoundingRectsForGlyphs(_:_:_:_:_:)")` as soon as it meets such a glyph. It returns no
rectangle, and the probe records nothing from that call or after it.

The goldens under `conformance/goldens/CoreText/FontMetrics/` record these, as (x, y, width, height):

| Probe | Glyphs, `vertical` | Oracle | Target |
|---|---|---|---|
| `vertical_rects_liberation`, Regular at 16 | 98 (U+00A0), overall and each | (0.796875, -2.21875, 0, 0), not null | trap |
| `empty_glyph_units_liberation_regular` and `_bold`, at 2048 | 98 (U+00A0), overall and each | (102, -284, 0, 0), not null | trap, the first in each probe |
| the same two | 2037 (U+202F), overall and each | (102, -205, 0, 0), not null | not reached |
| `empty_glyph_units_liberation_regular` | [36, 98] and [98, 36] | overall (82, -679, 1409, 1358), that of glyph 36; glyph 98 (102, -284, 0, 0) | not reached; the call would trap |
| the same | [74, 98] and [98, 74] | overall (392, -483, 1524, 921), that of glyph 74; glyph 98 (102, -284, 0, 0) | not reached; the call would trap |

The other records of these probes that the target does not reach are those of the Regular probe for U+2002,
U+2003 and the composite U+00E9 (glyph 171); the memo's "Oracle answers" states them.

- Review finding open, not verified against the oracle: `Sources/CoreText/CTFont.swift`:104: `CTFontGetBoundingBox`, `CTFontGetUnderlinePosition`, `CTFontGetUnderlineThickness`, `CTFontGetSlantAngle`, `CTFontGetGlyphsForCharacters`, `CTFontGetAdvancesForGlyphs` and `CTFontGetBoundingRectsForGlyphs` on a font that stands in for a system font (created by a name no registered font has) answer from the substitute face.
