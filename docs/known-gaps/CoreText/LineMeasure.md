<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/LineMeasure

The area measures Latin strings in one test font. What follows is documented Core Text API that the area
leaves to a later item. None of it has an entry in `api-docs/CoreText.json` or a declaration unless the line
says so. Read from the topic lists under https://developer.apple.com/documentation/coretext on 2026-12-19.

## For a later item

- **Attributes** of an attributed string other than `kCTFontAttributeName`: kerning, tracking, ligature,
  colors, underline, baseline, superscript, language, writing direction, glyph info, run delegates, and
  `CTParagraphStyle` with alignment, indents, tab stops, line spacing and line break mode. Strings with more
  than one font. The default font of text without the attribute, which the documentation names as Helvetica 12
  and which is no test font.
- **Truncation and justification**: `CTLineCreateTruncatedLine`, `CTLineTruncationType`,
  `CTLineCreateJustifiedLine`, `CTLineGetPenOffsetForFlush`.
- **Runs**: `CTRun`, `CTLineGetGlyphRuns`.
- **Drawing**: `CTLineDraw`, `CTFrameDraw`, `CTFontDrawGlyphs`, `CTFontCreatePathForGlyph`.
- **Other measures of a line**: `CTLineGetBoundsWithOptions`, `CTLineGetImageBounds`, and the positions
  `CTLineGetStringIndexForPosition`, `CTLineGetOffsetForStringIndex`, `CTLineEnumerateCaretOffsets`.
- **Typesetter**: `CTTypesetter`, `CTFramesetterCreateWithTypesetter`, `CTFramesetterGetTypesetter`.
- **Frames**: `CTFrameGetPath`, `CTFrameGetFrameAttributes`, the frame attribute keys, `CTFrameProgression`,
  `CTFramePathFillRule`, and paths other than one upright rectangle. Non-nil frame attributes cannot be used:
  `CFDictionary` is a name without members in `CoreGraphics`.
- **Fonts**: `CTFontDescriptor` and creation from it, the eight initializers of `CTFont`, creation from a
  `CGFont`, with options, for a string, for the user interface, and as a changed copy; traits, variations,
  features, tables, character sets, glyph lookup, advances and bounds; the full, display and localized names;
  the bounding box, underline and slant metrics. A font matrix other than nil or the identity.
- **Font manager**: everything but `CTFontManagerRegisterFontsForURL` in the process scope: registration of
  several files, unregistration, the persistent and user scopes, descriptors from files or data, the error codes.
- `CTFontManagerScope.session` has an entry for macOS only and no declaration.
- The type identifiers (`CTFontGetTypeID` and the like) and the functions of `CFArray`, `CFAttributedString` and
  `CFURL`.
- **Scripts**: right-to-left and complex scripts, Japanese line breaking, vertical text, font fallback for
  characters the font lacks, hyphenation, tabs.

## Not verified against the oracle: proportional Latin fonts

Measuring with a font of proportional advances and kerning (Liberation Sans) is **not verified against the
oracle**. Unit tests on the target show it under the assumptions A1 to A4 of the spec memo; that is no statement
that the simulator answers the same. Open are kerning, the table the metrics come from, a leading other than
0 in line heights, and breaks in a kerned paragraph.

The simulator's app carries only the two BIZ UDGothic faces. These public probes name Liberation Sans. They and their
goldens, which record the font as unavailable, stay as they are. The target can register the files and measures them,
so the probes may fail there:

- `font_metrics_proportional`, `font_name_proportional`, `registration_results`
- `line_pair_kerning`, `line_space_kerning`, `line_ligatures`
- `break_paragraph_regular`, `break_paragraph_bold`
- `suggest_line_heights_proportional`, `suggest_line_heights_proportional_fractional`
- `frame_origins_proportional`, `suggested_frame_fit_proportional`

`font_name_matching` has the name too, but only in the list that a fallback is compared with, and its golden holds.

`harness/oracle-more-test-fonts` brings the fonts into the simulator's app and has the probes recorded afresh. Until then no
further probe that needs another font file inside the simulator is written.

## Public conformance

The new BIZ probes answer U40 to U44 of the spec memo. The latest target run reported 91/133 PASS and 42 FAIL.
The `scope_values` probe now passes after freezing the stored layout of `CTFontManagerScope` for cross-module
`BitwiseCopyable` lowering. The target test `test_coretext_liberation_sans_measurement` passes, including explicit
registration of the BIZ regular face from the source tree and a fractional-size frame measurement. The public
behavior probes below return `testFontAvailable=false` instead of the BIZ measurements in the goldens. Their
font setup needs to supply the font file to the target process. No probe or golden was changed by the implementation.

- `break_below_glyph_width`, `break_bundled_paragraph`, `break_comma_context`, `break_exact_widths`, `break_forced`,
  `break_fractional`, `break_long_words`, `break_multiple_spaces`, `break_punctuation`, `break_special_spaces`
- `font_identity_matrix`, `font_metrics_bold`, `font_metrics_default_fractional`, `font_metrics_regular`, `font_name_matching`
- `frame_cast_lines`, `frame_empty`, `frame_fractional_baselines`, `frame_height_limits`, `frame_height_thresholds`,
  `frame_origin_buffer`, `frame_origins`, `frame_requested_ranges`
- `line_bold_fractional`, `line_empty`, `line_fixed_width`, `line_fractional_width`, `line_metrics_glyphs`, `line_newlines`,
  `line_optional_metric_pointers`, `line_trailing_spaces`, `line_unicode_composition`, `object_equality`
- `suggest_empty`, `suggest_forced_breaks`, `suggest_fractional_baselines`, `suggest_height_limit`, `suggest_height_thresholds`,
  `suggest_line_heights_fractional`, `suggest_ranges`, `suggest_widths`, `suggested_frame_fit`

The Liberation Sans probes currently pass by recording unavailability on the target as well. The target test independently
verifies actual measurement when the font file is supplied. They may fail after font setup is repaired, as allowed by the item.
