<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/LineMeasure

Spec memo for measuring a Latin string set in one test font: a `CTFont` by name with its metrics, the typographic
bounds of a `CTLine`, and the size, the line breaks and the line origins that a `CTFramesetter` gives for a width
(PROMPT.md §7.6 step 2). Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-19): oracle answers appear below. The original
expected values were hypotheses.

## Sources

Read 2026-12-19, at most one page per second; the reference pages as their DocC data. `CT` is
`https://developer.apple.com/documentation/coretext`, `CF` is `https://developer.apple.com/documentation/corefoundation`,
`PG` is `https://developer.apple.com/library/archive/documentation/StringsTextFonts/Conceptual/CoreText_Programming`.

| Tag | Page |
|---|---|
| [CT] | CT |
| [Font], [Line], [Setter], [Frame] | CT/ctfont, CT/ctline, CT/ctframesetter, CT/ctframe |
| [name] | CT/ctfontcreatewithname(_:_:_:) |
| [metric] | CT/ctfontgetsize(_:), ctfontgetascent(_:), ctfontgetdescent(_:), ctfontgetleading(_:), ctfontgetunitsperem(_:), ctfontgetcapheight(_:), ctfontgetxheight(_:) |
| [names] | CT/ctfontcopypostscriptname(_:), CT/ctfontcopyfamilyname(_:) |
| [reg] | CT/ctfontmanagerregisterfontsforurl(_:_:_:) |
| [scope] | CT/ctfontmanagerscope and its member pages |
| [key] | CT/kctfontattributename |
| [mkline] | CT/ctlinecreatewithattributedstring(_:) |
| [bounds] | CT/ctlinegettypographicbounds(_:_:_:_:) |
| [trail] | CT/ctlinegettrailingwhitespacewidth(_:) |
| [lrange], [lcount] | CT/ctlinegetstringrange(_:), CT/ctlinegetglyphcount(_:) |
| [mkset] | CT/ctframesettercreatewithattributedstring(_:) |
| [suggest] | CT/ctframesettersuggestframesizewithconstraints(_:_:_:_:_:) |
| [mkframe] | CT/ctframesettercreateframe(_:_:_:_:) |
| [lines], [origins] | CT/ctframegetlines(_:), CT/ctframegetlineorigins(_:_:_:) |
| [frange], [visible] | CT/ctframegetstringrange(_:), CT/ctframegetvisiblestringrange(_:) |
| [CFR] | CF/cfrange and its member pages, CF/cfrangemake(_:_:), CF/cfindex |
| [CFA], [CFS], [CFU], [CFE] | CF/cfarray, CF/cfattributedstring, CF/cfurl, CF/cferror |
| [Over], [Layout] | PG/Overview/Overview.html, PG/LayoutOperations/LayoutOperations.html |

## Scope

The 88 entries of `api-docs/CoreText.json`: 23 functions of Core Text, `kCTFontAttributeName`, the classes `CTFont`,
`CTLine`, `CTFramesetter` and `CTFrame` with `Equatable` and `Hashable`, the enumeration `CTFontManagerScope`, and
the Core Foundation names below. `CTFrame` is here because the lines of a framesetter are only reachable through it.

What the area leaves out is in [the gaps file](../../known-gaps/CoreText/LineMeasure.md): other attributes,
paragraph styles, truncation, runs, drawing, the typesetter, font descriptors, the initializers of `CTFont`.

How the entries were transcribed: a platform without a version on the page is left out of `availability`; `==`,
`hash(into:)`, `hashValue` and `rawValue` have no member page here and carry `requirementOf` with the
protocol's page. `CTFontManagerScope.session` is listed for macOS only, so its `iOS` is null, and it has neither
a compile probe nor a declaration. `CTFont` has eight initializers on its page that have no entries.

## Core Foundation types

The signatures name `CFIndex`, `CFRange`, `CFArray`, `CFAttributedString` and `CFURL`. No module under `Sources/`
declared them, so this module does, with entries here (ADR-0180, decision 4). `CFString` and `CFDictionary` come
from `CoreGraphics`, `CFError` from Foundation's `NSError.h`.

