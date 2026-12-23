<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/StringAttributes

Spec memo for the attributes of an attributed string that a `CTLine` and a `CTFrame` of Core Text obey: several
fonts, kerning, tracking, ligatures, baseline offset, superscript, foreground and stroke color, stroke width and
underline, with the test fonts. Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-23): the oracle has not run for this area. Everything under "Unspecified" is open.

## Sources

Read 2026-12-23 as their DocC data, at most one page per second. `CT` is
`https://developer.apple.com/documentation/coretext`.

| Tag | Page |
|---|---|
| [attrs] | CT/styling-attributed-strings, CT/string-attribute-name-constants |
| [font] | CT/kctfontattributename |
| [kern] | CT/kctkernattributename |
| [track] | CT/kcttrackingattributename |
| [lig] | CT/kctligatureattributename |
| [base] | CT/kctbaselineoffsetattributename |
| [super] | CT/kctsuperscriptattributename |
| [fg], [fromctx] | CT/kctforegroundcolorattributename, CT/kctforegroundcolorfromcontextattributename |
| [sw], [sc] | CT/kctstrokewidthattributename, CT/kctstrokecolorattributename |
| [us], [uc] | CT/kctunderlinestyleattributename, CT/kctunderlinecolorattributename |
| [style], [mod] | CT/ctunderlinestyle, CT/ctunderlinestylemodifiers, with their member pages |

## Scope

The nine attribute names declared in `Sources/CoreText/StringAttributes.swift`, `CTUnderlineStyle` and
`CTUnderlineStyleModifiers`, and what these and the three names declared earlier (`kCTFontAttributeName`,
`docs/spec/CoreText/LineMeasure.md`; the two foreground color names, `docs/spec/CoreText/LineDrawing.md`) do to
the functions of the memos LineMeasure, LinePositions and LineDrawing. What is left out is in
[the gaps file](../../known-gaps/CoreText/StringAttributes.md).

## Documented behavior

Font
- D1. The value is a `CTFont`. Without the attribute the font is Helvetica 12. [font]

Kerning and tracking
- D2. The kern value is a floating-point number: the points by which the following character is moved from its
  default offset, as the current character's font defines it; positive moves away, negative closer. Without the
  attribute the font's standard kerning applies; 0.0 turns kerning off. [kern]
- D3. The tracking value is a floating-point number of points added between character clusters; default 0.
  It differs from kern in that it counts as trailing whitespace, and a nonzero value turns off the ligatures
  that are not essential unless the ligature attribute is present. With both kern and tracking, tracking
  supersedes kern. iOS 10.0. [track]

Ligatures
- D4. The value is a number, default 1: 0 only the ligatures a script needs to render, 1 the standard ones,
  2 all available. Which are standard depends on script and font; English has no essential ones and typically
  the standard "fi" and "fl". [lig]

Vertical position
- D5. The baseline offset is a floating-point number of points by which the characters move perpendicular to the
  baseline; in horizontal text positive is up. Default and 0.0: no shift. It is not UIKit's `baselineOffset`
  key. iOS 11.0. [base]
- D6. Superscript is a number, default 0; 1 is superscript and -1 subscript, if the font supports it. [super]

Color and stroke
- D7. The foreground color is a `CGColor`, default black. [fg] With "from context" true the context's color is
  used, and it also colors the underline, overriding the foreground color. [fromctx]
- D8. The stroke width is a number, default 0.0 (no stroke), a percentage of the font's point size. A positive
  value draws the stroke only, a negative one stroke and fill; 3.0 is typical for outlined text. [sw]
- D9. The stroke color is a `CGColor`; default the foreground color. [sc]

Underline
- D10. The underline style value is a number; the default is `kCTUnderlineStyleNone`, any other value draws an
  underline. The pattern modifiers change its look. [us] The styles are `single`, `thick` and `double` [style];
  the modifiers `patternSolid`, `patternDot`, `patternDash`, `patternDashDot` and `patternDashDotDot` [mod].
  Both types are `OptionSet`s with `init(rawValue: Int32)`.
- D11. The underline color is a `CGColor`; default the foreground color. [uc]

## Unspecified: confirm with a probe

Record the raw values of U1 whole, one line per constant (R68): no rule generates them.

Names and values
- U1. The text of each of the nine attribute names and the `rawValue` of each of the eight underline constants;
  `[]` and unknown bits through `init(rawValue:)`. Whether each name equals the raw value of the UIKit key of
  like meaning (kern, ligature, tracking, baseline offset, stroke, underline).
- U2. The accepted value types: a number given as `Int`, `Double`, `CGFloat` or `NSNumber` for kern, tracking,
  ligature, superscript, baseline offset, stroke width and underline style (`style.rawValue` as `Int32`, as
  `Int`, and the struct itself); a `CGColor` against a `UIColor` under each color name; a value of a wrong type
  (ignored, default, or a crash).
