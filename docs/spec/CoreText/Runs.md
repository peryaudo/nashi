<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/Runs

Spec memo for the glyph runs of a `CTLine`: `CTLineGetGlyphRuns` and what a `CTRun` answers and draws, for
strings of one and several fonts and attributes, with the test fonts. Documentation statements are own-words
summaries of the cited pages.

State of this memo (2026-12-26): the oracle has not run for this area. Every point under "Unspecified" is open.

## Sources

Read 2026-12-26 as their DocC data, at most one page per second. `CT` is
`https://developer.apple.com/documentation/coretext`.

| Tag | Page |
|---|---|
| [run] | CT/ctrun |
| [runs] | CT/ctlinegetglyphruns(_:) |
| [count] | CT/ctrungetglyphcount(_:) |
| [attrs] | CT/ctrungetattributes(_:) |
| [status] | CT/ctrungetstatus(_:), CT/ctrunstatus with its three member pages and init(rawvalue:) |
| [glyphs] | CT/ctrungetglyphs(_:_:_:), CT/ctrungetglyphsptr(_:) |
| [pos] | CT/ctrungetpositions(_:_:_:), CT/ctrungetpositionsptr(_:) |
| [adv] | CT/ctrungetadvances(_:_:_:), CT/ctrungetadvancesptr(_:) |
| [idx] | CT/ctrungetstringindices(_:_:_:), CT/ctrungetstringindicesptr(_:) |
| [range] | CT/ctrungetstringrange(_:) |
| [typo] | CT/ctrungettypographicbounds(_:_:_:_:_:) |
| [image] | CT/ctrungetimagebounds(_:_:_:) |
| [base] | CT/ctrungetbaseadvancesandorigins(_:_:_:_:) |
| [draw] | CT/ctrundraw(_:_:_:) |
| [matrix] | CT/ctrungettextmatrix(_:) |
| [type] | CT/ctrungettypeid() |

## Scope

The 40 entries of area `CoreText/Runs` in `api-docs/CoreText.json`: the class `CTRun` with `Equatable` and
`Hashable`, `CTRunStatus`, `CTLineGetGlyphRuns` and the `CTRun` functions; declared in
`Sources/CoreText/CTRun.swift`. `CTLine` and its functions belong to
[LineMeasure](LineMeasure.md) and later areas, attributes to [StringAttributes](StringAttributes.md), drawing
state to [LineDrawing](LineDrawing.md). What is left out is in
[the gaps file](../../known-gaps/CoreText/Runs.md).

## Documented behavior

The runs of a line
- D1. A glyph run is a set of consecutive glyphs that share attributes and direction. The typesetter makes runs
  as it makes lines. [run]
- D2. `CTLineGetGlyphRuns` answers an array of the line's `CTRun` objects. [runs] Apps cast it to `[CTRun]`.
  The line's glyph count is the sum of its runs' counts (LineMeasure D12).

One run
- D3. The glyph count is the number of glyphs in the run, 0 if it has none. [count]
- D4. The attributes are a dictionary, either the one set on the attributed string or one that layout made,
  which can happen for font substitution or where critical attributes are missing. The page allows a null
  answer; the Swift declaration is not optional. [attrs]
- D5. The status says things that help with index analysis and drawing: `rightToLeft` (the run proceeds from
  right to left), `nonMonotonic` (reordered so that the string indices do not strictly increase, or decrease for
  a right-to-left run) and `hasNonIdentityMatrix` (drawing needs a specific text matrix in the context).
  `CTRunStatus` is an option set with `init(rawValue: UInt32)`; no page gives the raw values. [status]
- D6. The `...Ptr` functions answer a pointer to the run's array, as long as the glyph count, or null even
  where the run has glyphs; the copying function is then used. [glyphs] [pos] [adv] [idx]
- D7. The copying functions take a range of glyphs; length 0 means from the range's start to the end of the
  run. The buffer holds at least as many elements as the range's length. [glyphs] [pos] [adv] [idx]
- D8. Positions are relative to the origin of the line that holds the run. [pos]
- D9. Advances alone do not position glyphs, since a run may have a matrix and a line's first glyph a nonzero
  origin. [adv]
- D10. String indices are the character indices that the glyphs came from. [idx] The string range is the range
  of characters that the run's glyphs came from, empty for an invalid run. [range]
