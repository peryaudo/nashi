<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/StringAttributes

Spec memo for the attributes of an attributed string that a `CTLine` and a `CTFrame` of Core Text obey: several
fonts, kerning, tracking, ligatures, baseline offset, superscript, foreground and stroke color, stroke width and
underline, with the test fonts. Documentation statements are own-words summaries of the cited pages.

State of this memo: the oracle ran for this area; "Observed" gives what its goldens record. Probe names are
those of `conformance/probes/CoreText/StringAttributes/`.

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

## Observed

Names and values
- O1. The names are `NSKern`, `NSLigature`, `CTTracking`, `CTBaselineOffset`, `CTSuperscript`, `CTStrokeColor`,
  `NSStrokeWidth`, `NSUnderline`, `CTUnderlineColor` (`attribute_name_texts`). The UIKit keys for kern, ligature,
  tracking, stroke width, underline style and font are equal to them; those for baseline offset, stroke,
  underline and foreground color are not (`names_against_uikit_keys`).
- O2. `single` 1, `thick` 2, `double` 9; the patterns 0, 256, 512, 768, 1024; unknown bits and -1 are kept
  (`underline_constant_values`, `underline_raw_and_sets`).
- O3. Numbers of type `Int`, `Double`, `CGFloat` and `NSNumber` are read alike, and the text "6" as a kern of 6;
  a `CTUnderlineStyle` as the underline value draws nothing; a `UIColor` serves as a `CGColor` under each color
  name (`value_types_*`).
- O4. A line obeys `.font` holding a `UIFont`, `.foregroundColor`, `.kern`, `.ligature`, `.tracking`,
  `.baselineOffset`, `.strokeWidth`, `.strokeColor` and `.underlineStyle` with `.underlineColor`
  (`uikit_*`), and ignores an unknown key (`unknown_key_is_ignored`).

Text without a font
- O5. It is laid out as with `CTFontCreateWithName("Helvetica", 12, nil)`: ascent 9.240234, descent 2.759766,
  leading 0, line step 15 with a first baseline 12 below the top, "fi" as one glyph, also with a kern and not
  with tracking (`no_font_*`). Nashi's stand-in for that name is its system font's substitute with these
  vertical metrics, the substitute's one-character "fi" and, in a frame, a fifth of the height more ascent. Its
  widths, kerning and other metrics are the substitute's.

Several fonts
- O6. Line ascent, descent and leading are each the largest of the runs', a space or newline counting with its
  font (`mixed_two_sizes`, `mixed_two_faces`, `mixed_larger_font_on_blank`).
- O7. Equal fonts, and a change of color, underline or baseline offset alone, keep pair kerning; another face
  or size ends it (`boundary_*`). Frames space each baseline by the rounded descent and leading of the line
  above and the rounded ascent of its own (`frame_*`, `baseline_offset_frame_origins`).

Kerning and tracking
- O8. A nonzero kern is added to the pair kerning; a kern of 0 turns the pair kerning of its character off.
  The width counts the kern of every character, the last one included (`kern_*`). The caret between two
  characters stands in the middle of kern and pair kerning; behind the last one the kern is left out.
- O9. Tracking is added after every grapheme cluster, CR and LF each, behind a combining mark and not between
  it and its base; a kern on the base alone moves the mark, one on the whole cluster or the mark alone does not
  (`tracking_grapheme_clusters`). Tracking keeps pair kerning; with a tracking
  attribute present, 0 included, the kern adds nothing, though a kern of 0 still ends pair kerning
  (`tracking_*`, `kern_with_tracking`, `kern_and_tracking_on_different_ranges`). The tracking of the last
  character before the trailing white space counts as trailing whitespace, as does a separator's at the end of
  the line; a negative one gave 0 there.
- O10. A suggested size lets the last character's tracking hang beyond the constraint. A frame lets hang only
  what every character before the white space has: a tracked line fits its suggested size, one whose last
  character alone is tracked does not (`break_with_kern`, `break_with_tracking`).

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

## Observed

