<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/ParagraphStyles

Spec memo for `CTParagraphStyle` and its settings, specifiers and enumerations, `CTTextTab`, the paragraph style
attribute, and what a paragraph style changes in the lines and frames of a framesetter and a typesetter.
Documentation statements are own-words summaries of the cited pages. Frames in a rectangle and the test fonts are
in [LineMeasure.md](LineMeasure.md), the typesetter and other paths in [Typesetter.md](Typesetter.md), truncated
and justified lines in [Truncation.md](Truncation.md). The gaps are in
[the gaps file](../../known-gaps/CoreText/ParagraphStyles.md).

State of this memo (2026-12-26): documentation, one oracle build diagnostic, and the goldens of the public probes.
Where "Recorded" below differs from "Documented behavior", the recording holds. U1 to U28 are answered there.

## Sources

Read 2026-12-26, the reference pages as their DocC data, at most one page per second. `CT` is
`https://developer.apple.com/documentation/coretext`.

| Tag | Page |
|---|---|
| [Style] | CT/ctparagraphstyle |
| [create] | CT/ctparagraphstylecreate(_:_:), CT/ctparagraphstylecreatecopy(_:) |
| [get] | CT/ctparagraphstylegetvalueforspecifier(_:_:_:_:), CT/ctparagraphstylegettypeid() |
| [setting] | CT/ctparagraphstylesetting and its initializer and properties |
| [spec] | CT/ctparagraphstylespecifier and the page of each case below it |
| [align] | CT/cttextalignment, its cases, initializers and deprecated constants |
| [break] | CT/ctlinebreakmode and its cases |
| [dir] | CT/ctwritingdirection and its cases |
| [key] | CT/kctparagraphstyleattributename |
| [tab] | CT/cttexttab, CT/cttexttabcreate(_:_:_:), the getters, CT/kcttabcolumnterminatorsattributename |
| [guide] | https://developer.apple.com/library/archive/documentation/StringsTextFonts/Conceptual/CoreText_Programming/LayoutOperations/LayoutOperations.html and .../Overview/Overview.html |

## Scope

The entries of `api-docs/CoreText.json` with `"area": "CoreText/ParagraphStyles"`, and the effect of the
attribute on `CTFramesetter`, `CTTypesetter`, `CTFrame` and `CTLine`. The two conversions between
`CTTextAlignment` and `NSTextAlignment` are declared in `Sources/CoreText/CTTextAlignmentConversions.swift`
(ADR-0383). Both have entries in `api-docs/CoreText.json`, and `NSTextAlignment(_:)` also one under its type's
area in `api-docs/UIKit.json`; their compile probes are in
[UIKit/ParagraphStyle](../UIKit/ParagraphStyle.md).

## Oracle diagnostic

- O1. Swift on iOS rejects the name `CTParagraphStyleSpecifier.lineSpacing` as unavailable (iOS 26.2 SDK). The
  probes reach that setting by the one number below `count` that no nameable case takes.

## Documented behavior

The object
- D1. A paragraph style is an attribute value holding subattributes of paragraph layout: alignment, tab stops,
  writing direction, line break mode, indents and others. [Style]
- D2. It is created immutable from an array of settings and their count (0 or more). A nil array asks for the
  default settings. The page speaks of a NULL result on failure; the Swift result is not optional. [create]
- D3. A copy is an immutable style; the argument may not be null. [create]
- D4. A setting names a specifier, the size of its value and a pointer to the value. The size must match the size
  the specifier requires, and the value must be in its range. [setting]
- D5. A specifier unknown to the system does no harm at creation and cannot be queried. [create]
- D6. A value is read by specifier into a buffer of a stated size, at least the required one. The read gives the
  default when the specifier was not set. It returns true when the buffer was filled, false when a parameter is
  invalid. An unknown specifier zeroes the buffer. [get]