- `CFArray`, `CFAttributedString` and `CFURL` are toll-free bridged with `NSArray`, `NSAttributedString` and
  `NSURL` [CFA] [CFS] [CFU]. App code writes `string as CFAttributedString`, `url as CFURL` and
  `CTFrameGetLines(frame) as! [CTLine]`. They are committed as aliases of the Foundation classes, which is meant to make these
  casts compile and leaves the types without a reflected name of their own. `CFString` is an alias of `String` for the
  same reason ([CGColor.md](../CoreGraphics/CGColor.md)).
- `api-docs/ImageIO.json` also has entries for `CFArray`, and `api-docs/CoreGraphics.json` for `CFURL`, from baseline
  areas with no declaration. The item that declares them there must make them the same type or move these.
- `CFRange` has a location and a length, both `CFIndex`, which is `Int` [CFR]. The page lists `Sendable` and
  `BitwiseCopyable` and no `Equatable`: probes record the two numbers.

## Documented behavior

Fonts
- D1. `CTFontCreateWithName` always answers with a font. A PostScript name is preferred, other kinds of name
  are matched as a fallback, and without an exact match the best one is taken. [name]
- D2. Size 0 means 12. A nil matrix means the identity. [name]
- D3. The size that is read back is the one given at creation. [metric]
- D4. Ascent, descent, leading, cap height and x-height are the font's metrics scaled by the size and the
  matrix. Units per em are not scaled. [metric] No page says from which table of the font they come, or
  that the descent is positive.
- D5. Registration makes the fonts of a file findable and answers whether it succeeded. On failure the error
  pointer is filled. [reg] In the process scope it lasts as long as the process. [scope]
- D6. Fonts may be used from several threads at once, lines, framesetters and frames from one. [CT]

The attributed string
- D7. The value under `kCTFontAttributeName` is a `CTFont`. Text without it is set in Helvetica 12. [key]

Lines
- D8. A line is made from an attributed string without any breaking. [mkline]
- D9. `CTLineGetTypographicBounds` returns the width, and fills ascent, descent and leading where the pointers are
  not nil. [bounds]
- D10. A line broken to a width may be wider than it because of white space at its end. The width of that
  white space can be asked for. [trail] So the typographic width includes it.
- D11. The string range of a line is the part of the original string its glyphs come from. [lrange]
- D12. The glyph count is the sum over the runs. [lcount]

Framesetter
- D13. A length of 0 in the string range means: go on until the text or the space runs out. This holds for the
  suggested size and for a frame. [suggest] [mkframe]
- D14. The suggested size is what the range needs under the constraints. The largest finite `CGFloat` in a
  dimension means no limit there. The fit range is the part of the string that fit. [suggest]
- D15. A frame is filled with lines until the text ends or no more fits. [mkframe] Lines are broken
  automatically. [Layout]
- D16. The lines of a frame come as an array of `CTLine`, an empty one if there are none. [lines]
- D17. The origin of a line is relative to the origin of the bounding box of the frame's path. Range length 0
  copies from the start index to the last line. [origins]
- D18. The string range of a frame is the range that was asked for, the visible one the range that fit. The
  next frame of a chain starts where the visible range ends. [frange] [visible]
- D19. Text that needs unreasonable effort is not typeset by default. [mkset] No limit is given; inputs here
  stay below 2,000 characters.

## The test fonts

Read from the files in `conformance/fonts/`, in units of 1/2048 em. These are facts of the files and not of Core Text.

| Font (PostScript name) | `hhea` asc / desc / gap | `OS/2` typo | `OS/2` win | x-height | cap height |
|---|---|---|---|---|---|
| `BIZUDGothic-Regular`, `BIZUDGothic-Bold` | 1802 / -246 / 0 | 1802 / -246 / 0 | 1802 / 246 | 1108 | 1567 |
| `LiberationSans`, `LiberationSans-Bold` | 1854 / -434 / 67 | 1491 / -431 / 307 | 1854 / 434 | 1082 | 1409 |

