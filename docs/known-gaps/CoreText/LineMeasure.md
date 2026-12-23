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
  and which is no test font. Nonempty strings with these unsupported attributes or without the font attribute reach
  `nashiUnimplemented`.
- **Truncation and justification**: `CTLineCreateTruncatedLine`, `CTLineTruncationType`,
  `CTLineCreateJustifiedLine`, `CTLineGetPenOffsetForFlush`.
- **Runs**: `CTRun`, `CTLineGetGlyphRuns`.
- **Drawing**: `CTLineDraw`, `CTFrameDraw`, `CTFontDrawGlyphs`, `CTFontCreatePathForGlyph`.
- **Other measures of a line**: `CTLineGetBoundsWithOptions`, `CTLineGetImageBounds`, and the positions
  `CTLineGetStringIndexForPosition`, `CTLineGetOffsetForStringIndex`, `CTLineEnumerateCaretOffsets`.
- **Typesetter**: `CTTypesetter`, `CTFramesetterCreateWithTypesetter`, `CTFramesetterGetTypesetter`.
- **Frames**: `CTFrameGetPath`, `CTFrameGetFrameAttributes`, the frame attribute keys, `CTFrameProgression`,
  `CTFramePathFillRule`, and paths other than one upright rectangle. Non-nil frame attributes cannot be used:
  `CFDictionary` is a name without members in `CoreGraphics`. The frame APIs reach `nashiUnimplemented` for unsupported
  paths or non-nil frame attributes.
- **Fonts**: `CTFontDescriptor` and creation from it, the eight initializers of `CTFont`, creation from a
  `CGFont`, with options, for a string, for the user interface, and as a changed copy; traits, variations,
  features, tables, character sets, glyph lookup, advances and bounds; the full, display and localized names;
  the bounding box, underline and slant metrics. A font matrix other than nil or the identity.
- **Font manager**: everything but `CTFontManagerRegisterFontsForURL` in the process scope: registration of
  several files, unregistration (but for the call the probes make to restore the process), the persistent and user scopes, descriptors from files or data, and error cases beyond the three
  process registration errors observed in `registration_error_details`.
- `CTFontManagerScope.session` has an entry for macOS only and no declaration.
- The type identifiers (`CTFontGetTypeID` and the like) and the functions of `CFArray`, `CFAttributedString` and
  `CFURL`.
- **Scripts**: right-to-left and complex scripts, Japanese line breaking, vertical text, font fallback for
  characters the font lacks, hyphenation, tabs. Tabs and characters requiring fallback now reach `nashiUnimplemented`
  during line or framesetter creation. The exceptions for line separators, zero-width default-ignorable characters and
  the U+2011 hyphen substitution are described in the spec memo.

## Not verified against the oracle: proportional Latin fonts

Measuring with a font of proportional advances and kerning (Liberation Sans) is **not verified against the
oracle**. Unit tests on the target show it under the assumptions A1 to A4 of the spec memo; that is no statement
that the simulator answers the same. Open are kerning, the table the metrics come from, a leading other than
0 in line heights, and breaks in a kerned paragraph.

The simulator's app now also holds the two Liberation Sans files, not registered with the system
(ADR-0296). The public probes that name the font, and `line_unregistered_file_kerning`, have changed
sources and wait for the oracle. Until their new goldens are recorded, the old goldens say the font is
unavailable, and none of this is verified:

- `line_unregistered_file_kerning`
- `font_metrics_proportional`, `font_name_proportional`, `registration_results`
- `line_pair_kerning`, `line_space_kerning`, `line_ligatures`
- `break_paragraph_regular`, `break_paragraph_bold`
- `suggest_line_heights_proportional`, `suggest_line_heights_proportional_fractional`
- `frame_origins_proportional`, `suggested_frame_fit_proportional`

`font_name_matching` has the name too, but only in the list that a fallback is compared with, and its golden holds.

These probes now call `CTFontManagerUnregisterFontsForURL` on the target too, which the target does not
yet declare, so they do not build there until it does. Without it a registration would stay for the later
probes of the same process, and `registration_results` and `line_unregistered_file_kerning` would depend on
their order. Open, not verified against the oracle: an entry for the function in `api-docs/CoreText.json`
and its compile probe.

## Probe setup outside the single-font scope

The earlier `break_nonbreaking_variants` included U+202F, which neither bundled BIZ face contains (the file character maps).
The oracle reported a different ascent, descent and advance for that line. Matching the simulator's fallback font is
outside this item. The probe now uses U+00A0 between digits, a character present in both bundled faces, with the U+2011
case retained because its recorded line metrics agree with BIZ. The revised oracle values use BIZ metrics throughout,
and the target probe passes.

## Public conformance

After the probe font lookup repair, review changes and the refreshed nonbreaking-space probe, the target judge
reported 138/138 PASS. The registration error, numeric punctuation, dash, nonbreaking variants and zero-width probes pass. The `scope_values` probe passes
after freezing the stored layout of `CTFontManagerScope` for cross-module `BitwiseCopyable` lowering.
The target test `test_coretext_liberation_sans_measurement` also passes, including the P-space fitting-width
regression, numeric break opportunities and unsupported-input diagnostics. After adding glyph coverage checks,
all 138 public probes and the target test still pass, including rejection of tabs, unmapped emoji and U+202F.

The unchanged Liberation Sans probes still record font unavailability on the target. The target test independently
verifies actual measurement when the font file is supplied. Those probes do not establish simulator equivalence.

After adopting the shared CoreGraphics `CFURL = URL` alias, `make conform FILTER=CoreText/LineMeasure`
reported 138/138 PASS, including `object_equality`. No current public probe requires a CFURL reference type
to pass. Its reference representation remains deferred to `CoreFoundation/TypesTrial`.
