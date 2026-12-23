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

All public probes of the area pass; none is left failing. Inputs that reach `nashiUnimplemented` for want of an
oracle observation are under "Not probed" in [the memo](../../spec/CoreText/FontMetrics.md).
