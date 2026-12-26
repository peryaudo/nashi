<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/Runs

Spec memo for the glyph runs of a `CTLine`: `CTLineGetGlyphRuns` and what a `CTRun` answers and draws, for
strings of one and several fonts and attributes, with the test fonts. Documentation statements are own-words
summaries of the cited pages.

State of this memo (2026-12-26): the goldens of the public probes are recorded; "Unspecified" gives each
answer and the probe (under `conformance/probes/CoreText/Runs/`) that shows it.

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

## Unspecified: the oracle's answers

Splitting a line into runs
- U1. Spaces, punctuation and digits of one font do not split a line (`split_words_single_font`).
- U2. Equal fonts and equal dictionaries make one run, whether or not they are one instance
  (`split_equal_fonts_ranges`).
- U3. Any difference in the dictionaries splits: color, "from context", underline and its color, stroke width and
  color, kern and tracking (0 against absent too), ligature, baseline offset (0 too), superscript and an unknown
  key (`split_color_and_underline`, `split_stroke_kern_tracking`, `split_ligature_offset_unknown`). Numbers of
  equal value and different types do not (`split_equal_numbers`).
- U4. Another face or size is another run (`fonts_two_faces`, `fonts_two_sizes`).
- U5. A character the font lacks takes a run of its own in a system face: HiraginoSans-W3 (W6 beside a bold font)
  for kana in Liberation, Menlo for U+202F in BIZ UDGothic; neighbors share the run and the keys stay
  (`fallback_run_fonts`, `fallback_run_structure`).
- U6. The empty line has no run; a blank one has one (`empty_blank_single`).
- U7. A line feed, each half of "\r\n", and U+2028 have the space's glyph with no advance, in the run around
  them; a tab has the space's glyph, its advance to the next stop (`line_feed_at_ends`, `separators_and_tabs`).
- U8. A zero width joiner or non-joiner keeps the space's glyph with no advance. A word joiner, soft hyphen or
  variation selector has no glyph; at the start of a line, with no glyph before, one glyph 65535 without advance
  stands for it. The run's range covers the removed characters, and the counts add up to the line's
  (`removed_joiners`, `removed_hyphen_selector`). U+FE0F moves a letter ("a", "b") to Helvetica, and the line is
  measured with it; a symbol with an emoji form moves to AppleColorEmoji. A joiner the font lacks moves its
  character to another font too: "m" U+200D in BIZ UDGothic Bold to Menlo-Bold
  (`removed_and_break_characters_bold`). U+FE00 moves nothing
  (`removed_hyphen_selector`).
- U9. Runs and glyphs are in visual order, after the Unicode bidirectional algorithm with the direction of the
  first strong character; indices descend in a right-to-left run, status 1. A right-to-left line starts left of
  its origin by the white space at its visual left end; white space that ends such a line in the string is also
  a run of its own (a line feed has no advance). Digits inside right-to-left text are a run of their own
  (`hebrew_letters_alone`, `hebrew_between_latin`). U+200E, U+200F and U+202E have no glyph, except 65535 at the
  start of a line, and belong to the range of the run behind them, or of the one before at the end
  (`hebrew_between_latin`, `removed_joiners`). `CTLineDraw` draws in the same order (`draw_runs_against_line`).

Glyph data
- U10. Glyphs are the shaped ones. A surrogate pair is one glyph; a composed pair is one glyph at the first
  index; where a cluster keeps several glyphs, the first has the cluster's first index and the others the indices
  of its last characters ("a" acute dot-below: 0 and 2) (`glyph_ids_surrogate_composition`,
  `joined_kana_glyph`, `status_reordering_inputs`).
- U11. A position is the pen plus the shaping offset, y also plus the baseline offset; superscript has y 0.
  Nothing is rounded to pixels (`positions_across_split`, `positions_fractional_sizes`).
- U12. An advance leads from the glyph's position to the next one's, baseline offsets left out, so pair kerning
  (also across a split by color), kern, tracking and mark offsets are in it; the last glyph of a line leads to
  the line's end (`advances_pair_kerning`, `advances_kern_tracking`, `combining_mark_places`).
- U13. The base advance is the advance without the mark offsets, kerning included; the origin is the shaping
  offset without the baseline offset (`base_advances_plain_kerned`, `base_advances_marks_offset`).
- U14. A copy writes the range's elements from the buffer's start and nothing more (`subrange_copies`).
- U15. `CTRunGetAdvancesPtr` answers nil; the other three answer the array (`pointer_functions`).

Ranges and status
- U16. Indices and ranges count from the whole string; positions start at 0 in each line
  (`ranges_typesetter_start`, `ranges_frame_lines`).
