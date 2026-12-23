<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/LineDrawing

Spec memo for drawing text into a bitmap context: `CTLineDraw`, `CTFrameDraw`, `CTFontDrawGlyphs`,
`CTFontCreatePathForGlyph`, and the text matrix, text position and text drawing mode of a `CGContext`, with the
test fonts. Measuring, line breaking and line origins are in `docs/spec/CoreText/LineMeasure.md`; the bitmap
context, the CTM, fill and stroke colors and paths are in the `CoreGraphics` memos. Statements are own-words
summaries of the cited pages.

State of this memo (2026-12-22): the oracle has run; "Unspecified" below states its answers. Probe names are
public probes under `conformance/probes/CoreText/LineDrawing/`.

## Sources

Read 2026-12-22, at most one page per second; reference pages as their DocC data. `CT` is
`https://developer.apple.com/documentation/coretext`, `CG` is `https://developer.apple.com/documentation/coregraphics`.

| Tag | Page |
|---|---|
| [line] | CT/ctlinedraw(_:_:) |
| [frame] | CT/ctframedraw(_:_:) |
| [glyphs] | CT/ctfontdrawglyphs(_:_:_:_:_:) |
| [path] | CT/ctfontcreatepathforglyph(_:_:_:) |
| [map] | CT/ctfontgetglyphsforcharacters(_:_:_:_:) |
| [color] | CT/kctforegroundcolorattributename |
| [fromctx] | CT/kctforegroundcolorfromcontextattributename |
| [tm], [tp] | CG/cgcontext/textmatrix, CG/cgcontext/textposition |
| [setmode] | CG/cgcontext/settextdrawingmode(_:) |
| [mode] | CG/cgtextdrawingmode with its case pages and `init(rawValue:)` |
| [glyph] | CG/cgglyph, CG/cgfontindex |
| [unichar] | https://developer.apple.com/documentation/kernel/unichar (Objective-C spelling only) |
| [guide] | https://developer.apple.com/library/archive/documentation/StringsTextFonts/Conceptual/CoreText_Programming/LayoutOperations/LayoutOperations.html |

The text chapter of the Quartz 2D Programming Guide only refers to Core Text and gave no fact.

## What the documentation says

- `CTLineDraw` draws a whole line into a context; it may leave the context in any state and does not flush
  [line]. `CTFrameDraw` does the same for a whole frame [frame].
- The samples of the guide, for iOS, first turn the context's y axis upward (translate by the height, scale by
  1, -1), set the text matrix to the identity, then call `CTFrameDraw`; for a single line they set the text
  position and call `CTLineDraw` [guide].
- `CTFontDrawGlyphs` renders `count` glyphs of a font, each at its own position, the positions being in user
  space, one per glyph. A size or a matrix of the font is set on the context. It changes graphics state (font,
  text size, text matrix, as the font specifies them) and does not restore it. It does no text layout [glyphs].
  The simulator contradicts the state change for the text matrix, which reads the same afterwards (U12).
- `CTFontGetGlyphsForCharacters` maps UTF-16 units to glyphs of the font, with no layout. It answers true if the
  font could encode all of them; where it could not, the glyph written is 0 and the result false [map].
- `CTFontCreatePathForGlyph` returns the outline of a glyph, or no path on error. The font's size, the font's
  matrix and then the matrix argument are applied in that order; a null argument is the identity. The argument
  is typically used to move the path to where the glyph starts [path].
- `kCTForegroundColorAttributeName` takes a `CGColor`; the default is black [color].
- `kCTForegroundColorFromContextAttributeName` takes a Boolean, false by default. An attributed string without a
  color stands for black, so Core Text sets that color in the context; with the attribute true it sets only the
  font, and the context's color is used [fromctx].
- `textMatrix` is the current text matrix; `textPosition` is the point, in user space, at which text is drawn;
  both can be read and set [tm] [tp]. `setTextDrawingMode(_:)` sets how glyphs are rendered [setmode].