- **BIZ UDGothic** has the family name `BIZ UDGothic`. Each Latin character measured here advances 1024, so `n` characters at
  size 20 are `10 n` wide. It has no kerning. Breaks can be placed exactly with it, but its
  metric tables agree with one another and cannot show which of them Core Text reads.
- **Liberation Sans** has the family name `Liberation Sans`. Its tables disagree, its advances are proportional, and it has
  pair kerning in `GPOS` and `kern`, but no `liga` feature. Advances in the regular face: A, V 1366, T 1251, W 1933, a, e, o 1139,
  space 569. Pairs: AV, VA, 11 -152, To, Te -227, Wa -76, space-A -113, P-space -37.

How a probe comes to a test font
- The oracle's app bundles the two BIZ files and names them in `UIAppFonts` (`oracle/OracleHost/run.py`,
  `bundle`), so `CTFontCreateWithName` should find them there.
- Liberation is sent to the Mac with the tree, but is neither in the app's bundle nor registered. A probe has to
  register the file, for which it needs its path. Whether a path built from `#filePath` can be read inside the simulator
  is not known.
- On the Linux target nothing is registered before the probe. Each probe that uses a font registers it first, in the process
  scope, and ignores the answer (U4), then checks the PostScript name of the font it got before it
  measures. A wrong name means a fallback font, whose numbers must not become a golden of a test font.
- If no path can be had, the BIZ probes stand, and the Liberation questions (marked **L**) are reported as needing a
  change of the harness, which no product item makes.

## Expected values

Hypotheses for the implementation until the goldens are there.

- N1. Metrics are the `hhea` values times size / 2048, with the descent positive. Liberation Sans at 16: ascent
  14.484375, descent 3.390625, leading 0.5234375. With the `OS/2` typo values it would be 11.6484375, 3.3671875,
  2.3984375. BIZ at 20: 17.59765625, 2.40234375, 0.
- N2. The width of a line is the sum of the advances and the kerning, scaled and not rounded. "AV" in Liberation
  Sans at 16: 20.15625 with kerning, 21.34375 without.
- N3. A line breaks at the last opportunity at which the text without its trailing white space is not wider than
  the width. The white space stays with the line it ends.
- N4. The suggested width is that of the widest line, the height the sum of the line heights.

## How the probes are to record

- Widths, heights, metrics and origins as numbers, under the text tolerance of PROMPT.md §7.3. Ranges as location
  and length, exactly. Never a description of an object.
- Per line of a frame: range, width, ascent, descent, leading, trailing white space width, glyph count, origin.
- A string is given as `NSAttributedString(string:attributes:)` with the key
  `NSAttributedString.Key(kCTFontAttributeName as String)` over the whole string, unless the probe is about its absence.
- The frame's path is `CGPath(rect:transform:)` with the origin (0, 0) unless the probe is about the origin.
- No infinite, NaN or negative sizes and widths (PROMPT.md and the goal ask for ordinary strings). No limit is
  given as `CGFloat.greatestFiniteMagnitude` [suggest], and is used for the suggested size only.

## Unspecified: confirm with a probe

Fonts
- U1. **L** The table behind ascent, descent and leading: the two candidates of N1, or others. At sizes 10, 12, 16, 17 and 100,
  in both faces: scaled exactly, or rounded to whole or fractional points.
- U2. Cap height and x-height: from `OS/2` (BIZ at 20: 15.302734375 and 10.8203125), or measured on glyphs. Sign of the descent.
- U3. The name: PostScript name, family name, full name ("Liberation Sans Bold", "BIZ UDGothic Bold"), and
  the PostScript name in other letter case: which font comes back, by its PostScript name. An unknown name and an empty name: record only whether the PostScript name
  is one of the test fonts, since the fallback is a system font.
- U4. Registration: the result for a file registered for the first time, for one registered before (the BIZ files are, through the
  app), for a path without a file, for a file that is no font; and whether the error pointer was filled each time.
- U5. Size 0 reads back as 12, or as 0 with the metrics of 12. Fractional sizes (12.5) are kept.
- U6. Equality and hash of two fonts created with the same name and size, with another size, with another face.
  Likewise of two lines, framesetters and frames from the same string: by value, or by identity.
