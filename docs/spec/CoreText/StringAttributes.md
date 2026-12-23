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
  leading 0, line step 15 with a first baseline 12 below the top, "office" in 5 glyphs (`no_font_*`). Nashi has
  no Helvetica and takes what it makes of that name, so these numbers differ ([gaps](../../known-gaps/CoreText/StringAttributes.md)).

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
- O9. Tracking is added after every grapheme cluster, CR and LF each, and keeps pair kerning; with a tracking
  attribute present, 0 included, the kern adds nothing, though a kern of 0 still ends pair kerning
  (`tracking_*`, `kern_with_tracking`, `kern_and_tracking_on_different_ranges`). The tracking of the last
  character before the trailing white space counts as trailing whitespace; a negative one gave 0 there.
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
- O15. `[]`, 0x20 and a pattern without a style draw nothing (`underline_none_and_unknown`,
  `underline_modifier_alone_and_thick`); 4 draws a line of 37 rows at 128 points.
- O16. With the font's thickness T and its distance P below the baseline, the underline of `single` is T
  rounded up thick, of `thick` 2T rounded up, of `double` two lines and a gap of 0.75 T rounded each. Its top is
  T rounded up below the baseline, or higher than that lower so that its bottom is P rounded down. This rule
  is read from `underline_single_two_sizes`, `underline_thick_and_double`, `underline_other_faces`.
- O17. It spans the advances, kern and tracking included, without the trailing white space
  (`underline_extent_*`), takes each run's color, and the thickness and place of the largest of the line's
  fonts (`underline_across_two_colors`, `underline_across_two_sizes`). Superscript leaves it, a lowered baseline
  moves it down with the glyphs (`underline_with_superscript`, `underline_with_baseline_offset`).
- O18. Its color is the underline color, else the foreground color, else black; with from-context it is the
  context's stroke color whatever the attributes say (`underline_color_*`).
- O19. Under "gyp" nothing is painted 2 points from the start: the underline skips descenders
  (`underline_beside_descenders`).
- O20. At 128 points the patterns of `single`, in units of the thickness rounded up, are on and off lengths
  3 3 (starting 2 units in), 9 5, 9 3 3 3 and 9 3 3 3 3 3 (each 1 unit in) (`underline_patterns`).
  `double` with dots draws nothing (`underline_modifier_alone_and_thick`).

## Not probed

Nashi takes the following without an observation.
- The gap the underline leaves around a descender is its own height on either side; only one column is recorded.
- `clig`, `dlig` and `hlig` are turned off with `liga` for ligature 0 and tracking; 2 is taken as 1.
- A superscript between -1 and 1 does nothing; a text that spells no number reads as 0.
- A color of another kind under a stroke or underline name, a `UIFont` of the system or with descriptor
  settings, and the keys of paragraph style, writing direction, attachment, language and run delegate trap.
- Where both Core Text's and UIKit's key give a color or offset, Core Text's is taken.
- Underlines of values other than 0, 0x20, `single`, `thick`, `double` and the cases of O20, patterns of `thick`
  and `double`, raised underlines and those under a text matrix that scales or turns trap.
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