- The modes are `fill`, `stroke`, `fillStroke`, `invisible` (nothing painted, the text position still moves),
  `fillClip`, `strokeClip`, `fillStrokeClip` (painted as named, then the glyphs intersect the clip) and `clip`
  (clip only, nothing painted) [mode].
- `CGGlyph` is `CGFontIndex`, which is `UInt16`, an index into a font's glyph table [glyph]. `UniChar` is an
  unsigned 16-bit unit [unichar].

## Declarations

In `Sources/CoreText/LineDrawing.swift`: the four drawing and path functions and the two attribute names.
`CTFontGetGlyphsForCharacters`, `UniChar`, `CGGlyph` and `CGFontIndex` are declared with
`CoreText/FontMetrics` (`docs/spec/CoreText/FontMetrics.md`). In
`Sources/CoreGraphics/TextTypes.swift`: `CGTextDrawingMode`. In
`ContextInventory.swift`: `setTextDrawingMode(_:)` beside `textMatrix` and `textPosition`. `CGTextDrawingMode`
is documented as an enumeration with `init?(rawValue: Int32)` [mode]; it is declared as an open raw-value type,
as `CGLineCap` is (`docs/spec/CoreGraphics/Stroke.md` U41), so that other raw values are kept (U5). The
entries of the CoreGraphics types are filed under `CoreGraphics/CGContext`, whose member pages name them.

## Unspecified: answers of the oracle

State of the context
- U1. A new bitmap context reads the identity matrix and position (0, 0) (`state_initial`).
- U2. The text position is the translation of the text matrix: setting it replaces tx and ty as given, not
  through the matrix, and setting a matrix with a translation moves it (`position_set_identity`,
  `position_with_scaled_matrix`).
- U3. `restoreGState` restores the drawing mode (`state_restore_mode`), not the text matrix or position
  (`state_restore_text`).
- U4. `translateBy` and `scaleBy` leave both as read (`state_under_ctm`).

Raw values and names
- U5. The modes are 0 to 7 in the order listed above (`mode_raw_values`); `init(rawValue:)` keeps -1, 8 and 100
  (`mode_raw_init`).
- U6. `CTForegroundColor` and `CTForegroundColorFromContext` (`attribute_names`).

Glyphs and paths
- U7. Each unit gets the glyph of the font's character map; an unmapped one gets 0 and makes the result false.
  A surrogate pair gets its glyph at the first unit and 0 at the second. Count 0 answers true and writes nothing
  (tab and the line breaks take the space glyph, `docs/spec/CoreText/FontMetrics.md`)
  (`mapping_mapped`, `mapping_unmapped`, `mapping_surrogate_pair`, `mapping_kana`).
- U8. The baseline is at y = 0 with y upward, coordinates are font units times size / units per em, unrounded;
  a TrueType contour is a move, lines and quadratic curves and a close, without a line back to the start
  (`path_rectangle_glyph`, `path_curved_glyph`).
- U9. A space and glyph 65535 give nil; glyph 0 gives the missing-glyph outline (`path_missing_glyphs`).
- U10. The matrix argument applies after size and font matrix, its translation unscaled. A font matrix's
  translation does not move the outline (`path_translation_matrix`, `path_scale_rotation_matrix`,
  `path_font_matrix_order`).

`CTFontDrawGlyphs`
- U11, U12. A glyph's outline, moved to its position, goes through the whole text matrix: its linear part and
  translation (so the text position) apply to shapes and positions. Matrix and position read the same afterwards
  (`glyphs_at_positions`, `glyphs_after_text_position`, `glyphs_scaled_matrix`, `glyphs_translated_matrix`,
  `glyphs_state_afterwards`).
- U13. It draws in the fill color at the font's size, whatever `setFontSize` said; count 0 draws nothing
  (`glyphs_fill_color`, `glyphs_context_font_size`, `glyphs_count_zero`).

