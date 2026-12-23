<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/FontMetrics

What a `CTFont` answers about its font file: font-wide metrics, names, the glyphs of characters, the advances and
bounding boxes of glyphs, and a copy at another size. Documentation statements are own-words summaries of the cited
pages. State (2026-12-22): the oracle has not run for this area; "Oracle answers" is empty.

The ascent, descent, leading, cap height, x-height, units per em, PostScript and family names, the lookup by name and
the registration of files are specified in [LineMeasure.md](LineMeasure.md), with its goldens. That memo's section
"The test fonts" and its account of how a probe comes to a test font hold here too.

## Sources

Read 2026-12-22 as DocC data, at most one page per second. `CT` is
`https://developer.apple.com/documentation/coretext`.

| Tag | Page |
|---|---|
| [Font] | CT/ctfont |
| [upem], [lead] | CT/ctfontgetunitsperem(_:), CT/ctfontgetleading(_:) |
| [bbox] | CT/ctfontgetboundingbox(_:) |
| [upos], [uthick], [slant] | CT/ctfontgetunderlineposition(_:), CT/ctfontgetunderlinethickness(_:), CT/ctfontgetslantangle(_:) |
| [full], [display], [copyname] | CT/ctfontcopyfullname(_:), CT/ctfontcopydisplayname(_:), CT/ctfontcopyname(_:_:) |
| [keys] | CT/name-specifier-constants and the pages CT/kctfont…namekey |
| [glyphs] | CT/ctfontgetglyphsforcharacters(_:_:_:_:) |
| [adv], [rects] | CT/ctfontgetadvancesforglyphs(_:_:_:_:_:), CT/ctfontgetboundingrectsforglyphs(_:_:_:_:_:) |
| [copy] | CT/ctfontcreatecopywithattributes(_:_:_:_:) |
| [orient] | CT/ctfontorientation and its member pages |
| [desc] | CT/ctfontdescriptor |
| [glyphtype] | https://developer.apple.com/documentation/coregraphics/cgglyph, …/coregraphics/cgfontindex |
| [unichar] | https://developer.apple.com/documentation/kernel/unichar |

## Scope and declarations

- New entries of area `CoreText/FontMetrics`: the eleven functions above, the eighteen name keys,
  `CTFontOrientation` with its three cases and three deprecated constants, `CTFontDescriptor` (name only, for the
  signature of the copy) and `UniChar`.
- `CGFontIndex` and `CGGlyph` belong to Core Graphics: declared in that module and filed under
  `CoreGraphics/CGContext`, whose glyph methods use them.
- `CGFontIndex` is `UInt16` and `CGGlyph` is `CGFontIndex` [glyphtype]. `UniChar` is `UInt16` [unichar]; its page
  lists macOS only, while the iOS signature of [glyphs] names it, so the entry has no platform versions.
- The name keys are declared as computed variables until their strings are recorded (U5); the documentation
  declares them `let` [keys].

## Documented behavior

- D1. Units per em are the font's own, not scaled [upem]. Leading, underline position and underline thickness are
  scaled by the size and matrix of the font [lead] [upos] [uthick].
- D2. The bounding box is the font's design box, given by the minimum and maximum x and y of the font, scaled. It is
  the null rectangle on error [bbox].
- D3. The slant angle is the italic or caret angle with the skew of the matrix applied [slant].
- D4. The full name is the font's full name [full]; the display name is the localized one [display].
- D5. `CTFontCopyName` gives the name for a key, or nil if the font has no entry for it. A Unicode version of the
  name is preferred, else the first available [copyname].
- D6. Glyph lookup maps each UTF-16 unit of the buffer. A unit the font cannot encode gives glyph 0 and makes the
  result false; else it is true. Handling of Unicode properties is left to the caller [glyphs].
- D7. The advances function returns the sum of the advances, and writes each where the array is not nil. They are
  the font's ideal metrics, scaled and transformed [adv].
- D8. The bounding rectangles function returns the overall rectangle of the glyphs, writes each where the array is
  not nil, and returns the null rectangle on error. They are the design metrics transformed [rects].
- D9. A copy of size 0 keeps the size of the original, a nil matrix keeps its matrix, and a descriptor adds
  attributes [copy].

## Facts of the test font files

Read from the files in `conformance/fonts/` (units of 1/2048 em). These are not statements about Core Text.

| Font | `head` box (xMin, yMin, xMax, yMax) | `post` underline position, thickness | italic angle | glyphs |
|---|---|---|---|---|
| Liberation Sans Regular | -1114, -621, 2666, 2007 | -67, 150 | 0 | 2620 |
| Liberation Sans Bold | -987, -771, 2671, 2116 | -2, 215 | 0 | 2620 |
| BIZ UDGothic Regular | 0, -246, 2048, 1802 | -246, 102 | 0 | 13932 |

| Character | Liberation Regular: glyph, advance, glyph box | BIZ Regular: glyph, advance, glyph box |
|---|---|---|
| space | 3, 569, empty | 2, 1024, empty |
| `A` | 36, 1366, (4, 0, 1362, 1409) | 35, 1024, (33, -51, 994, 1617) |
| `V` | 57, 1366, (9, 0, 1357, 1409) | 56, 1024, (66, -73, 961, 1608) |
| `g` | 74, 1139, (86, -425, 1007, 1099) | 73, 1024, (114, -244, 901, 1186) |
| U+00E9 | 171, 1139, (87, -20, 1048, 1508) | 878, 1024, (125, -86, 877, 1608) |
| U+00A0 | 98, 569, empty | 1247, 1024, empty |
| U+0009, U+3042 | U+0009 and U+3042 not mapped | U+0009 not mapped; U+3042: 375, 2048, (182, -98, 1870, 1691) |
| glyph 0 | advance 1536, box (205, 0, 1330, 1409) | advance 2048, box (254, -246, 1794, 1802) |