- U7. The raw values of `CTFontManagerScope`. No rule generates them, so the domain is recorded whole: `none`, `process`,
  `persistent`, `user`; whether `user` equals `persistent`; and `init(rawValue:)` for 0 to 5 and `UInt32.max`: nil or a value.
- U8. The text behind `kCTFontAttributeName`.

A line
- U9. Width, with BIZ at 20: "a", "Hello", "Hello world", at 13 as well. Exact multiples of the half em, or rounded per
  glyph or per line.
- U10. **L** N2: "AV", "To", "11", "Wa", "Hello, World", "Population: 123,456,789": kerning on or off without a kerning
  attribute. "T" + "o" as two lines gives the width without it.
- U11. **L** Kerning with a space: "P A" against "P", " ", "A" alone (pairs of -37 and -113).
- U12. **L** "fi", "office": glyph count and width; these fonts have no `liga`, so the count is the number of characters.
- U13. Trailing white space: "ab", "ab ", "ab   ", " ab", "   ", and a no-break space at the end ("ab\u{00A0}"). Included in the
  typographic width or not; what the trailing white space width counts; whether leading spaces count.
- U14. The empty string: width, the three metrics (0, or those of some font), range and glyph count. The string has
  no characters, so it carries no font.
- U15. A line from a string with a line feed inside and at the end ("ab\ncd", "ab\n"): whether the line feed has a
  glyph and a width, and whether the range covers the whole string.
- U16. A precomposed and a decomposed "é" (U+00E9; U+0065 U+0301): width, glyph count, and the range in UTF-16 units.
- U17. The ascent, descent and leading of a line against those of its font, for "a" and "Ag": equal, or from the glyphs.

Line breaks, with BIZ at 20, where a character is 10 wide
- U18. "aaa bbb ccc" at the widths 110, 109.5, 80, 70, 69.5, 40, 30, 29.5: the ranges. 70 fits "aaa bbb" exactly without its
  trailing space. Candidates: N3; or the space must fit too; or a strict comparison. At 30 each line is one
  word and its space.
- U19. Where the break comes after several spaces ("aaa    bbb" at 30 and 50), and the next line's start: after all of them,
  or after those that fit.
- U20. A word wider than the width ("abcdefghij" at 45; "ab cdefghijk" at 45): broken between characters after the last that fits,
  or left whole and wider. In the second string: whether "ab" stays alone on its line.
- U21. A width below one character (5) for "abc": one character per line, no line at all, or an endless frame
  cut by the height. With frame heights of 1000.
- U22. Breaks inside a word without a space: hyphen-minus ("well-known fact" at 60), slash ("and/or both" at 50), comma without a space
  ("aa,bb cc" at 40), soft hyphen, no-break space ("aaa\u{00A0}bbb ccc" at 70), zero width space. For each: a break there or not,
  and the side the character falls on.
- U23. Forced breaks: line feed, carriage return, both together, U+2028, U+2029. Which end a line, whether the pair
  counts once, and to which line's range they belong. "aaa\n\nbbb": range and height of the empty line. "aaa\n": whether a second,
  empty line follows.
- U24. A break at the exact width under fractional advances: "aaa bbb" at 13, 45.5 wide, at 45.5 and 45.49.
- U25. **L** A paragraph of some 200 characters at 100, 150, 200 and 300, regular and bold: ranges of all lines.
  Breaking at the first place where N3 fails, against a choice that balances the whole paragraph. The kerning
  between a word and a space it loses at a break may differ from the unbroken line (U11).
- U26. The width of each line of a frame with its trailing space, and the trailing white space width, against U13.

The suggested size
- U27. N4: for U18 and U23 with unlimited height. The width: the widest line with or without its trailing
  space, or the constraint. Exact, or rounded up to a whole point. "ab   " without a width limit: 20 or 50.