`CTLineDraw`
- U14. The line starts at the text position, which then grows in x by the typographic width, trailing spaces
  included; the matrix's linear part stays (`line_at_text_position`, `line_successive_trailing_spaces`).
- U15. The linear part of the text matrix shapes each glyph, but neither the advances nor the position pass
  through it (`line_scaled_matrix`, `line_quarter_turn_matrix`).
- U16. The CTM applies to the result, so a flipped context mirrors the glyphs and a text matrix of scale
  (1, -1) turns them upright (`line_flipped_ctm`, `line_flipped_ctm_flipped_matrix`, `line_rotated_ctm`,
  `line_uneven_ctm`).
- U17. From context true: the fill color, even with a color attribute. Otherwise the color attribute, else
  black. Alpha composites (`line_color_from_context`, `line_color_attribute`, `line_without_color_attribute`).
- U18. The color drawn stays the context's fill color (`line_fill_color_afterwards`).
- U19. Each range takes its own color (`line_two_colors`).
- U20. An empty line leaves the position; a final line feed draws and advances nothing
  (`line_empty_and_newline`).

`CTFrameDraw`
- U21. Lines start at the path's origin plus their line origins (`frame_offset_path`, `frame_two_lines`).
- U22. A position or matrix translation set before is replaced; a scale shapes the glyphs; the position is left
  at the last line's end (`frame_preset_position`).

Drawing mode
- U23. All three functions obey it: `invisible` paints nothing and a line still advances; `stroke` uses the
  stroke color and line width; `fillStroke` fills, then strokes (`mode_glyphs`, `mode_line_invisible`,
  `mode_line_stroke`, `mode_line_fill_stroke`, `mode_frame`, `mode_line_clip`).
- U24. The stroke color, not the color attribute (`mode_stroke_color_attribute`).
- U25. A clip mode paints, then intersects the clip with the glyphs' fill; the glyphs of one
  `CTFontDrawGlyphs` call join, and `restoreGState` removes the clip (`mode_painted_clips`, `mode_clip_joins_glyphs`, `mode_clip_restored`).

Later questions
- U26. A font with a matrix (2, 1.5), with or without a translation: `CTFontDrawGlyphs` applies it to outlines,
  not to positions. A line of it has its advances and width doubled, its ascent, descent and leading 1.5 times,
  and `CTLineDraw` leaves the text position where it was (`path_font_matrix_order`).
- U27. Under `.clip` the two colors of a line, and the two lines of a frame, intersect: a fill afterwards shows
  nothing inside either (`mode_clip_joins_glyphs`).
- U28. Under `.clip` a line of one space advances and leaves nothing to paint (`mode_line_clip`).
- U29. The shaper's offset of a combining mark does not pass through a text matrix of scale 2
  (`line_scaled_matrix`).
- U30. Drawing an empty line keeps the context's fill color (`line_empty_and_newline`).
- U31. Font matrices that rotate, shear or stretch: widths and advances are multiplied by a, ascent, descent,
  leading and cap height by d, advances stay horizontal, and `CTLineDraw` leaves the text position. A matrix
  that only translates measures and advances the position as no matrix (`path_font_matrix_order`).
- U32. Under `.fillClip` the second color run of a line is painted after the first run clips, so it does not
  show, and the two clips intersect (`mode_painted_clips`).
- U33. A frame of a font with a matrix (2, 1.5) lays out its lines by the scaled ascent, descent and leading,
  rounded as for any font, and draws them there (`frame_two_lines`).
- U34. The rotations and shears answered here, all with |b| below a, keep U31: width and line bounds go by a,
  vertical metrics by d (`path_font_matrix_order`). Larger |b| is U45.
- U35. A negative a or d mirrors the outline and what `CTFontDrawGlyphs` draws, and d = 0 flattens it so that
  nothing shows. Fonts that differ only in the matrix translation are equal (`path_font_matrix_order`).
- U36. After `CTFrameDraw` of a font with a matrix the text position is the last line's origin
  (`frame_two_lines`).