Names (name table ID: value). Liberation Regular: 1 and 4 `Liberation Sans`, 2 `Regular`, 3 `Ascender - Liberation
Sans`, 5 `Version 2.1.5`, 6 `LiberationSans`, also 0 and 7 to 14; no 19 or 20. Bold: 2 `Bold`, 4 `Liberation Sans Bold`.
BIZ Regular: 1 and 4 `BIZ UDGothic` in English and `BIZ UDゴシック` in Japanese, 6 `BIZUDGothic-Regular`, also 0, 2, 3,
5, 7 to 9, 11 to 14; no 10, 19 or 20.

## Expected values

Hypotheses written before the oracle ran; "Oracle answers" overrides them. `s` is size / 2048.

- E1. Bounding box: origin (xMin·s, yMin·s), size ((xMax-xMin)·s, (yMax-yMin)·s). Liberation at 16:
  (-8.703125, -4.8515625, 29.53125, 20.53125). BIZ at 20: (0, -2.40234375, 20, 20).
- E2. Underline position and thickness: the `post` values times `s`. Liberation at 16: -0.5234375, 1.171875.
- E3. Advances: `hmtx` times `s`, height 0, no kerning, no rounding. `A` in Liberation at 16: 10.671875; `A`,`V`
  sum 21.34375.
- E4. Glyph rectangles: the glyph box times `s`, not rounded. Liberation at 16: `A` (0.03125, 0, 10.609375,
  11.0078125), `g` (0.671875, -3.3203125, 7.1953125, 11.90625).

## Unspecified: confirm with a probe

Every point is asked with a test font, whose PostScript name the probe checks first.

Metrics and sizes
- U1. The bounding box: E1, or another source or rounding. At 16 and 20, both Liberation faces and BIZ.
- U2. Underline position: E2; the position moved by half the thickness either way (Liberation at 16: -1.109375 or
  0.0625); or rounded. Thickness: E2 or rounded. The sign of the position. Liberation Bold (-2, 215) and BIZ
  (-246, 102) tell these apart.
- U3. Slant angle of the test fonts: 0 is the only value their files suggest. The sign convention and a nonzero
  angle cannot be seen with them.
- U4. Extreme sizes, for every metric above, the metrics of LineMeasure, one advance and one glyph rectangle:
  at 0.001, 0.5, 17.3, 1000 and 1000000, exactly proportional to the size, or rounded, clamped or replaced. Also the
  size read back. A negative size (-12) given to `CTFontCreateWithName` and to the copy: the size read back and the
  ascent; this may end the process, so it goes in a probe of its own.

Names
- U5. The string of each of the eighteen name keys. No rule generates them, so the domain is recorded whole.
- U6. `CTFontCopyName` for all eighteen keys on Liberation Regular and Bold and on BIZ: the value or nil. This shows
  which name ID each key reads (family, style and subfamily especially), and what an absent entry gives. A string
  that is no key: nil or not.
- U7. `CTFontCopyFullName` and `CTFontCopyDisplayName` for the three faces: equal to name ID 4, and for BIZ English
  or Japanese under the simulator's default language.

Glyph lookup
- U8. Glyph numbers and result for "A V g é": those of the file's `cmap`, result true.
- U9. A character the font lacks (U+3042 in Liberation) between two it has: glyph 0 for it, the others still
  written, result false; no other font consulted.
- U10. U+0009, U+000A, U+200B and U+00AD: the glyph of the file, 0, or another; the result.
- U11. A surrogate pair for a character neither face has (U+1F600): the two glyph slots and the result. The
  decomposed `e` + U+0301: two glyphs, or composed. A lone surrogate.
- U12. Count 0: the result, and that the buffer is untouched.

Advances
- U13. E3, against rounding or kerning, for `A`, `V`, space, U+00E9 and glyph 0; the returned sum for several
  glyphs; the same sum with a nil array; count 0.
- U14. Orientation: `default` against `horizontal`; with `vertical`, the returned sum and which field of the size
  holds the advance, for BIZ (which has vertical metrics) and Liberation (which has none).

Bounding rectangles
- U15. E4, against rounding outward or padding, for the glyphs of the table above.
- U16. An empty glyph (space): a zero rectangle at the origin, the null rectangle, or another; and whether it takes
  part in the overall rectangle with `A`.
- U17. The overall rectangle of `A`, `g`: the union of the rectangles each at the origin, or of the glyphs laid out
  by their advances. The same with a nil array. Count 0: null or zero rectangle.
- U18. With `vertical` orientation: the rectangles of `A` and `g`, BIZ and Liberation.
- U19. A glyph number beyond the font (the glyph count, 65535), for advances and rectangles: the values, the null
  rectangle, or the end of the process; a probe of its own.

The copy
- U20. Copy of a Liberation font of size 16 with size 0, 16, 32 and 12.5 and nil matrix and attributes: size read
  back, PostScript name, metrics and an advance; equality with the original and with a font created by name at the
  same size.

Orientation values
- U21. The raw values of `default`, `horizontal`, `vertical` and of the three deprecated constants, the domain
  recorded whole; `init(rawValue:)` for 0 to 3 and `UInt32.max`: nil or a value.

## Not probed

- A matrix other than nil or the identity: the target does not support one (LineMeasure.md, gaps). Inputs that would
  settle D3 and the scaling of D1, D2, D7, D8: a skew of 0.25 and a scale of 2 by 3.
- A copy with a non-nil descriptor: no descriptor can be made yet.
- NaN and infinite sizes. Buffers shorter than the count: outside the memory contract.

## Oracle answers

None yet.
