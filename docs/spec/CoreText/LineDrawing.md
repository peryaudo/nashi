<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/LineDrawing

Spec memo for drawing text into a bitmap context: `CTLineDraw`, `CTFrameDraw`, `CTFontDrawGlyphs`,
`CTFontCreatePathForGlyph`, and the text matrix, text position and text drawing mode of a `CGContext`, with the
test fonts. Measuring, line breaking and line origins are in `docs/spec/CoreText/LineMeasure.md`; the bitmap
context, the CTM, fill and stroke colors and paths are in the `CoreGraphics` memos. Statements are own-words
summaries of the cited pages.

State of this memo (2026-12-22): documentation only. The oracle has not run for this area; every point under
"Unspecified" is open.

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

In `Sources/CoreText/LineDrawing.swift`: the five functions, the two attribute names and `UniChar`. In
`Sources/CoreGraphics/TextTypes.swift`: `CGFontIndex`, `CGGlyph` and `CGTextDrawingMode`. In
`ContextInventory.swift`: `setTextDrawingMode(_:)` beside `textMatrix` and `textPosition`. `CGTextDrawingMode`
is documented as an enumeration with `init?(rawValue: Int32)` [mode]; it is declared as an open raw-value type,
as `CGLineCap` is (`docs/spec/CoreGraphics/Stroke.md` U41), so that the oracle can decide what other raw values
give. The entries of the CoreGraphics types are filed under `CoreGraphics/CGContext`, whose member pages name them.

## Unspecified: confirm with a probe

Use a bitmap context with a known background and height, and registered test fonts (`conformance/fonts/`). Sizes
of 80 or more give stems several pixels wide, so that samples keep a pixel away from every edge. A rectangle-like
glyph (`I`, `l`, `H`, a full block if the font maps one) gives stems whose places follow from
`CTFontCreatePathForGlyph`.

State of the context
- U1. Of a new bitmap context: `textMatrix` and `textPosition`. Identity and zero, or other values.
- U2. Setting `textPosition`: which of the six components of `textMatrix` change. Setting `textMatrix` with a
  translation: what `textPosition` reads. With a scaled matrix already set, whether `textPosition` stores and
  returns the numbers given (as tx, ty) or passes them through the matrix: setting (10, 10) after a scale by 2
  and reading both properties tells (10, 10), (20, 20) and (5, 5) apart.
- U3. Whether `saveGState`/`restoreGState` restores `textMatrix`, `textPosition` and the drawing mode, each by itself.
- U4. Whether `translateBy` or `scaleBy` of the CTM changes what `textPosition` and `textMatrix` read.

Raw values and names
- U5. `rawValue` of the eight modes; `init(rawValue:)` of -1, 8 and 100: nil or a value.
- U6. The strings of the two attribute names (the value of `kCTFontAttributeName` is `NSFont`, LineMeasure U8).

Glyphs and paths
- U7. `CTFontGetGlyphsForCharacters` for mapped characters (space, `A`, `I`, a kana), an unmapped one among
  mapped ones (the result and the other entries), a surrogate pair (which two numbers) and count 0.
- U8. The path of a glyph: its axis direction and origin (baseline at y = 0 with y upward, or otherwise), its
  unit (font units times size / units per em, rounded or not), `boundingBoxOfPath` at sizes 100 and 12.5, and the
  sequence of element types of a simple glyph (lines, quadratic or cubic curves, where it starts, how it closes).
- U9. The path of a space (nil or empty), of glyph 0 and of glyph number 65535.
- U10. With a matrix argument that is a translation, a scale or a rotation: the box of the result; whether a
  translation is itself scaled by the size (a move by 10 tells 10 from 10 times size / units).

`CTFontDrawGlyphs`
- U11. Where a glyph lands with an identity text matrix in an unflipped context: at the position given as its
  baseline origin, and whether a `textPosition` set beforehand adds to it or is ignored.
- U12. With a text matrix that scales by 2 or has a translation: whether it applies to the glyph shapes, to the
  positions, both or neither, or is replaced; and `textMatrix` and `textPosition` read afterwards.
- U13. The color after `setFillColor` to a non-black color (the fill color or black); whether the font's size
  wins over an earlier `setFontSize`; count 0.

`CTLineDraw`
- U14. Where the line starts: at `textPosition` as set, also at fractional positions such as (10.5, 20.25); what
  `textPosition` reads afterwards (start plus the typographic width, with or without trailing spaces, or
  unchanged) and `textMatrix` afterwards. A second line drawn without setting the position tells the same.
- U15. A text matrix with scale 2 or a quarter turn set before the call: where the second glyph starts (whether
  the advance passes through the matrix) and what `textPosition` then reads.
- U16. A CTM that flips y with an identity text matrix: glyphs mirrored about the baseline or upright. A text
  matrix that flips back (scale 1, -1) in a flipped context. A CTM that is rotated or scaled unevenly.
- U17. The color of a string with no color attribute after `setFillColor` to a non-black color: black or the fill
  color. With `kCTForegroundColorFromContextAttributeName` true, and false. With a color attribute, and with both
  the attribute and from-context true: which wins. An attribute color with alpha below 1 over the background.
- U18. The fill color of the context after the call: restored, or left as the color drawn (fill a rectangle after).
- U19. A string whose color attribute differs between two ranges (two colors in one line).
- U20. The empty line, and a line ending in a line feed.

`CTFrameDraw`
- U21. Where the lines land: at the frame path's origin plus `CTFrameGetLineOrigins`, or at the line origins
  alone, for a path not at (0, 0).
- U22. Whether a `textPosition` or a translation in the text matrix set before the call moves the frame; whether a
  scale in the text matrix changes the glyphs; what both read afterwards.

Drawing mode
- U23. Whether `CTLineDraw`, `CTFrameDraw` and `CTFontDrawGlyphs` each obey the context's mode: `invisible` paints
  nothing and still moves the position; `stroke` paints the outline in the stroke color and line width (a sample
  in the middle of a wide stem stays background); `fillStroke` both; after `clip`, a filled rectangle shows only
  inside glyphs.
- U24. With `stroke` mode and a color attribute, which color the outline takes.
- U25. For the clip modes, whether the glyphs of one call join into one clip region (two glyphs apart, then a
  fill: both show), and whether `restoreGState` removes the clip.

## Probes

The probes draw into a 256 by 256 bitmap filled white and record single pixels, inside stems and outside
glyphs, at least a pixel from the edges of the placements that the open points allow. Liberation Sans is used
where a rectangular stem or bar is needed, BIZ UDGothic for a curved outline, a kana and a surrogate pair. The
sample points follow from the glyph tables of the test fonts. Font registration follows
`docs/spec/CoreText/LineMeasure.md` and is undone at the end of each probe. The holdout observes behaviors of
the public set with other inputs.