Names and values
- O1. The names are `NSKern`, `NSLigature`, `CTTracking`, `CTBaselineOffset`, `CTSuperscript`, `CTStrokeColor`,
  `NSStrokeWidth`, `NSUnderline`, `CTUnderlineColor` (`attribute_name_texts`). The UIKit keys for kern, ligature,
  tracking, stroke width, underline style and font are equal to them; those for baseline offset, stroke,
  underline and foreground color are not (`names_against_uikit_keys`).
- O2. `single` 1, `thick` 2, `double` 9; the patterns 0, 256, 512, 768, 1024; unknown bits and -1 are kept
  (`underline_constant_values`, `underline_raw_and_sets`).
- O3. Numbers of type `Int`, `Double`, `CGFloat` and `NSNumber` are read alike, and the text "6" as a kern of 6;
  a `CTUnderlineStyle` as the underline value draws nothing; a `UIColor` serves as a `CGColor` under each color
  name (`value_types_*`).
- O4. A line obeys `.font` holding a `UIFont`, `.foregroundColor`, `.kern`, `.ligature`, `.tracking`,
  `.baselineOffset`, `.strokeWidth`, `.strokeColor` and `.underlineStyle` with `.underlineColor`
  (`uikit_*`), and ignores an unknown key (`unknown_key_is_ignored`).

Text without a font
- O5. It is laid out as with `CTFontCreateWithName("Helvetica", 12, nil)`: ascent 9.240234, descent 2.759766,
  leading 0, line step 15 with a first baseline 12 below the top, "fi" as one glyph, also with a kern and not
  with tracking (`no_font_*`). Nashi's stand-in for that name is its system font's substitute with these
  vertical metrics, the substitute's one-character "fi" and, in a frame, a fifth of the height more ascent. Its
  widths, kerning and other metrics are the substitute's.

Several fonts
- O6. Line ascent, descent and leading are each the largest of the runs', a space or newline counting with its
  font (`mixed_two_sizes`, `mixed_two_faces`, `mixed_larger_font_on_blank`).
- O7. Equal fonts, and a change of color, underline or baseline offset alone, keep pair kerning; another face
  or size ends it (`boundary_*`). Frames space each baseline by the rounded descent and leading of the line
  above and the rounded ascent of its own (`frame_*`, `baseline_offset_frame_origins`).

Kerning and tracking
- O8. A nonzero kern is added to the pair kerning; a kern of 0 turns the pair kerning of its character off.
  The width counts the kern of every character, the last one included (`kern_*`). The caret between two
  characters stands in the middle of kern and pair kerning; behind the last one the kern is left out.
- O9. Tracking is added after every grapheme cluster, CR and LF each, behind a combining mark and not between
  it and its base; a kern on the base alone moves the mark, one on the whole cluster or the mark alone does not
  (`tracking_grapheme_clusters`). Tracking keeps pair kerning; with a tracking
  attribute present, 0 included, the kern adds nothing, though a kern of 0 still ends pair kerning
  (`tracking_*`, `kern_with_tracking`, `kern_and_tracking_on_different_ranges`). The tracking of the last
  character before the trailing white space counts as trailing whitespace, as does a separator's at the end of
  the line; a negative one gave 0 there.
- O10. A frame breaks a line by the width that includes the last character's tracking; a suggested size let
  that tracking hang beyond the constraint (`break_with_kern`, `break_with_tracking`).

Ligatures
- O11. Liberation Sans and BIZ UDGothic form none of "fi", "fl", "ffi" under 0, 1, 2 or no attribute
  (`ligature_*`).

Vertical position
- O12. A baseline offset b raises that run's ascent by b and lowers its descent by b, neither read below 0; the
  width, offsets and typographic line bounds with options stay, glyph path bounds and pixels move
  (`baseline_offset_*`).
- O13. Superscript changes no metrics. A positive value changed the digit of BIZ UDGothic as its `sups`
  feature does, a negative one that of Liberation Sans as `subs` does; 2 and 100 gave what 1 gives, -2 what 0
  gives in BIZ UDGothic (`superscript_*`).

Stroke
- O14. A width w strokes with a pen of |w| percent of the font size centered on the outline; positive strokes
  only, negative fills first. The context's drawing mode, line width and stroke color play no part, and its
  stroke state and line width are as before afterwards. The stroke color is the attribute's, else the
  foreground color, else black, also with from-context; with width 0 it paints nothing (`stroke_*`).

