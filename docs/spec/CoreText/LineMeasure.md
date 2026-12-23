<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/LineMeasure

Spec memo for measuring a Latin string set in one test font: a `CTFont` by name with its metrics, the typographic
bounds of a `CTLine`, and the size, the line breaks and the line origins that a `CTFramesetter` gives for a width
(PROMPT.md §7.6 step 2). Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-22): what the simulator answered is under "Oracle answers", each point with its golden,
for BIZ UDGothic and for Liberation Sans.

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

The signatures name `CFIndex`, `CFRange`, `CFArray`, `CFAttributedString` and `CFURL`. CoreText declares
the first four (ADR-0180, decision 4). `CFString`, `CFDictionary` and `CFURL` come from `CoreGraphics`,
and `CFError` from Foundation's `NSError.h`.

- `CFArray`, `CFAttributedString` and `CFURL` are toll-free bridged with `NSArray`, `NSAttributedString` and
  `NSURL` [CFA] [CFS] [CFU]. App code writes `string as CFAttributedString`, `url as CFURL` and
  `CTFrameGetLines(frame) as! [CTLine]`. The array and attributed string are aliases of the Foundation classes.
  `CFURL` is an alias of `URL` in CoreGraphics, shared with CGImage and CGDataProvider. `CFString` is an alias of
  `String` ([CGColor.md](../CoreGraphics/CGColor.md)). The reference representation of `CFURL` is deferred to
  `CoreFoundation/TypesTrial`.
- `api-docs/ImageIO.json` also has entries for `CFArray`. A declaration there must use the same type.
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
- The oracle's app bundles the two BIZ files `oracle/ORACLE_ENV.json` pins under `test_fonts` and names them in
  `UIAppFonts` (`oracle/OracleHost/run.py`, `bundle`), so `CTFontCreateWithName` finds them there.
- The two Liberation Sans files are in the oracle's app and not listed in `UIAppFonts` (ADR-0296): a probe gets
  their URLs from `Bundle.main` and registers them itself.
- On the Linux target nothing is registered before the probe. Each probe that uses a font registers it first, in the process
  scope, and ignores the answer (U4), then checks the PostScript name of the font it got before it
  measures. A wrong name means a fallback font, whose numbers must not become a golden of a test font.
- Questions marked **L** need a proportional font; "Oracle answers" has them for Liberation Sans.

## Expected values