- U3. Which UIKit attributes a `CTLine` obeys when given by their keys: `.font` holding a `UIFont`,
  `.foregroundColor` holding a `UIColor`, `.kern`, `.ligature`, `.tracking`, `.baselineOffset`, `.strokeWidth`,
  `.strokeColor`, `.underlineStyle`. An unknown key: ignored or not.

Text without a font
- U4. A line of a string with no font: typographic width, ascent, descent, leading, glyph count and frame line
  height; whether they equal those of `CTFontCreateWithName("Helvetica", 12, nil)`; how the width compares with
  Liberation Sans 12 for Latin text with and without kerning pairs ("Hello", "AVATAR", "office"). The same for
  a string where only part has a font, and for a kern or color attribute with no font.

Several fonts
- U5. Line ascent, descent and leading of runs in two sizes and two faces: each the maximum on its own, or those
  of one font; also with a space or newline as the only character of the larger font.
- U6. Kerning and ligatures across a boundary between two fonts, between equal fonts made twice, and across a
  boundary that changes only a color, kern or underline ("AV", "fi").
- U7. Frames with different fonts on different lines and on one line: line origins, suggested size, visible
  range, and where a line breaks when a word is split over two fonts.

Kerning and tracking
- U8. Kern k on one character, on the last character of a line and on all: width, trailing whitespace width,
  offsets of string indexes and hit testing. Whether a nonzero k replaces the font's pair kerning or adds to it
  ("AV" in Liberation Sans), and what kern 0.0 does.
- U9. Tracking t: whether it is added after every cluster including the last (width grows by n*t or (n-1)*t),
  whether the last one counts as trailing whitespace, per grapheme cluster or per glyph ("T\u{0304}" and "fi"),
  whether pair kerning stays, what 0.0 does, a negative t.
- U10. Kern and tracking on one range: tracking only, or a sum; also tracking 0 with a kern.
- U11. Line breaking with kern and tracking: whether a word fits when only its last character's added space
  exceeds the width.

Ligatures
- U12. Glyph count and width of "fi", "fl", "ffi" in Liberation Sans and BIZ UDGothic with no attribute, 0, 1
  and 2; with tracking or kern present; offsets and hit testing within a ligature, if the fonts form any.

Vertical position
- U13. Baseline offset b: the width, the line's ascent, descent and leading (unchanged, or grown by b on one
  side, also for b on part of a line or all of it), the line bounds with options, frame line origins, and the
  drawn pixels.
- U14. Superscript 1 and -1 in each test font, and 2 or -2: the width and metrics, whether the glyphs move or
  shrink or are replaced, the pixels, and whether the sum with a baseline offset applies.

Drawing
- U15. Stroke width w: pixels with w > 0, w < 0 and 0; whether the pen is |w| percent of the point size and
  centered on the outline; whether it changes advances, metrics or bounds; how the context's text drawing mode,
  line width and stroke color interact with it, and what of the context's state is kept after drawing.
- U16. Stroke color against foreground color, from-context and the context's fill and stroke colors when the
  stroke color is absent, present, or present with stroke width 0.
- U17. Underline with `single`, `thick`, `double`, `[]` and each modifier: the pixel rows painted below the
  baseline and their thickness (against the font's underline position and thickness, for two sizes and faces),
  its horizontal extent (trailing spaces, kern, tracking), one line or one per run across fonts and colors, under
  a baseline offset or superscript, under a scaled text matrix and CTM, and whether glyph descenders break it.
- U18. Underline color: absent (foreground, black, or with from-context the fill color), given with from-context
  true, and under stroke widths.
- U19. Frames: whether `CTFrameDraw` draws each of these as `CTLineDraw` does, and whether an underline or
  stroke changes frame layout.

## Ended the process

Oracle result `001798041410417-dade575d` (iOS simulator).

- Call: `CTLineDraw` into a bitmap `CGContext`. Receiver: a `CTLine` of one "I" in Liberation Sans 128 whose
  `kCTForegroundColorAttributeName` value is the string "red". The process ended with an uncaught
  `NSInvalidArgumentException` (`CGColor` sent to a string).
- Precondition: the line holds a foreground color value that is not a `CGColor` object and does not answer
  `CGColor`, and the line is drawn. Only a string was observed.
- One step short: `text_as_foreground_color_without_drawing` creates and measures such a line. Nearest other
  inputs that are drawn: a `UIColor` (`value_types_uicolor_foreground`) and a `CGColor`
  (`uikit_foreground_color_key`).

## Declarations

In `Sources/CoreText/StringAttributes.swift`: the nine names, declared as computed variables until their values
are recorded, and the two option types.
