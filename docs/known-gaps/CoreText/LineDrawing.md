<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/LineDrawing

- 2026-12-22 (spec): coverage of edge pixels, and the rounding or subpixel placement of glyph origins, are not
  claimed. Probes sample inside stems and outside glyphs, at least a pixel from an edge. The font smoothing and
  subpixel setters of `CGContext` belong to `CoreGraphics/CGContext` and are not specified here.
- 2026-12-22 (spec): the other text members of `CGContext` (`showGlyphs(_:at:)`, `setFont(_:)`,
  `setCharacterSpacing(_:)`), `CGFont`, and the color attribute of UIKit,
  `NSAttributedString.Key.foregroundColor`, are not part of this area.
- 2026-12-22 (spec): `UniChar` has a documentation page for its Objective-C spelling only
  (https://developer.apple.com/documentation/kernel/unichar); its Swift spelling is taken from the documented
  declaration of `CTFontGetGlyphsForCharacters`.
- 2026-12-22 (impl): all public probes pass. `setFontSize(_:)` is stored, as `glyphs_context_font_size` needs
  the call, and nothing draws with it yet. The cases without an oracle answer are under "Not probed" in the memo.
- 2026-12-22 (impl): of fonts with a matrix, those with a or d not positive have no lines or vertical
  metrics, and x height and frames are unimplemented for any (the memo, "Not probed").
- 2026-12-22 (impl): `path_font_matrix_order` is left failing on one channel triple, `turned.pixels` at
  (31, 122). The pixel's center is about 0.55 px inside a slanted edge of the second glyph, where edge coverage is
  not claimed: the golden records 0.110 and the target's area coverage gives 0.024.