Hypotheses written before the oracle ran. Where "Oracle answers" says otherwise, that holds (N4 does not: the height has more to it).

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
  For each of the last three cases, which error domain and code are returned, and whether the codes distinguish the causes.
  `registration_error_details` observes both fields of the error object through the documented toll-free bridge
  from `CFError` to `NSError` ([CFE], [NSError](https://developer.apple.com/documentation/foundation/nserror)).
  Failure of that bridge is recorded explicitly.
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

Left open by the first goldens, all with BIZ UDGothic
- U40. The parts of the line height at sizes where they can be told apart. The ascent and descent of BIZ add up to exactly the size,
  so at 13 and 20 every candidate gives the same step. At the sizes 14.4, 12.25 and 17.1 the step between the lines of a frame, and
  the suggested height of 1, 2 and 3 lines, differ: step 15, 12, 17 if ascent and descent are each rounded and added;
  14.4, 12.25, 17.1 if exact; 14, 12, 17 if the sum is rounded; 15, 13, 19 if each is rounded up; 15, 13, 18 if the sum is.
- U41. Breaks at a soft hyphen, a no-break space and a zero width space. At 70 the whole first word of these strings fitted, so
  nothing had to break there. At 50, with `aaa\u{00AD}bbb ccc`, `aaa\u{00A0}bbb ccc` and `aaa\u{200B}bbb ccc`: a first line that ends after the
  special character (range length 4) means an opportunity; one that takes characters of "bbb" (length 5 or 6) means none. For the soft hyphen
  also whether the line gets a visible hyphen: its width is 30 without and 40 with one.
- U42. The comma at a width where an opportunity after it would be used: "aa,bb cc" broke as "aa,b" and "b cc" at 40, which
  speaks against one; "aa, bb,cc" at 70 shows the same with a space available before: "aa, " or "aa, bb," on the first line.
- U43. A paragraph of some 200 characters of words of mixed length at 100, 150, 200 and 300 with each BIZ face at 20: ranges of
  all lines. Filling each line as far as it goes, against a choice over the whole paragraph. It takes the place of U25 for the oracle.
- U44. A height for the suggested size near the thresholds: "aaa bbb ccc" at 30 wide, size 20, heights 20.4, 20.5, 21, 40.4, 40.5, 41,
  60.4, 60.5 and 61. The fit range grows at the unrounded extent (20.40234375 and so on) or at the rounded one. The same for a frame.

- U45. Latin breaks around punctuation in numeric and alphabetic contexts. `break_numeric_punctuation` checks whether the
  hyphen-minus or slash between digits is a break opportunity, including `2026-12-19`, `10-20`, `1/2`, and longer
  fractions at widths where a break at the punctuation and a forced break within the following digits differ.
  `break_dash_variants` checks U+2010, en dash (U+2013) and em dash (U+2014). `break_nonbreaking_variants` checks
  the no-break hyphen (U+2011) between three-letter words and no-break space (U+00A0) between digits at widths
  50 and 60 in BIZ at 20. The first-line length and width distinguish an opportunity before or after the character from
  a forced break within the following word. Both bundled faces contain U+00A0 in their character maps. The earlier
  U+202F input was replaced because neither face contains it.
- U46. `suggest_zero_width`: for "aaa bbb ccc" at size 20, is a zero width constraint equivalent to an unlimited width,
  an empty result, or an overwide line per character? Record size and fit range at unlimited height and heights 0, 10, 21,
  41 and 61, alongside the same heights with an unlimited width.

## Additional public probes

The existing declaration compile probes cover the area API. The new behavior probes use only the pinned
BIZ UDGothic files and check the returned PostScript name before measuring.

- U40: `frame_fractional_baselines` and `suggest_fractional_baselines` record the origins and suggested sizes at all three fractional sizes.
- U41: `break_special_spaces` records the line ranges and widths at the narrower constraint.
- U42: `break_comma_context` records the ranges with an earlier space available.
- U43: `break_bundled_paragraph` measures a paragraph in each bundled face at the four widths.
- U44: `suggest_height_thresholds` and `frame_height_thresholds` record fit ranges and actual frame lines near the candidate thresholds.
- `line_bold_fractional` measures single-style bold Latin lines, including pairs and trailing spaces, at fractional and integral sizes.

The additional holdout coverage in this area samples paragraph wrapping in both faces and suggested height at fractional sizes,
using different strings and dimensions from the public probes.

## Not probed

- Out-of-bounds string ranges, line indexes beyond the count and attribute values of another type than
  `CTFont`: no page allows them, and each may end the process. Inputs that would settle them: the range (12, 0)
  and (0, 12) in an 11-character string; a `String` under the font key.
- The persistent and user scopes, which change the device beyond the process.
- `CTFontManagerUnregisterFontsForURL` ([unreg](https://developer.apple.com/documentation/coretext/ctfontmanagerunregisterfontsforurl(_:_:_:)),
  true on success, false otherwise): the probes ignore its result. The target returns true for a URL registered by
  the same path in the process scope and otherwise reaches `nashiUnimplemented`. Settled by the result and error of a
  first and a second unregistration of one file, by the lookup of its name afterwards, and by the width of a
  line made with a font created before.
- A kerning pair across a break that does not follow a space: the target keeps it in the width of the earlier line,
  as after a space. Settled by a frame that breaks "AVAVAVAV" in Liberation Sans between characters.
- Whether the pair of a last letter with its trailing space counts in the width that must fit, and in the suggested
  width. Settled by "STOP A" in Liberation Sans 16 at the width of the line "STOP" and 0.1 and 0.3 below it
  (the pair is 0.289 points).
- Other default-ignorable characters. A BIZ line at size 20 containing `aaa\u{2060}bbb` would settle the glyph count
  and width for a word joiner; a frame of width 50 would settle its break behavior.

## How the public probes find the font

For BIZ-only measurement probes the file lookup tries the app bundle and, on the target, searches the
ancestors of ProbeHost's working directory for `conformance/fonts/`. The public probes that name Liberation
Sans do the same on the target and keep their source-path lookup after it. The runner launches the host in an
empty directory beneath the checkout and compiles staged copies of probe sources, so a fixed number of
source-path parents or a checkout-relative path from the working directory cannot reliably locate the fonts.
An existing file is required before registration. Each registered face is checked by its PostScript name,
including when repeat registration returns false. If a file or face cannot be had, the probe records its
unavailability instead of measuring a fallback.

On the simulator (`canImport(Darwin)`), a successful explicit process registration is undone at the end of a probe with
[`CTFontManagerUnregisterFontsForURL`](https://developer.apple.com/documentation/coretext/ctfontmanagerunregisterfontsforurl(_:_:_:)).
A registration that was already present is left in place. The probes that register Liberation Sans undo it on the
target too, since the probes of a run share a process; the other probes leave their registration there. No probe records a filesystem path.

## Oracle answers

From `conformance/goldens/CoreText/LineMeasure/`, BIZ UDGothic regular at 20 unless a size is named. Names in backticks are the goldens.

Fonts
- U1, U2. `font_metrics_regular`, `font_metrics_bold`, `font_metrics_default_fractional`: ascent, descent, cap height and
  x-height are the table values times size / 2048, not rounded; the descent is positive, the leading 0. Which of the
  tables is read cannot be seen, since those of BIZ agree.
- U3. `font_name_matching`: the PostScript name matches in any letter case; the family name gives the regular face, the full name of the
  bold face the bold one. An unknown or empty name gives neither test face.
- U4. `registration_results`: false with the error filled for a file already registered, a missing file and a file that is no
  font. `registration_error_details` gives domain `com.apple.CoreText.CTFontManagerErrorDomain` in all three cases, with
  codes 105, 101 and 104, respectively. A successful first registration is shown under Liberation Sans below.
- U5. `font_metrics_default_fractional`: size 0 reads back as 12 with the metrics of 12; 12.5 is kept.
- U6. `object_equality`: fonts are equal by face and size. Two framesetters of one string are unequal. Two lines, and two frames, with
  the same content are equal, yet their hashes differ: a pair that breaks the contract of `Hashable`, and is right here.
- U7. `scope_values`: `none` 0, `process` 1, `persistent` 2, `user` 2 and equal to `persistent`. `init(rawValue:)` gives
  a value for every number asked for (0 to 5, `UInt32.max`), also where no case is named.
- U8. `font_attribute_key`: `NSFont`.

A line
- U9, U17. `line_fixed_width`, `line_fractional_width`, `line_metrics_glyphs`: the width is the sum of the advances, not rounded (71.5 for
  11 characters at 13). Ascent, descent and leading are those of the font, whatever the glyphs.
- U13. `line_trailing_spaces`: the width includes white space at both ends. The trailing white space width counts every space at the end, a
  no-break space too, and the whole of a line of spaces; leading spaces do not count.
- U14. `line_empty`: all zero, with the range (0, 0) and no glyph.
- U15. `line_newlines`: a line feed is one glyph of width 0, and the range covers the whole string. At the end it adds nothing
  to the trailing white space width.
- U16. `line_unicode_composition`: both forms of "é" are one glyph 10 wide, with ranges of length 1 and 2.

Line breaks
- U18, U24. `break_exact_widths`, `break_fractional`: a line takes the words whose width without the trailing space is at most the
  width; equal fits (70 at 70, 45.5 at 45.5; not at 69.5 and 45.49).
- U19. `break_multiple_spaces`: all spaces stay on the line they end, at 30 and at 50.
- U20, U21. `break_long_words`, `break_below_glyph_width`: a word wider than the width starts on a new line and is
  broken between characters after the last that fits. At least one character goes on each line, also if it is too wide.
- U22. `break_punctuation`: a break after a hyphen-minus and after a slash, which stay on the line before. No break after the
  comma in "aa,bb" at 40. The soft hyphen and the zero width space are 0 wide. See U41 below for their break opportunities.
- U23. `break_forced`: line feed, carriage return, the pair as one, U+2028 and U+2029 end a line and belong to it. An empty line has the
  range of its line feed, width 0 and the step of the others. No further line follows a line feed at the end.
- U26. `break_exact_widths`: the width of a line in a frame includes its trailing white space (80 for "aaa bbb "); the trailing
  white space width is 10.

The suggested size
- U27. `suggest_widths`: the widest line without its trailing white space; not the constraint. "ab   " without a limit: 20.
- U28. `suggest_widths`, `suggest_line_heights_fractional`: 21, 41, 61 and 121 for 1, 2, 3 and 6 lines at 20; 13, 26, 39 and 130 for 1, 2, 3 and 10
  at 13. This fits: first baseline at the rounded ascent, one step per further line, the descent added unrounded, the whole
  rounded up (18 + 2.40 gives 21; 11 + 1.56 gives 13). U40 below distinguishes the rounded parts.
- U29. `suggest_height_limit`, 30 wide: no limit at height 0 (all 11 characters, 61). Nothing fits at 10 and 20, with the fit range
  (0, 0) and size 0 by 0; one line at 39.5 and 40; two at 59 and 60. So a line counts only if all of it fits, by the
  extent of U28, where three lines need more than 60. U44 below narrows the threshold.
- U30, U31. `suggest_ranges`, `suggest_empty`: the fit range starts at the location asked for, and length 0 runs to the end of the text; (0, 11)
  gives the same size and fit range (0, 11) as a request of (0, 0). The empty string and the range (11, 0) give size 0 by 0 and a fit range of length 0 at the location.
- U32. `suggested_frame_fit`: a frame of the suggested size shows all of the text, for the strings of U18 and U23.

Frames
- U33, U34. `frame_origins`: x is 0, the first y the height less the rounded ascent (182 of 200 at 20, 189 at 13), then 20 and 13 down for each
  line. Moving the path to (10, 20) changes nothing.
- U35. `frame_origin_buffer`: (0, 0) and (1, 0) write to the last line, (1, 1) one origin; the rest of the buffer is not touched.
- U36. `frame_height_limits`: the same number of lines as U29 at each height, but none at height 0, where a frame has no room.
- U37, U38. `frame_requested_ranges`, `frame_empty`: a length of 0 reads back as the length to the end of the text, (4, 0) as (4, 7). The
  ranges of the lines count from the start of the whole string.

Additional observations
- U40. `frame_fractional_baselines` and `suggest_fractional_baselines`: the step is 15, 12 and 17 for sizes 14.4, 12.25 and 17.1,
  respectively, consistent with rounding ascent and descent separately and adding them. Suggested heights are 15/30/45, 13/25/37 and
  18/35/52 for one, two and three lines. Suggested width retains fractional advances (14.4, 12.25 and 17.1).
- U41. `break_special_spaces`: at width 50 the soft hyphen and zero width space end the first line at range (0, 4), width 30,
  with three glyphs. The no-break space gives a forced break at range (0, 5), width 50, with five glyphs.
- U42. `break_comma_context`: first line (0, 4), width 40, so the available space before the comma-containing word is used.
- U43. `break_bundled_paragraph`: both faces give identical ranges consistent with filling each line greedily at the four widths.
- U44. `suggest_height_thresholds` and `frame_height_thresholds`: no further line fits at 20.4/40.4/60.4, and one further line fits at
  20.5/40.5/60.5, consistent with using the unrounded extent for fit and rounding up the returned suggested height.
- `line_bold_fractional`: the bold face retains fractional advances and the font metrics for each of the measured single-style strings.

- U45. `break_numeric_punctuation`: the dates at widths 60 and 80 break after six and eight characters; the longer
  fractions at 30 and 40 break after three and four characters. These distinguish forced character breaks from break
  opportunities at the internal hyphen-minus and slash. `break_dash_variants`: U+2010, U+2013 and U+2014 end the
  first line at length four at both widths. `break_nonbreaking_variants`: U+2011 gives first line lengths four and five
  at widths 50 and 60, consistent with forced breaks. The revised numeric input with U+00A0 gives first line lengths
  five and six, with widths 50 and 60 respectively. All lines retain the BIZ metrics. There is no break opportunity
  at the nonbreaking space; the line breaks within the following digits when the expression is too wide.
- U46. `suggest_zero_width`: zero width and the largest finite width give identical fit ranges and sizes at each tested
  height; zero width means unlimited width for suggested-size measurement.

Liberation Sans, registered from the unregistered file of the oracle's app, size 16 unless a size is named
- `line_unregistered_file_kerning`: the name `LiberationSans` is not found before the file is registered.
- U1, U2. `font_metrics_proportional`: at sizes 10, 12, 16, 17 and 100, both faces, the ascent, descent and leading are the
  `hhea` values times size / 2048 and the cap height and x-height the `OS/2` values, none rounded.
- U3. `font_name_proportional`: the family name gives the regular face, "Liberation Sans Bold" the bold one, and the
  PostScript name matches in another letter case.
- U4. `registration_results`: a first registration of a file returns true and fills no error.
- U10, U11. `line_pair_kerning`, `line_space_kerning`: pair kerning is on without an attribute, pairs with a space
  included ("AV" 20.15625, "P A" 24.617188, less than its three characters alone by the pairs of -37 and -113).
- U12. `line_ligatures`: "fi" has 2 glyphs and "office" 6.
- U25. `break_paragraph_regular`, `break_paragraph_bold`, `suggested_frame_fit_proportional`: lines are filled one after
  another. A line's width and trailing white space width keep the kerning of its last space with the first glyph of
  the next line: "the lazy dog. " before "A" has the trailing width 3.5625, a space (4.445313) less the space-A pair.
- U28. `suggest_line_heights_proportional`, `suggest_line_heights_proportional_fractional`: 18, 36, 54 and 180 for 1, 2, 3
  and 10 lines at 16; 19, 39, 59 and 199 at 17. So the leading is rounded and added to the rounded ascent and descent
  in the step between lines, and is not added after the last line.
- U33. `frame_origins_proportional`: in a height of 200 the first y is 186 at 16 and 185 at 17, the steps 18 and 20.

## Target tests with a proportional font

`Tests/NashiBuildTests/CoreTextMeasure.swift` measures Liberation Sans on the target. Its values agree with the answers
above where the two overlap. Two of its expectations have no oracle answer:

- The width that decides whether text fits a line excludes the trailing white space before shaping, so a kerning pair
  of the last letter with that space (P-space) does not narrow the preceding word.
- Unregistration removes the face from lookup by name; a font made before keeps it.

## Implementation scope

The target uses the existing Swift toolchain ICU line-break iterator for general Unicode break opportunities. The BIZ oracle answers
U18 to U24, U41 to U43 and U45 establish the measured cases. Other contexts use ICU's rules pending observations. In particular,
font fallback for U+202F is outside this item's single-font scope; no fallback font metrics are inferred from a BIZ golden.

Nonempty attributed strings require a CTFont everywhere and a single equal font value throughout, with no other attributes.
Missing fonts, mixed fonts and other attributes reach `nashiUnimplemented`; the empty string still has no metrics.
Before measurement, the target checks the font's nominal glyph coverage, including canonical composition and decomposition.
Tabs and other non-line-separator controls, and characters needing fallback, reach `nashiUnimplemented` at line or framesetter
creation. The actual shaped glyphs are also checked for glyph zero. Line separators follow U15 and U23. The shaper removes
default-ignorable characters, including U+200B and U+00AD (U22 and U41). U+2011 may use the font's U+2010 glyph,
consistent with the BIZ metrics in U45. The target checks the font's coverage before HarfBuzz can synthesize a space for a
missing character such as U+202F. Other default-ignorable inputs, for example U+2060 between Latin words, remain unobserved.
Frame creation accepts the upright rectangle path and nil frame attributes. Nonrectangular paths and non-nil frame attributes
reach `nashiUnimplemented`, as does a non-nil frame attributes argument to suggested-size measurement.

## Target verification

After the BIZ lookup repair and oracle refresh, `make conform FILTER=CoreText/LineMeasure` reported 133/133 PASS.
After the review changes, five additional probes and the refreshed U+00A0 case of `break_nonbreaking_variants`,
it reported 138/138 PASS. With the Liberation goldens recorded it reported 139/139 PASS. `Tests/NashiBuildTests/CoreTextMeasure.swift`, driven by
`test_coretext_liberation_sans_measurement`, passed with explicit registration of the Liberation Sans regular face,
including the P-space fitting-width regression and the unsupported layout diagnostics. After adding glyph-coverage
checks, all 138 public probes and the same target test passed, including the tab, unmapped emoji and U+202F rejection cases.

## Remaining observation needs

- Matrices other than the identity, and nonfinite or negative sizes and dimensions, are not observed.