- U28. **L** The height of 1, 2, 3 and 10 lines, at 16 and 17: the sum of ascent, descent and leading, with the leading after the last line or
  not; each line rounded, or the sum rounded, or neither. The candidates of one line at 16 in Liberation are 17.875, 18.3984375 and 18 or 19 rounded.
  BIZ has no leading, but its 13 (ascent 11.4384765625, descent 1.5615234375) shows rounding of the parts.
- U29. A height for fewer lines than the text has ("aaa bbb ccc" at 30 wide, heights 0, 10, 20, 39.5, 40, 59, 60): the fit range and the
  returned height. Whether a line that fits only in part counts, and whether 0 is no room or no limit.
- U30. String ranges: (0, 0), (4, 0), (4, 3), (0, 5) in "aaa bbb ccc": the size, and whether the fit range starts at the location asked
  for. The whole range (0, 11) against (0, 0).
- U31. The empty string and the range (11, 0) at its end: the size and the fit range.
- U32. Whether a frame of exactly the suggested size shows all of the text. For U18, U23, U25.

Frames
- U33. Origins. In a rectangle of height 200 with three lines: x 0; the first y at height less ascent, or rounded; the step between lines equal to the line
  height of U28 or not; for BIZ at 13 and 20, and **L** at 16 and 17.
- U34. The path's rectangle at (10, 20): origins relative to it (D17) or to the space of the path.
- U35. `CTFrameGetLineOrigins` with the ranges (0, 0), (1, 0), (1, 1) of three lines: what each writes. The buffer has room for three and is
  filled with (-1, -1) before.
- U36. A frame too low for the text: the number of lines, the visible range against the range, at the heights of U29. The
  same count as the suggested size gives, or not.
- U37. `CTFrameGetStringRange` after asking for (0, 0): the numbers asked for, or the length of the text. Likewise (4, 0).
- U38. The string range of the lines of a frame made from the range (4, 0): counted from the start of the whole
  string, or of the range.

Declarations
- U39. `as CFAttributedString`, `as CFURL`, `CTFrameGetLines(frame) as! [CTLine]` and `as? [CTLine]` compile and give the lines back
  in order. With `import CoreText` alone `CGFloat`, `CGSize` and `CGPath` are visible: here `CoreText` exports
  `CoreGraphics` again, which no page says.

## Not probed

- Out-of-bounds string ranges, line indexes beyond the count and attribute values of another type than
  `CTFont`: no page allows them, and each may end the process. Inputs that would settle them: the range (12, 0)
  and (0, 12) in an 11-character string; a `String` under the font key.
- The persistent and user scopes, which change the device beyond the process.

## Probe coverage before the oracle

The public behavior probes separate font metrics and name lookup, registration and scope values, line
measurements, the break opportunities and fractional width thresholds, constrained suggested sizes, and
frame ranges and origins. They exercise the bridged types and compare equality and hash consistency without
recording a hash value. The protected sample varies font sizes, words, whitespace, composed characters,
width thresholds, explicit breaks, height constraints, requested ranges, origins and equality inputs from
these same public behaviors.

The file lookup tries the app bundle, a location relative to the probe source and the checkout-relative
font directory. The probes check the returned PostScript name before recording metrics. If the simulator
cannot locate a font, the probe records its unavailability instead of measuring a fallback. Liberation
measurements and first registration therefore depend on the oracle having access to the files (U1, U4,
U10–U12, U25, U28, U33). The oracle must settle this before those measurements can be used.

