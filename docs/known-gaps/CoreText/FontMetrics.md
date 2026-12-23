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
