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
  several files, unregistration other than of a file registered in the process scope, the persistent and user scopes, descriptors from files or data, and error cases beyond the three
  process registration errors observed in `registration_error_details`.
- `CTFontManagerScope.session` has an entry for macOS only and no declaration.
- The type identifiers (`CTFontGetTypeID` and the like) and the functions of `CFArray`, `CFAttributedString` and
  `CFURL`.
- **Scripts**: right-to-left and complex scripts, Japanese line breaking, vertical text, font fallback for
  characters the font lacks, hyphenation, tabs. Tabs and characters requiring fallback now reach `nashiUnimplemented`
  during line or framesetter creation. The exceptions for line separators, zero-width default-ignorable characters and
  the U+2011 hyphen substitution are described in the spec memo.

## The system font's `CTFont`

The values of the system font's `CTFont` (name, metrics, the bounds of its `CTLine`) are not recorded. The call that would
record them is `CTFontCreateUIFontForLanguage`
(https://developer.apple.com/documentation/coretext/ctfontcreateuifontforlanguage(_:_:_:)), which the target does not declare.

A `CTFont` by an unknown name is Helvetica on the oracle and the default system font on the target
([system-font-fallback](../../spec/UIKit/system-font-fallback.md), A4). The probes of such a font, `UIKit/SystemFont/japanese_ctline_12`,
`_17` and `_34`, stay with their goldens and fail; the values are in [the gaps of SystemFont](../UIKit/SystemFont.md).

## Proportional Latin fonts

The oracle's app holds the two Liberation Sans files, not registered with the system (ADR-0296), and the probes
that name the font measure it.

Open, not verified against the oracle (each needs a probe the closed set does not hold):

- **`CTFontManagerUnregisterFontsForURL`, process scope.** No golden records its result or effect. To settle it:
  register `LiberationSans-Regular.ttf` from its URL, make a font, unregister twice, and record for each call the
  return value, whether the error was filled, and its domain and code; after the first call, whether
  `CTFontCreateWithName("LiberationSans", 16)` still has that PostScript name, and the width of a line made with
  the earlier font.
- **Kerning across a break that follows no space.** The recorded paragraphs show it only after a trailing space;
  the target keeps it here too. To settle it: frame "AVAVAVAVAVAV" in Liberation Sans 16 at a width that breaks
  between characters, and record each line's range, typographic width and glyph count.
- **The fit width before a trailing space that kerns with the last letter** (P-space, -37 units, 0.289 points
  at 16). To settle it: "STOP A" in Liberation Sans 16 at the typographic width of the line "STOP", and 0.1 and
  0.3 below it, with `CTFramesetterCreateFrame` and `CTFramesetterSuggestFrameSizeWithConstraints`; record the
  line ranges, each line's width and trailing white space width, and the suggested size.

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

With the Liberation Sans goldens recorded, the judge reported 139/139 PASS; no public probe of the area is left failing.

After adopting the shared CoreGraphics `CFURL = URL` alias, `make conform FILTER=CoreText/LineMeasure`
reported 138/138 PASS, including `object_equality`. No current public probe requires a CFURL reference type
to pass. Its reference representation remains deferred to `CoreFoundation/TypesTrial`.

- Review finding open, not verified against the oracle: `Sources/CoreText/CTFramesetter.swift`:87: `CTFramesetterCreateFrame` with kerned text across a hard line break ("A\nV" and "A \nV" in Liberation Sans 16): whether the earlier line's typographic width and trailing white space width are free of the pair with the next paragraph's first glyph is not verified against the oracle; the target currently includes that pair.