- D7. Under the attribute, the value must be a `CTParagraphStyle`; the default is an empty style. [key]
- D8. The framesetter applies paragraph styles as it lays lines into a frame: alignment, tab stops, line
  spacing, indentation and line breaking. [guide]

Specifiers [spec]. "F" affects the framesetter only, "F+T" the framesetter and the typesetter.

| Specifier | Value | Default | Affects |
|---|---|---|---|
| `alignment` | `CTTextAlignment` | natural | F |
| `firstLineHeadIndent` | `CGFloat` | 0 | F |
| `headIndent` | `CGFloat` | 0 | F |
| `tailIndent` | `CGFloat` | 0 | F |
| `tabStops` | `CFArray` of `CTTextTab` | 12 left tabs 28 points apart | F+T |
| `defaultTabInterval` | `CGFloat` | 0 | F+T |
| `lineBreakMode` | `CTLineBreakMode` | byWordWrapping | F |
| `lineHeightMultiple` | `CGFloat` | 0 | F |
| `maximumLineHeight` | `CGFloat` | 0 | F |
| `minimumLineHeight` | `CGFloat` | 0 | F |
| `lineSpacing` (deprecated 6.0) | `CGFloat` | 0 | F |
| `paragraphSpacing` | `CGFloat` | 0 | F |
| `paragraphSpacingBefore` | `CGFloat` | 0 | F |
| `baseWritingDirection` | `CTWritingDirection` | natural | F+T |
| `maximumLineSpacing` | `CGFloat` | not stated | F |
| `minimumLineSpacing` | `CGFloat` | 0 | F |
| `lineSpacingAdjustment` | `CGFloat` | 0 | F |
| `lineBoundsOptions` | `CTLineBoundsOptions` | none | T |
| `count` | the number of specifiers, for validating them | | |

- D9. Natural alignment becomes left or right by the direction of the first script of the paragraph.
- D10. `firstLineHeadIndent` runs from the leading margin to the start of the paragraph's first line;
  `headIndent` to the start of its other lines. Both are called nonnegative.
- D11. A positive `tailIndent` is measured from the leading margin to the line's end; 0 or a negative one from
  the trailing margin.
- D12. Tab stops are sorted by location. Past the last one, tabs fall at whole multiples of
  `defaultTabInterval` when it is positive.
- D13. A positive `lineHeightMultiple` multiplies the natural line height; then the minimum and maximum apply.
  A maximum of 0 is no limit. Glyphs taller than the maximum overlap the neighbouring lines. Both limits are
  called nonnegative.
- D14. `lineSpacing` is space added between lines of a paragraph. It is replaced by `maximumLineSpacing`,
  `minimumLineSpacing` and `lineSpacingAdjustment`, which the pages describe as the maximum, the minimum and
  the space added between lines.
- D15. `paragraphSpacing` is added at the end of a paragraph. The space between two paragraphs is the previous
  one's `paragraphSpacing` plus the next one's `paragraphSpacingBefore`. `paragraphSpacingBefore` is the distance
  from the paragraph's top to its text.

Enumerations
- D16. Alignments: left, right, center, justified (the last line of a paragraph is aligned naturally) and
  natural (that of the script). `kCTLeftTextAlignment` and the four like it are deprecated (iOS 9). [align]
- D17. `CTTextAlignment(_:)` converts an `NSTextAlignment` to the matching alignment (iOS 6). [align]
- D18. Word wrapping breaks between words unless a word does not fit a line. Character wrapping breaks before
  the first character that does not fit. Clipping does not draw past the edge. The three truncating modes show
  each line with an ellipsis at its head, tail or middle so that the rest fits. [break]
- D19. Writing directions: natural (rules P2 and P3 of the Unicode bidirectional algorithm), left to right,
  right to left. [dir]
- D20. Raw value types: `UInt8` for alignment and line break mode, `Int8` for writing direction, `UInt32` for
  the specifier. No page gives a value.

Tabs [tab]
- D21. A tab is an alignment and a location. The five alignments are absolute, not relative to the sweep
  direction: text is left of a right tab in either direction. The location is measured from the back margin.