On the simulator (`canImport(Darwin)`), a successful explicit process registration is undone at the end of a probe using
`CTFontManagerUnregisterFontsForURL` (https://developer.apple.com/documentation/coretext/ctfontmanagerunregisterfontsforurl(_:_:_:)).
A registration that was already present is left in place. On the target, per-probe registration establishes
the test-font state described above, pending the separate unregistration API in the gaps file. The registration
error probe removes its temporary non-font fixture before returning. No probe records a filesystem path.

## Oracle answers

The public goldens establish the following for BIZ UDGothic. The proportional-font
goldens instead record `testFontAvailable = false`; the proportional metric table,
kerning, paragraph wrapping and leading questions remain open.

- U1–U2, U5: `font_metrics_regular`, `font_metrics_bold` and
  `font_metrics_default_fractional` show linear scaling, positive descent and
  the cap and x-height values from the font table. Zero size becomes 12.
- U3: `font_name_matching` shows case-insensitive PostScript matching, family
  matching to regular, and full-name matching to bold. Unknown and empty names
  do not select either test face.
- U4: `registration_results` shows false with an error for an already registered
  file, a nonexistent file and a non-font file. First successful registration is
  still unobserved.
- U6: `object_equality` shows font equality by face and size, identity equality
  for setters, and equal but differently hashed independently created lines
  and frames with matching content.
- U7–U8: `scope_values` records 0, 1, 2, 2 for the named values, and round trips
  even the unnamed UInt32 values tested. `font_attribute_key` records NSFont.
- U9, U13–U17: `line_fixed_width`, `line_fractional_width`,
  `line_trailing_spaces`, `line_empty`, `line_newlines`,
  `line_unicode_composition` and `line_metrics_glyphs` show the unrounded
  half-em advances, trailing space included in width (including NBSP),
  zero metrics on empty lines, zero advance but one glyph per line feed,
  composed and decomposed acute e as one glyph and respective UTF-16 ranges,
  and font metrics independent of glyphs.
- U18–U24, U26: `break_exact_widths`, `break_multiple_spaces`,
  `break_long_words`, `break_below_glyph_width`, `break_punctuation`,
  `break_forced` and `break_fractional` establish breaks at fitting words
  excluding trailing spaces, with all following spaces retained, character
  fallback when no word fits, at least one character even at narrow widths,
  opportunities at hyphen and slash, and explicit line separators included
  in the preceding line. CRLF is one break, without a final empty line.
- U27–U32: `suggest_widths`, `suggest_forced_breaks`,
  `suggest_line_heights_fractional`, `suggest_height_limit`,
  `suggest_ranges`, `suggest_empty` and `suggested_frame_fit` show width
  excluding trailing spaces, and heights consistent with a rounded baseline
  and ceiling of the descent-inclusive final extent. Height zero is unlimited
  for suggestions. At size 20, exact multiples of 20 can fit one fewer line
  than the nominal height suggests. Requested range locations are preserved.
- U33–U38: `frame_origins`, `frame_origin_buffer`, `frame_height_limits`,
  `frame_requested_ranges` and `frame_empty` show a rounded first baseline,
  origins relative to the path bounding box, zero origin-range length meaning
  all remaining lines, requested zero string length expanded to the text end,
  and absolute line ranges.

## Remaining observation needs

The proportional-file lookup needs an oracle bundle path so the probes record
actual Liberation Sans values rather than availability. The oracle host's `bundle`
function copies only the two pinned BIZ faces to the simulator app and registers them
via `UIAppFonts`. Its Swift source staging does not transport arbitrary files as app
resources. A harness item must copy `conformance/fonts/LiberationSans-Regular.ttf`
and `conformance/fonts/LiberationSans-Bold.ttf` into the signed app as ordinary,
unregistered resources, leaving `UIAppFonts` limited to BIZ. The existing bundle
lookup will then find them, and the registration probe can observe first registration.
Both files already exist with their OFL notice. This repair needs a harness change
because the area probes cannot alter app bundling. Embedding repeated copies of the
font files in Swift sources would bypass the test-font resource mechanism and increase
compile cost. Until the bundle change, the proportional goldens remain availability
observations and do not settle the proportional measurement questions.

The unsigned scope raw-value initializer round-trips the sampled unknown values.
The isolated target build log for `scope_values` identifies a compiler assertion during
SIL generation: `Non-trivial type with BitwiseCopyable conformance!?: CTFontManagerScope`.
Explicit typed intermediate values did not avoid the assertion during a fresh isolated
judge invocation. The probe's original expressions are retained because the failure
is in lowering the type and there is already an oracle golden for those expressions.
The target's implementation or toolchain must resolve the lowering failure before
this probe can be compared.
Nonidentity matrices, nonfinite/negative dimensions and font sizes remain unobserved.