Underline
- O15. The low four bits are the style: 1 to 5 that many thicknesses, 9 to 14 a double line of 1 to 6, 8 a
  double line of its own, 0, 6, 7 and 15 nothing. 0x100 to 0x400 are the pattern, which 8 ignores; further bits
  change nothing (`underline_none_and_unknown`, `underline_modifier_alone_and_thick`).
- O16. With the font's thickness T, C = T rounded up and P its position below the baseline: `single` is a stroke T
  wide whose middle is 1.5 C below the baseline, or P rounded down less C/2 where that is lower. `thick` is 2T
  plus the smallest of P, 1 and T rounded less 1, rounded down, wide. A double line of n has lines of 0.75 n T
  rounded and a gap as wide but at most n T rounded less 1; for 8 the lines are 0.75 of T rounded down and the
  second begins on a whole point. `thick` and double begin C below the baseline, or higher than that lower so
  that they end at P rounded down. 3, 4 and 5 gave 3T, 4T and 5T rounded down. These roundings are read from
  Liberation Sans, its bold and BIZ UDGothic at 24, 40, 96, 128 and 200 points
  (`underline_single_two_sizes`, `underline_thick_and_double`, `underline_other_faces`).
- O17. It spans the advances, kern and tracking included, without the trailing white space, ends on a whole point
  (`underline_extent_*`, `underline_patterns`, `underline_under_scaling`) and takes each run's color. A stretch
  of one style takes the widest lines and the lowest place that any of its runs' fonts and offsets gives
  (`underline_across_two_colors`, `underline_across_two_sizes`). Superscript leaves it.
- O18. Its color is the underline color, else the foreground color, else black; with from-context it is the
  context's stroke color whatever the attributes say (`underline_color_*`).
- O19. Each line of it keeps its own width, counted as whole points, clear of the glyphs' ink within that line on
  either side, and a scrap left between gaps is not drawn (`underline_beside_descenders`).
- O20. Dashes are counted from x 0 of the context, not from the text, and cover every point they enter. In units
  of C for `single`, of half the thick width in whole points, and of the double line's width: 3 3, 10 5,
  10 3 3 3 and 10 3 3 3 3 3 (`underline_patterns`).
- O21. A baseline offset b moves a `single` underline by b, down for a negative one; a raised one stops at the
  descent left to the line (rounded down, less C/2, and at most 2 points above the unraised middle) and at the
  baseline (`underline_with_baseline_offset`, `frame_draw_underline_and_offset`).
- O22. Under a text matrix that scales both ways alike the middle of a `single` underline scales and its
  thickness does not (`underline_under_scaling`).

## Not probed

- Helvetica's ascent in a frame at other sizes than 12, which traps; its ligatures other than "fi", its
  underline, cap height and names, which are the substitute's or absent.

Nashi takes the following without an observation.
- `clig`, `dlig` and `hlig` are turned off with `liga` for ligature 0 and tracking; 2 is taken as 1.
- A superscript between -1 and 1 does nothing; a text that spells no number reads as 0.
- A color of another kind under a stroke or underline name, a `UIFont` of the system or with descriptor
  settings, and the keys of paragraph style, writing direction, attachment, language and run delegate trap.
- Where both Core Text's and UIKit's key give a color or offset, Core Text's is taken.
- A scrap between gaps counts as one when shorter than the line; only scraps of about 1 point and of 9 points and
  more are recorded.
- Patterns of more than two thicknesses and of double lines of more than two, raised `thick` and double, a scaling text matrix with anything but a plain single underline clear of glyphs, and
  a turning, shearing or unevenly scaling one trap. Values 3 to 5, 8 and 10 to 15 are recorded at one size and
  face.
- A character cluster whose characters ask for different kern or tracking and do not have one glyph each traps.
- Separators take the kern or tracking of their character; the trailing width of a line with negative tracking
  and white space is the spaces' advances.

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

In `Sources/CoreText/StringAttributes.swift`: the nine names and the two option types.