- D22. Creation takes an alignment, a location and an optional dictionary; an invalid alignment gives NULL (the
  Swift result is not optional). The getters give the three back, the options as nil when there are none.
- D23. The one option is a `CFCharacterSet` of characters that end a tab's column; tab and newline are implied.
  It serves, for one, to make decimal tabs.

## The test fonts for these points

As in Typesetter.md. BIZ UDGothic at 20: a Latin character is 10 wide, kana 20, ascent 17.59765625, descent
2.40234375, leading 0; in a rectangle the first baseline is 18 below the top and the step is 20. Liberation Sans
has leading, and A and V kern.

## How the probes are to record

- At most eighty public probes, the compile probes among them. The compile probes are the ones the entries name.
  `compile_deprecated_members` is apart so that a refusal sinks nothing else. The compile probe of
  `CTTextAlignment(_:)` is `UIKit/ParagraphStyle/compile_CTTextAlignment_init_NSTextAlignment`.
- Raw values: every case of the four enumerations, the whole domain, not a sample.
- Defaults: every specifier read from `CTParagraphStyleCreate(nil, 0)`, with the returned boolean and the value.
  Buffers start filled with a marker byte, so that "zeroed", "untouched" and "filled" differ.
- A line: string range, typographic width, ascent, descent, leading, trailing white space width, glyph count,
  and `CTLineGetOffsetForStringIndex` where tabs or justification move glyphs.
- A frame: string range, visible range, and per line the range, origin, width, trailing white space width,
  ascent, descent and leading. Also `CTFramesetterSuggestFrameSizeWithConstraints` with its fit range.
- Counts, ranges and booleans exactly; widths, metrics and origins under the text tolerance of PROMPT.md §7.3.
- A probe registers its font and checks the PostScript name, as in LineMeasure.md.
- Pointers in a setting are valid only while the style is created: build settings inside
  `withUnsafePointer(to:)` closures that enclose the call.
- Inputs that may end the process are left out or go in probes of their own.

## Unspecified: confirm with a probe

The object
- U1. The raw values of D20, and whether `init(rawValue:)` of a number with no case is nil or a value that keeps
  it (try the first number past the cases and 100).
- U2. The strings of the attribute name and of the column terminators key; whether the former is
  `"NSParagraphStyle"`, the key of UIKit's attribute.
- U3. The default read for each specifier, above all `maximumLineSpacing` (0, or a large number), and what a
  read of `count` or of an unknown number returns: true or false, buffer zeroed or untouched.
- U4. A read with a buffer smaller than required (false with the buffer untouched, zeroed or partly filled) and
  larger (which bytes change).
- U5. A setting whose `valueSize` is smaller or larger than required: ignored, read in part, or creation
  differs. Two settings of one specifier: the first or the last wins.
- U6. Values outside the documented range (negative indents, heights and spacings; NaN): read back as given,
  clamped to 0, or replaced by the default; and whether layout uses them.
- U7. Whether a setting of `lineSpacing` changes what `maximumLineSpacing`, `minimumLineSpacing` or
  `lineSpacingAdjustment` read, or the reverse.
- U8. Tab stops read back: the same array and tab objects or copies; the given order or sorted by location;
  empty array against unset; the 12 default tabs' locations, alignments and options.
- U9. Equality and hash of a style and its copy, of two styles with equal settings, and whether the copy is the
  same object; likewise two equal tabs. Whether `CFGetTypeID` of a style and of a tab equals the respective
  `GetTypeID`, and the two differ.
- U10. A tab of each alignment, a negative and a zero location: read back; a dictionary with the terminators key
  and with a key of no meaning: the same object, an equal one, or filtered; nil against empty.
