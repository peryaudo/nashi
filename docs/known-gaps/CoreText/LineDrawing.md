<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/LineDrawing

- 2026-12-22 (spec): coverage of edge pixels is not claimed; how glyph origins are rounded to pixels is asked
  (U42 of the memo) and not implemented. Probes sample inside stems and outside glyphs, at least a pixel from an edge. The font smoothing and
  subpixel setters of `CGContext` belong to `CoreGraphics/CGContext` and are not specified here.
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
- 2026-12-23 (impl): `line_scaled_matrix` is left failing. Its `mark….origin` records hold where the ink of a
  mark lies to a fraction of a pixel, and the simulator's are whole pixels; the rounding of glyph origins is not
  claimed or established. Its rotated-font record (`markTurned`) also traps: one matrix with `b` not 0 gives no
  rule for it (the memo, U41 and "Not probed").
