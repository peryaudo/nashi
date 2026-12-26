<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/ParagraphStyles

Spec memo for `CTParagraphStyle` and its settings, specifiers and enumerations, `CTTextTab`, the paragraph style
attribute, and what a paragraph style changes in the lines and frames of a framesetter and a typesetter.
Documentation statements are own-words summaries of the cited pages. Frames in a rectangle and the test fonts are
in [LineMeasure.md](LineMeasure.md), the typesetter and other paths in [Typesetter.md](Typesetter.md), truncated
and justified lines in [Truncation.md](Truncation.md). The gaps are in
[the gaps file](../../known-gaps/CoreText/ParagraphStyles.md).

State of this memo (2026-12-26): documentation, and one oracle build diagnostic. Goldens are recorded for part
of the probes; the behavior below is still as the documentation states it.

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
`CTTextAlignment` and `NSTextAlignment` are declared in `Sources/UIKit/CTTextAlignmentConversions.swift`, since
Core Text does not know `NSTextAlignment`; both entries are in `api-docs/UIKit.json` under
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

## Not probed

- A negative setting count, a count beyond the array, a nil value pointer and a tab alignment with no case: each
  may end the process. Inputs that would settle them: counts -1 and 1 with a nil array; a `tabStops` value that
  is nil or an array holding something other than a tab.
- Right-to-left scripts, mixed direction, vertical text and hyphenation.

## Declarations

`Sources/CoreText/CTParagraphStyle.swift`, `Sources/CoreText/CTTextTab.swift` and
`Sources/UIKit/CTTextAlignmentConversions.swift`; every body is `nashiUnimplemented`. The enumerations are
structs with static members, as the other Core Text enumerations are here. The attribute already traps in
`Sources/CoreText/LineStyle.swift` under `"NSParagraphStyle"`.