- U11. `CTTextAlignment` of each of the five `NSTextAlignment`s and `NSTextAlignment` of each `CTTextAlignment`
  (center and right differ in raw value between the platforms' conventions, so record both directions).

Layout: alignment and indents
- U12. The x origin of a line for left, right, center and natural, with trailing spaces: whether right and center
  count the trailing white space; a line wider than the frame.
- U13. Justification: which lines stretch (not the last of a paragraph; one ending in a hard break; one of a
  single word; one broken inside a word), the recorded width and glyph positions, and trailing spaces.
- U14. Indents: whether the first line indent applies to each paragraph; whether center and right center within
  the indented width or the frame's; a positive, zero and negative `tailIndent`; negative head indents; indents
  that leave no room (no line, one character a line, or the indent dropped).
- U15. Writing direction right to left on Latin text: the side natural alignment takes, the side the indents are
  measured from, and the place of trailing punctuation.

Layout: tabs
- U16. Where text after a left, center, right, justified and natural tab goes (which stretch of following text
  centers or ends at the location); text already past a stop; a decimal tab by terminators; no terminator found.
- U17. Past the last stop with `defaultTabInterval` 0 and positive, and with an empty array; a stop beyond the
  frame's width (wrap, overflow or ignored).
- U18. Whether locations are measured from the frame's edge or from the indented start of the line.
- U19. Whether `CTLineCreateWithAttributedString` and `CTTypesetterCreateLine` use the style's tabs, as D12's
  "F+T" suggests, and whether breaks of `CTTypesetterSuggestLineBreak` follow them.

Layout: heights and spacing
- U20. `lineHeightMultiple` above and below 1: whether ascent, descent or the reported line metrics change, where
  the added height goes, the first baseline; a negative multiple.
- U21. Minimum and maximum line height: baselines, the first baseline, the reported metrics, a minimum above the
  maximum, and the order with the multiple.
- U22. `lineSpacingAdjustment`, `minimumLineSpacing`, `maximumLineSpacing` and `lineSpacing`, each alone and
  together, with Liberation Sans (leading) and BIZ (none): the baseline step; whether the spacing follows the last
  line too (seen in the suggested height and in the number of lines that fit).
- U23. Paragraph spacing: whether "before" applies to the frame's first paragraph and to a frame starting inside a
  paragraph; whether spacing after the last paragraph counts; which of LF, CR, CRLF, U+2028 and U+2029 start a
  paragraph.
- U24. A style attribute that changes inside a paragraph, or covers only its newline: whose settings apply.

Layout: break modes and the rest
- U25. Framesetter lines under each of the six modes: character wrapping's breaks; for clipping and the three
  truncating modes, whether a paragraph is one line, that line's string range, width and glyph count (is an
  ellipsis in it), what a tall frame does, and the suggested size.
- U26. Whether `CTTypesetterSuggestLineBreak` and `SuggestClusterBreak` ignore the line break mode, alignment and
  indents, as the "F" of the specifier table suggests.
- U27. `lineBoundsOptions` in a framesetter and a typesetter: any change of origins, breaks or widths.
- U28. An `NSParagraphStyle` under UIKit's key in a Core Text framesetter, and a `CTParagraphStyle` under it:
  obeyed or ignored.
- U29. Justified lines under a right-to-left base direction: the string offsets at the line's end with no, one and
  two trailing spaces, at more than one width.
- U30. Whether `NSParagraphStyle.lineSpacing` under UIKit's key acts in Core Text as `lineSpacingAdjustment` or as
  `minimumLineSpacing`, with a font that has leading.
- U31. Line spacing and paragraph spacing set together: whether they add between two paragraphs.
- U32. U29 with a font whose space is not half a letter (Liberation Sans), and under natural and left alignment.
- U33. Which `NSParagraphStyle` properties Core Text obeys under UIKit's key, each alone. Hyphenation is left out.
- U34. The primary and secondary offsets of `CTLineGetOffsetForStringIndex` at every index of a line with a
  right-to-left base direction, against a left-to-right one.

## Recorded

Names in parentheses are public probes of `CoreText/ParagraphStyles`.

