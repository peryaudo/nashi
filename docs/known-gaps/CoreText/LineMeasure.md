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

## Oracle coverage requiring repair

The following public probes have goldens that record unavailable Liberation Sans
files. The target can register these files, so a simulator bundle containing the
fonts as unregistered resources and a fresh oracle run are needed to compare the values.
The oracle bundle function currently transports only the pinned BIZ faces. A harness
item must add both Liberation Sans files as ordinary resources, without adding them
to `UIAppFonts`, so explicit process registration can be observed.

- `font_metrics_proportional`, `font_name_proportional`, `registration_results`
- `line_pair_kerning`, `line_space_kerning`, `line_ligatures`
- `break_paragraph_regular`, `break_paragraph_bold`
- `suggest_line_heights_proportional`, `suggest_line_heights_proportional_fractional`
- `frame_origins_proportional`, `suggested_frame_fit_proportional`

## Public conformance blockers

The first target run reported 78/125 PASS, 47 FAIL. The following 46
behavior probes fail to compile because their cleanup calls
`CTFontManagerUnregisterFontsForURL` under `#if os(iOS)`, which also
selects the Nashi target. Unregistration is outside the declared API in
this item. The probe setup now guards simulator-only cleanup with `canImport(Darwin)`;
the Linux target retains its process registrations, as described in the spec memo.
A fresh oracle and target judge run must verify the repair.

- `break_below_glyph_width`, `break_exact_widths`, `break_forced`,
  `break_fractional`, `break_long_words`, `break_multiple_spaces`,
  `break_paragraph_bold`, `break_paragraph_regular`, `break_punctuation`
- `font_identity_matrix`, `font_metrics_bold`, `font_metrics_default_fractional`,
  `font_metrics_proportional`, `font_metrics_regular`, `font_name_matching`,
  `font_name_proportional`
- `frame_cast_lines`, `frame_empty`, `frame_height_limits`, `frame_origin_buffer`,
  `frame_origins`, `frame_origins_proportional`, `frame_requested_ranges`
- `line_empty`, `line_fixed_width`, `line_fractional_width`, `line_ligatures`,
  `line_metrics_glyphs`, `line_newlines`, `line_optional_metric_pointers`,
  `line_pair_kerning`, `line_space_kerning`, `line_trailing_spaces`,
  `line_unicode_composition`
- `object_equality`, `registration_results`, `suggest_empty`,
  `suggest_forced_breaks`, `suggest_height_limit`, `suggest_line_heights_fractional`,
  `suggest_line_heights_proportional`, `suggest_line_heights_proportional_fractional`,
  `suggest_ranges`, `suggest_widths`, `suggested_frame_fit`,
  `suggested_frame_fit_proportional`

The remaining probe, `scope_values`, is reported as a build failure with
no compiler diagnostic placed in a probe. An isolated rerun with explicit typed
intermediates still aborted in SIL generation: `Non-trivial type with BitwiseCopyable
conformance!?: CTFontManagerScope`. The original source and oracle golden are
retained. The target implementation or toolchain must repair lowering of this type.
The declaration compile probes and other public probes were judged in the same run.