- D11. Typographic bounds: the width of the range (length 0: to the end of the run), and through the pointers
  that are not null ascent, descent and leading; 0 for an invalid run or range. [typo]
- D12. Image bounds: a rectangle that tightly encloses the glyph paths of the range; the context matters,
  since its settings can change the bounds. For an invalid run, context or range it is the null rectangle. The
  Swift declaration has an optional context. [image]
- D13. Base advances leave out positioning by the font's layout tables against another glyph, such as a mark's
  against its base. A glyph's origin is its displacement from the starting position, and the base advance gives
  the next starting position. Either buffer may be null. iOS 9. [base]
- D14. `CTRunDraw` draws the run or a range of it (length 0: to its end). It may leave the context in any state
  and does not flush it. [draw]
- D15. The text matrix is the one needed to draw the run; to draw, its `tx` and `ty` are to be set to the
  current text position. [matrix]
- D16. `CTRunGetTypeID` answers the type identifier of run objects. [type]

No page says where one run ends and the next begins beyond D1, how separators, tabs or removed characters
appear in runs, what the raw values of the status are, or what a run's ascent, descent and leading are.

## How the probes are to record

- Fonts: the four test fonts, registered and their PostScript names checked as in LineMeasure, "How the public
  probes find the font". Never record a description of an object, a pointer's address or a hash value.
- A line is read as: the number of runs, and per run glyph count, glyph IDs, positions, advances, string
  indices, string range, status raw value, the typographic bounds of the whole run, and from the attributes the
  sorted keys and the font's PostScript name and size.
- Glyph IDs, indices, ranges, counts, keys and raw values exactly; points and lengths under the text tolerance
  of PROMPT.md §7.3.
- Draw probes sample single pixels as LineDrawing's do.
- A `...Ptr` probe records whether each answer is nil and, where it is not, whether its contents equal the
  copy. It never reads through a pointer after the line is released.
- Ranges stay inside the run; no negative or non-finite inputs.

## Unspecified: confirm with a probe

Splitting a line into runs
- U1. "ab cd" in one font, also with leading and trailing spaces, and "Hello, World" and "Population: 123":
  one run, or more at spaces, punctuation or digits.
- U2. The same font set on two adjacent ranges of one string, as one instance and as two equal instances, and
  two dictionaries that are equal: one run or two.
- U3. Two adjacent ranges that differ only in one of: foreground color, "from context", underline style,
  underline color, stroke width, stroke color, kern (0 against absent, too), tracking, ligature, baseline
  offset, superscript, or an unknown key: whether each splits the run. An attribute given twice with equal
  values in different number types: one run or two.
- U4. Two fonts (another face, another size of one face, Liberation regular and bold): run count, each run's
  range, width, metrics and font.
- U5. A character the font lacks (kana in Liberation Sans, U+202F in BIZ UDGothic) between covered ones: the
  number of runs, each run's font (PostScript name, size), the other keys of its dictionary, its glyphs, and
  whether neighboring lacking characters share one run.