The values
- Raw values: alignment left 0, right 1, center 2, justified 3, natural 4; line break mode 0 to 5 in the order of
  D18; writing direction natural -1, left to right 0, right to left 1; specifiers 0 to 18 in the order of the
  table, with `lineSpacing` 10. `init(rawValue:)` keeps any number. (raw_values_of_enumerations,
  raw_values_past_the_cases)
- The keys are `NSParagraphStyle` and `NSTabColumnTerminatorsAttributeName`. (attribute_key_strings)
- Defaults: natural, word wrapping, natural direction, 12 left tabs at 28, 56 and so on, no line bounds options,
  `maximumLineSpacing` 10000000, every other number 0. (default_values_of_numbers,
  default_values_of_enumerations, default_tab_stops)
- A read of `count` or of an unknown number, or into a buffer smaller than required, is false and leaves the
  buffer; a larger buffer takes the required bytes. A setting of another size than required, or of an unknown
  specifier, is ignored. The last of two settings wins. (read_of_count_and_unknown_specifier,
  read_with_other_buffer_sizes, settings_with_other_value_sizes, settings_of_one_specifier_twice)
- Negative, NaN and infinite numbers are read back as given. (out_of_range_values_read_back)
- `lineSpacing` and `minimumLineSpacing` are one value. (line_spacing_specifiers_read_back)
- Tab stops are read back as the array and tabs given, in the given order. A style equals another that sets the
  same specifiers to equal values; setting a default differs from leaving it unset. Equal tabs have different
  hashes. (tab_stops_read_back, style_equality_and_copy, tab_equality)

Which style applies
- A line takes the style of its first character. Line breaking, alignment, heights and the spacing below it are
  that style's. (style_changing_inside_paragraph, style_on_paragraph_terminator_only)
- LF, CR, CR LF and U+2029 end a paragraph; U+0085 and U+2028 end a line only. (paragraph_separators)

A line in a frame of width W
- Margin m: `firstLineHeadIndent` for a paragraph's first line, else `headIndent`. Right edge r: `tailIndent`
  when positive, else W + `tailIndent`. The line breaks at r - m; where that leaves no room it takes one
  character. (indents_leaving_no_room, tail_indent_signs, negative_head_indents)
- x is m for left, r - v for right and m + (r - m - v) / 2 for center, v the width without trailing white space.
  Justified lines, but the last of a paragraph and of the text, are justified to r - m and report that width and
  no trailing white space. (alignment_*, justified_*)
- The suggested width is the largest m + v, plus `-tailIndent` when that is positive.
  (suggested_size_with_indents_and_alignment)
- Character wrapping breaks as `CTTypesetterSuggestClusterBreak` does. Clipping and the truncating modes make one
  line of each paragraph; a truncating one is cut as `CTLineCreateTruncatedLine` cuts it with U+2026.
  (char_wrapping_mode, clipping_mode, truncating_modes)

Right-to-left base direction, on Latin text
- Natural alignment is right. With tail t (0 or negative), the room runs from t to W - m + 2t. The line's x is
  where its text without trailing white space starts; that white space hangs to the left. Offsets follow the
  bidirectional algorithm, a right-to-left character's offset being its right edge and the line's end the left
  edge. Tab locations count from the right, where left and right tabs change places.
  (writing_direction_with_natural_alignment, right_to_left_with_given_alignment, tab_locations_with_alignment)
- A line of `CTLineCreateWithAttributedString` or the typesetter takes its offsets the same way. Where the direction
  changes, the secondary offset differs from the primary one: it is the trailing edge of the character before,
  its left edge if that runs right to left, and the primary offset is the leading edge of the index's own.
  (U34: right_to_left_with_given_alignment)
