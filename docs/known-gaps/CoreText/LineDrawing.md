<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/LineDrawing

- 2026-12-22 (spec): coverage of edge pixels is not claimed. Probes sample inside stems and outside glyphs, at
  least a pixel from an edge. The font smoothing and subpixel setters of `CGContext` belong to
  `CoreGraphics/CGContext` and are not specified here.
- 2026-12-22 (spec): the other text members of `CGContext` (`showGlyphs(_:at:)`, `setFont(_:)`,
  `setCharacterSpacing(_:)`), `CGFont`, and the color attribute of UIKit,
  `NSAttributedString.Key.foregroundColor`, are not part of this area.
- 2026-12-22 (spec): `UniChar` has a documentation page for its Objective-C spelling only
  (https://developer.apple.com/documentation/kernel/unichar); its Swift spelling is taken from the documented
  declaration of `CTFontGetGlyphsForCharacters`.
- 2026-12-22 (impl): `setFontSize(_:)` is stored, as `glyphs_context_font_size` needs
  the call, and nothing draws with it yet. The cases without an oracle answer are under "Not probed" in the memo.
- 2026-12-22 (impl): of fonts with a matrix, those with a or d not positive have no lines or vertical
  metrics, rotated and sheared ones no frames, and x height and suggested frame sizes are unimplemented for any
  (the memo, "Not probed").
- Review finding open, not verified against the oracle: `Sources/ObjCRuntime/FontBackend/FontBackend.swift`:156: CTLineDraw and CTFrameDraw of a line that mixes left-to-right and right-to-left text ("ab" followed by Hebrew letters in LiberationSans): the visual order of the glyphs.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/TextDrawing.swift`:52: The context's fill color after CTLineDraw under the invisible, stroke, strokeClip and clip text drawing modes, with and without a foreground color attribute.
- Review finding open, not verified against the oracle: `Sources/CoreText/LineDrawing.swift`:51: CTLineDraw when a foreground color range starts inside a grapheme ("T\u{0304}" with the mark in another color) or inside a ligature: which color each glyph or part takes.
- Open, not verified against the oracle: the ascent, descent, leading, cap height and line bounds of a font
  whose matrix has -b equal to a or d, or between them, as (0.7, -0.7, 0.7, 0.7) and (1, -1.5, 0, 2). The
  recorded sign changes (U45 of the memo) all have a = d, so whether b is compared with a or with d, and what
  happens at equality, is not established. The target traps on these metrics. Settling it takes new records and
  an oracle run.
- Review finding open, not verified against the oracle: `Sources/CoreText/LineDrawing.swift`:69: CTLineDraw of a line whose first range has a foreground color attribute and whose second range has kCTForegroundColorFromContextAttributeName true, with a context fill color differing from both: the color of the second range.
- 2026-12-23 (impl): `CTLineGetOffsetForStringIndex`, `CTLineGetStringIndexForPosition`,
  `CTLineEnumerateCaretOffsets` and `CTLineGetBoundsWithOptions` are unimplemented for a font with a matrix.