- U6. The empty line, "   ", and "a": how many runs (0 or 1 for the empty one), and the values of the blank run.
- U7. A final line feed, "\r\n" at the end, a line feed in the middle of a line, U+2028, and a tab: whether
  each has a glyph, its glyph ID (the space's, 0, 65535 or another), advance, position and string index, and
  whether it splits a run.
- U8. Characters that shaping removes (ZWJ, U+2060, soft hyphen, a variation selector), first, inside and last:
  the glyph counts and indices, and the run's string range; whether the sum of the runs' counts equals
  `CTLineGetGlyphCount` in each.
- U9. Right to left: Hebrew letters alone and between Latin ones, with a space and digits next to them: the
  order of the runs (visual or logical), the order of glyphs, indices and positions within a run, and the
  status. The test fonts' coverage of Hebrew is Liberation Sans.

Glyph data
- U10. Glyph IDs of plain text against `CTFontGetGlyphsForCharacters`; a surrogate pair (one glyph with the
  first index, or two); a precomposed and a decomposed "é" (one glyph or two, and their indices); a joined
  glyph of BIZ UDGothic (U+304B U+309A, one glyph, its index and the run's range).
- U11. Positions: x of the second run equals the first run's width; y is 0 in a plain run, and under a baseline
  offset or superscript it is the offset or 0; a mark's position holds its offset from the base; positions are
  exact or rounded to pixels or whole points.
- U12. Advances: whether a glyph's advance includes pair kerning with the next one ("AV" in Liberation Sans),
  also across a split (two colors, two sizes); kern and tracking attributes, on the last glyph too; the
  height (0 or not); a mark's advance.
- U13. Base advances and origins against advances and positions for a plain run, a kerned pair and a combining
  mark: the base advance without the kerning or with it, and the origin (0, 0) or the offset. Also under a
  baseline offset. One buffer nil and the other not.
- U14. A copy of a sub-range (1, 2) of each array writes the second and third values at the buffer's start and
  nothing further; (1, 0) copies all but the first; positions of a sub-range stay relative to the line.
- U15. Whether each of the four `...Ptr` functions answers nil for a short run, a long run and an empty one.

Ranges and status
- U16. String indices and ranges count from the whole string for a line of a typesetter with a start above 0
  and for the second line of a frame; positions start again at x 0 there.
- U17. Status raw values of the three constants and of `[]`; `init(rawValue:)` keeps 8 and `UInt32.max`.
- U18. The status of a plain run; of one after kern, tracking, baseline offset, a font with a matrix
  (2, 1.5), a rotating matrix, a matrix that only translates; of right-to-left and mark-reordering text (which
  input, if any, gives `nonMonotonic`, among Latin with combining marks and Hebrew with points).

Bounds
- U19. A run's width is the sum of its advances, and the runs' widths add up to the line's, trailing spaces,
  kern and tracking included; a sub-range's width. Nil pointers are accepted.
- U20. A run's ascent, descent and leading: the run's font's (the fallback face's for a fallback run), or the
  line's; under a baseline offset raised and lowered as the line's are (StringAttributes O12), clamped at 0 or
  not, or unchanged; for a sub-range the same.
- U21. Image bounds with a fresh bitmap context for "H", "Ag", a space, and a sub-range: the box of the glyph
  outlines or a rounded one; a space's (null, or zero size, and where); relative to the line origin or also
  moved by the context's text position; affected or not by the context's CTM, text matrix, drawing mode and
  line width, and by stroke width and underline attributes. With a nil context: the null rectangle, or the
  same box.

Text matrix and attributes
- U22. The text matrix of a plain run (identity, tx and ty 0?), of a font with a matrix (2, 1.5), with a
  translation, and of a run under superscript or baseline offset; unaffected by any context.
- U23. The dictionary's keys and values: the attributed string's own, unknown keys included, or some added or
  removed; what a run of a string with no font has (a manufactured Helvetica 12, or no font key); what a
  UIKit `.font` holding a `UIFont` comes back as (the key, and whether the value casts to `CTFont`); a
  fallback run's font and its other keys.

Drawing
- U24. `CTRunDraw` of each run of a line in turn, from one text position, against `CTLineDraw`: glyphs at the
  position plus their own positions (so no advancing of the position is needed), or the position moved by each
  draw; the text position read afterwards.
- U25. A sub-range draws its glyphs where they stand in the line, or moved to the text position.
- U26. Colors: the run's color attribute, black without one, the context's with "from context"; the stroke
  width attribute; whether the underline is drawn; the context's text matrix and drawing mode obeyed (a text
  matrix of scale 2; `invisible`, `stroke`).

Objects and other lines
- U27. `CTRunGetTypeID` answers the same number twice and another than `CFDataGetTypeID()`.
- U28. Runs of one line asked for twice are equal (`==`, `hashValue`) or not; runs of two lines made from equal
  strings; two runs of one line are unequal.
- U29. A truncated line: the runs, their ranges and string indices, the token's run among them (its indices and
  font). A justified line: the advances and positions with the added room.

## Not probed

- Ranges outside a run, buffers shorter than the range, and reading past the end through a `...Ptr` answer:
  no page allows them, and each may end the process. Settled by a range (count, 1) and (-1, 1) of a two-glyph
  run.
- Vertical text, run delegates and the attributes that have no implementation
  ([StringAttributes gaps](../../known-gaps/CoreText/StringAttributes.md)).