- A justified line does not hang its trailing white space: it stands at the left end without advance, and a
  caret between two neighbours there is halfway between their natural edges. So the first trailing space answers
  offset 0, a later one half the width of the space before it, the end half the natural width of the leftmost
  character, and the index behind the first character half the sum of the last trailing space's width and that
  character's advance. A hard break after trailing spaces puts 0 at its own index and at the end. After a
  hard break with no space before it, in any alignment, the offset behind the first, leftmost character is half
  that character's advance. (U29, U32: justified_right_to_left_line_ends)

Tabs
- The pen starts at m in a frame and at 0 in a line of its own; alignment moves the laid-out line afterwards. A
  tab takes the first stop, sorted by location, beyond the pen. Past the last stop L, `defaultTabInterval` i
  gives L + (floor((pen - L) / i) + 1) i, for a negative i too; with i 0 the tab has no width.
  (tabs_past_the_last_stop, tabs_with_no_stop_given, tab_locations_with_indents)
- A right tab ends the following text, up to the next tab, at its location, and a center tab centers it there; the
  pen never moves back for either. Justified and natural tabs are left tabs. (tab_of_each_alignment,
  tab_columns_between_two_tabs, tab_stops_already_passed)
- A tab with column terminators puts the middle of the first terminator at its location, whatever its alignment;
  a column without one ends there. (tab_column_terminators)
- `CTLineCreateWithAttributedString` and the typesetter use the tabs, and no indent or alignment; the typesetter's
  breaks follow the tabs and nothing else of the style. (tabs_in_line_and_typesetter_line,
  typesetter_breaks_with_tabs, typesetter_under_layout_settings)

Heights and spacing, for a line of rounded ascent a and descent d
- A positive multiple k raises a by (a + d)(k - 1); the reported metrics stay.
- With h the height then, the limited height is h held below a positive maximum and then above a positive minimum.
  The difference goes half to the ascent, rounded down, and the rest to the descent, and the line reports the
  result, a negative descent included. (line_height_limits_and_multiple, maximum_line_height,
  minimum_line_height)
- The space below a line is its rounded leading plus `lineSpacingAdjustment`, raised to a positive
  `minimumLineSpacing` and held below `maximumLineSpacing`; the sum itself is not rounded.
  (line_spacing_adjustment, minimum_and_maximum_line_spacing, deprecated_line_spacing_layout,
  uikit_paragraph_style_in_core_text)
- Between paragraphs, the positive parts of the one's `paragraphSpacing` and the next one's
  `paragraphSpacingBefore` are added. Nothing comes before a frame's first line or after its last.
  (paragraph_spacing_between_paragraphs, paragraph_spacing_of_two_styles, paragraph_spacing_at_frame_start)
- Line spacing adds between two paragraphs as well as within one. (U31: line_and_paragraph_spacing_together)

The rest
- With `useGlyphPathBounds` in the style's `lineBoundsOptions`, offsets move back by the first glyph's left side
  bearing; `excludeTypographicLeading` and `useOpticalBounds` change nothing. (line_bounds_options_setting)
- An `NSParagraphStyle` under UIKit's key is obeyed as a Core Text one is, its `lineSpacing` as
  `lineSpacingAdjustment`. `lineBreakStrategy` and `allowsDefaultTighteningForTruncation` change nothing.
  (U28, U30, U33: uikit_paragraph_style_in_core_text)

## Not probed

- A negative setting count, a count beyond the array, a nil value pointer and a tab alignment with no case: each
  may end the process. Inputs that would settle them: counts -1 and 1 with a nil array; a `tabStops` value that
  is nil or an array holding something other than a tab.
- Right-to-left scripts, mixed direction, vertical text and hyphenation.
- Secondary offsets behind the trailing spaces of a justified right-to-left line that ends in a hard break, and
  offsets of a justified or truncated copy of a right-to-left line made outside a frame.

## Declarations

`Sources/CoreText/CTParagraphStyle.swift`, `CTTextTab.swift` and `CTTextAlignmentConversions.swift`; the layout
is in `ParagraphLayout.swift`. The enumerations are structs with static members, as the other Core Text
enumerations are here.