- U17. `rightToLeft` 1, `nonMonotonic` 2, `hasNonIdentityMatrix` 4; raw values are kept (`status_constants`).
- U18. A run with a glyph that shaping moves (a mark, or a kerned Hebrew pair) also has the unnamed bit 16; so
  has the white space that hangs off such text. A font matrix that scales, shears or rotates gives 4, a
  translation nothing. No probed input gives `nonMonotonic` (`status_attributes_matrices`,
  `status_reordering_inputs`, `hebrew_between_latin`, `combining_mark_places`).

Bounds
- U19. A width is the sum of the advances (`typographic_widths`).
- U20. Ascent, descent and leading are those of the run's face, unmoved by baseline offsets
  (`typographic_heights`, `fallback_run_fonts`).
- U21. Image bounds are the union of the glyphs' boxes at their positions, moved by the context's text position
  and by nothing else of it; a font matrix takes the corners of each glyph's box and its position. A blank run is
  a rectangle of no size at its position; a nil context gives the same as a fresh one (`image_bounds_glyphs`,
  `image_bounds_context_settings`, `image_bounds_run_attributes`).

Text matrix and attributes
- U22. The text matrix is the font's matrix without its translation. A position is what that matrix takes to the
  glyph's place (its inverse applied to the pen along x), a mark's offset unchanged; advances are scaled by `a`
  and `d`; a quarter turn has zero positions, advances and bounds (`text_matrix_values`,
  `combining_mark_places`).
- U23. The dictionary is the string's own, with a Helvetica 12 font added where there is none. A UIKit font comes
  back as a value that is both a `UIFont` and a `CTFont`, and so does a Core Text one
  (`attributes_own_and_missing`, `attributes_uikit_font`).

Drawing
- U24. Runs drawn in turn give the line's picture and leave the text position (`draw_runs_against_line`). A tabbed, justified or truncated line draws as its runs do and moves the position by its
  width (`draw_runs_against_line`).
- U25. A sub-range draws its glyphs where they stand in the line (`draw_glyph_subrange`).
- U26. Colors and stroke width are the line's; no underline is drawn; positions and outlines pass through the
  context's text matrix, the font's own matrix is left out, and the drawing mode is obeyed
  (`draw_colors_and_strokes`, `draw_under_context_state`).

Objects and other lines
- U27. The type identifier is stable and not `CFData`'s (`object_identity_values`).
- U28. Runs of equal content are equal and hash alike, also from two equal lines (`object_identity_values`).
- U29. A truncated line's token is a run whose range covers the removed characters, to the end of the source
  where it ends the line, past the line's own range; kerning by attribute stays with the kept glyphs; a
  justified line's advances hold the added room, and its trailing spaces have none (`truncated_line_runs`,
  `truncated_runs_long_token`, `justified_line_places`).

## Ended the process

Source: the oracle runs of this area, among them request 001798280446239-b6a574a9. No diagnostic names a cause.

- `CTRunGetImageBounds` with a bitmap context, on `CTRun` objects held in a Swift array after the only reference
  to their `CTLine`, a temporary, had gone: `image_bounds_later_runs_placed` (bold Liberation Sans 58 with a
  baseline offset, superscript and kerning, then kana in BIZ UDGothic 44) ended the host process.
  `image_bounds_context_settings` did the same in an earlier run and answered once its lines were kept.
  Precondition (inferred from these two, not documented): the line that made the run is alive.
  The target traps on it in `CTRunGetImageBounds` with a context; a run holds its line weakly to know.
- Bounding probes: `image_bounds_glyphs` and `image_bounds_bold_transformed` ask for the bounds with the line
  in a local; `draw_runs_raised_and_spaced` draws runs taken from a temporary line and answered.

## Not probed

These trap in `CTRunLayout.swift` or `CTRun.swift`; each is named with the inputs that would settle it.
- Ranges outside a run, buffers shorter than the range, and reading past the end through a `...Ptr` answer:
  no page allows them, and each may end the process. Settled by a range (count, 1) and (-1, 1) of a two-glyph
  run.
- U+FE0F on a character with an emoji form (no emoji font); the direction controls U+202A to U+202D and U+2066 to U+2069:
  settled by runs of "a" U+202B "bc" and "a" U+2067 "bc".
- Removed characters other than joiners and U+200E, U+200F and U+202E beside right-to-left text; separators or
  direction marks beside a tab; a line that cuts a surrogate pair.
- Carets of a cut line that is kerned by attribute, and justifying it: settled by
  `CTLineGetOffsetForStringIndex` and `CTLineCreateJustifiedLine` of such a line.
- Mark offsets under a font matrix with a nonzero `b`.
- `CTLineDraw` of a tabbed, justified or truncated line with an underline.
- A font whose matrix leaves neither a width nor a height, beyond its runs' positions, advances, typographic
  bounds, status and matrix: the line's measures, cutting and justifying it, and drawing and image bounds of
  its runs.
- Vertical text, run delegates and the attributes that have no implementation
  ([StringAttributes gaps](../../known-gaps/CoreText/StringAttributes.md)).