- U37. Under `.clip` a space glyph leaves nothing to paint, count 0 changes nothing, and drawing invisibly
  afterwards keeps the clip. Ranges that differ only in a color attribute intersect, though the context's color
  draws both (`mode_clip_joins_glyphs`).
- U38. Under `.strokeClip` and `.fillStrokeClip` too the first run clips before the second is painted
  (`mode_painted_clips`).
- U39. Neither a text matrix nor a font matrix of scale 2 scales the stroke width (`mode_line_stroke`).
- U40. In a font stretched by (2, 1.5) a mark's offset is stretched with it. In a font sheared with c = 1 the
  mark is drawn neither at its unsheared offset nor at the offset passed through the matrix (U41 says where). Two colors
  that split a kerning pair keep the width and end position (`line_scaled_matrix`).
- U41. A shaper offset (ox, oy) in a line of a font with a matrix moves the glyph by
  (a ox + 2 c oy, (b + d) oy) before rounding (U42): `line_scaled_matrix` shows c = 1 and -0.5 and b = 0.25,
  -0.25 and 0.6.
- U42. Each glyph's origin is taken down to the whole device pixel, in x and y, at identity and under a CTM of
  scale 2 (`glyphs_fractional_position`, and the marks' origins of `line_scaled_matrix`). The text position is
  not rounded.
- U43. The answers for `b` = 0.25 and -0.25 are those of U41 (`line_scaled_matrix`).
- U44. The rounding of U42 is downward in the bitmap's y-up pixels also under a CTM flipped as an iOS view's,
  under a quarter turn, at negative device coordinates and through `CTFrameDraw`
  (`glyphs_fractional_position`).
- U45. Turns beyond 45 degrees and shears of 2 keep the width by a. Where b is below -a (= -d in every record)
  the font's ascent, descent, leading and cap height are negated, and a line of it reads ascent and descent 0 and
  the negative leading; with b of 0.8 or 2 above a, or a large c alone, they keep U31
  (`path_font_matrix_order`).

## Not probed

Each names what the implementation does and the inputs that would settle it.

- Lines and vertical metrics of a font whose matrix has `a` or `d` zero or negative are not implemented (measure
  with a = -1, then d = 0).
- The x height of a font with a matrix is not implemented (read it with the matrix (0.8, 0.6, -0.6, 0.8)).
- A frame of a rotated or sheared font, and the frame size suggested for a font with any matrix, are not
  implemented (lay out "I\nI" with (0.8, 0.6, -0.6, 0.8), and ask the size with (2, 1.5)).
- The sign of the vertical metrics where -b equals a or d, or lies between them, is not observed: they are not
  implemented there (the metrics of fonts (0.7, -0.7, 0.7, 0.7) and (1, -1.5, 0, 2)).
- The caret offsets, string indexes and option bounds of a line of a font with a matrix are not observed: those
  members are not implemented for one (`docs/spec/CoreText/LinePositions.md` members on fonts (2, 0, 0, 1.5)).
- A character the system font's face lacks is drawn by the face that measures it; which color and place the
  simulator gives such a glyph is not observed (a line of Latin and kana in the system font).
- A CTM without an inverse rounds nothing. The text of UIKit and SwiftUI does not go through the rounding of U42.
- A negative glyph or character count, a non-finite position, matrix or font size, a drawing mode beyond 7, and
  an attribute value of another type are not implemented.

## Probes

The probes draw into a 256 by 256 bitmap filled white and record single pixels, inside stems and outside
glyphs, at least a pixel from the edges. Liberation Sans is used where a rectangular stem or bar is needed,
BIZ UDGothic for a curved outline, a kana and a surrogate pair. Font registration follows
`docs/spec/CoreText/LineMeasure.md` and is undone at the end of each probe. The holdout observes behaviors of
the public set with other inputs.
The records of an ink's origin (`line_scaled_matrix`, `glyphs_fractional_position`) are positions worked out
from the centroid of all of a glyph's ink, not samples of pixels.
