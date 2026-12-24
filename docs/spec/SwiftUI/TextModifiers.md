<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TextModifiers

Spec memo for the modifiers that change how a `Text` is laid out and drawn: line limits, line spacing, scaling, truncation, fixed size, case,
kerning, underline, strikethrough and selection, with `multilineTextAlignment` as far as it now shows in a picture. Plain text, fonts and wrapping
are in [Text](Text.md); proposals and frames in [Layout](Layout.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/TextModifiers.md).

The oracle has not run for this area. Everything under "Documented behavior" comes from pages alone; everything under "Unspecified" is open.

## Scope

What must match, with the test fonts, is the size and global frame of a `Text` and its neighbors and the number of lines it shows. How single pixels
are drawn is bounded by PROMPT.md §7.6, "Single pixels in a line of an app". A unit test on the picture of a session finds each part the area draws
(lines of text, underlines, strikethroughs) at its place.

## Sources

Fetched 2026-12-24, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/swiftui/...`.
S stands for `https://developer.apple.com/documentation/swiftui`, V for S/view, T for S/text, E for S/environmentvalues.

| Tag | Pages |
|---|---|
| [mods] | S/view-text-and-symbols |
| [limit] [limit.from] [limit.through] [limit.closed] | V/linelimit(_:)-513mb, -251ko, -7ufty, V/linelimit(_:) |
| [limit.reserve] | V/linelimit(_:reservesspace:) |
| [spacing] [scale] [trunc] | V/linespacing(_:), V/minimumscalefactor(_:), V/truncationmode(_:) |
| [fixed] [fixed.hv] | V/fixedsize(), V/fixedsize(horizontal:vertical:) |
| [case] [kern] [under] [strike] | V/textcase(_:), V/kerning(_:), V/underline(_:pattern:color:), V/strikethrough(_:pattern:color:) |
| [select] | V/textselection(_:), S/textselectability and its members, S/enabledtextselectability, S/disabledtextselectability |
| [T.kern] | T/kerning(_:) |
| [T.lines] | T/underline(_:color:), T/underline(_:pattern:color:), T/strikethrough(_:color:), T/strikethrough(_:pattern:color:) |
| [types] | T/case, T/truncationmode, T/linestyle, T/linestyle/pattern and their members |
| [E] | E/linelimit, linespacing, minimumscalefactor, truncationmode, textcase, allowstightening |
| [W10052] | https://developer.apple.com/videos/play/wwdc2022/10052/ (transcript and code, "What's new in SwiftUI") |

## Documented behavior

### Line limit

- D1. `lineLimit(n)` is the most lines that each text below may occupy; `nil` sets no limit. It counts for each `Text` on its own, not for the
  container: two long texts in a stack each get `n` lines [limit].
- D2. The environment value `lineLimit` is `nil` by default. A value below 1 means 1 [E].
- D3. `lineLimit(a...)` sets a lower bound: a text with fewer lines grows to the height of `a` lines [limit.from].
- D4. `lineLimit(...b)` sets an upper bound: a text that needs more is truncated [limit.through].
- D5. `lineLimit(a...b)` does both [limit.closed] [limit.from] [W10052].
- D6. `lineLimit(n, reservesSpace: true)` gives the text the height of `n` lines even when it has fewer, and truncates when it has more. With
  `false` it is only a limit [limit.reserve].

### Spacing, scaling, truncation

- D7. `lineSpacing(s)` puts `s` points between the bottom of a line and the top of the next, in all texts below [spacing]. The environment value
  is never negative [E].
- D8. `minimumScaleFactor(f)`, `0 < f <= 1`, lets a text that does not fit be drawn smaller, down to `f` times its font size. The default is 1
  [scale] [E].
- D9. `truncationMode` says which part of an overlong line is dropped: `head` the beginning, `middle` the middle, `tail` (the default) the end. An
  ellipsis (U+2026) marks the place [trunc] [types] [E]. Some controls may have another default [E].
- D10. Offered too little room in both directions, a text wraps, tightens, scales and truncates ([Text](Text.md) D19). `allowsTightening` is false
  by default [E]. No page gives the order or the thresholds.

### Fixed size

- D11. `fixedSize()` proposes no size on either axis, so the view takes its ideal size and may reach past its parent [fixed].
- D12. `fixedSize(horizontal:vertical:)` does so only on the axes set to true [fixed.hv]. A text fixed horizontally does not wrap, even inside a
  narrower frame [fixed.hv]. Fixed vertically only, it wraps at the proposed width and takes the height it needs (follows from D11; a probe
  confirms it).

### Case, kerning, lines, selection

- D13. `textCase(.uppercase)` and `.lowercase` change what is displayed, by the environment's locale; `nil`, the default, changes nothing [case]
  [E]. The displayed string is measured.
- D14. `kerning(k)` adds `k` points of offset between characters; negative values tighten; 0 is the font's own spacing. It also moves the trailing
  edge, so a strongly negative value crops the last character [T.kern] [kern]. It keeps ligatures within limits and drops optional ones beyond
  them [T.kern]. `tracking`, when also set, wins over kerning [T.kern].
- D15. An underline runs along the baseline, a strikethrough through the middle of the text. `isActive` false means none. `color` nil means the
  text's foreground color. The patterns are `solid`, `dot`, `dash`, `dashDot` and `dashDotDot`; `solid` is the default of the `View` forms [under]
  [strike] [T.lines] [types]. The `Text` forms return a `Text` (iOS 13 without a pattern, iOS 16 with one); the `View` forms are iOS 16.
- D16. The enabled selectability lets people select the text below; the disabled one turns it off inside an enabled container. On iOS 26 and earlier a
  touch and hold on the text brings up a system menu that acts on the whole text. Text in a button cannot be selected [select]. The modifier takes
  any `TextSelectability`; its static `allowsSelection` is constant per type [select].

## What follows for the target

- A probe reads a number of lines from the height: with a test font of line height `h` and no line spacing, `height / h`. With line spacing `s`,
  D7 suggests `n * h + (n - 1) * s`; question S1 confirms it.
- Underline, strikethrough, `textSelection` and `multilineTextAlignment` are expected to change no frame; the probes confirm that (questions U1,
  V1, A1). Their drawing is checked on the target by the unit test.
- [Text](Text.md) records an earlier golden, `SwiftUI/Text/height_constraint`: a text in too little height for all lines keeps a two-line frame at a
  45-point offer. It belongs to the default truncation of D9 and D10.

## Unspecified: confirm with a probe

Use the test fonts of `conformance/fonts` as [Text](Text.md) says, with a size whose line height is no whole number of pixels beside one that is.
At most 80 public probes; one probe should answer several points.

### Line limit

- L1. A text of five lines (explicit breaks) and a wrapping text under `lineLimit(1)`, `(2)`, `(3)`, `(10)` and `nil`: height and width. Is the
  height exactly `n` line heights with the pixel rounding of an `n`-line text, and is the width that of the widest visible line, the ellipsis line,
  or the offered width?
- L2. `lineLimit(0)` and `lineLimit(-1)`: one line, or none.
- L3. An inner `lineLimit(nil)` inside an outer `lineLimit(1)`, and an inner 3 inside an outer 1: inner or outer wins. The environment value read
  below each of `lineLimit(nil)`, `(0)`, `(2)`, `(2...4)`, `(2...)`, `(...4)` and `(2, reservesSpace: true)`: which number, and whether the lower
  bound shows in `lineLimit` at all.
- L4. Range forms: one, three and six lines under `2...4`, `3...` and `...2`; a narrow offer and a wide one. Does the lower bound add height to a
  one-line text, also to an empty string; does it change the width.
- L5. `reservesSpace` true and false with 1 line in 3, with 5 lines in 3, and with 0: height; the frame of a one-line text within the reserved height
  (top, or centered), read from the text's first baseline against a neighbor.
- L6. Order of modifiers: `lineLimit(2...4).lineLimit(1)` and the reverse; a range inside an outer plain limit and a plain limit inside a range.
- L7. Reserved and ranged heights under `lineSpacing(10)`: is the spacing counted in the reserved lines.

### Line spacing

- S1. 1, 2 and 4 lines with spacing 0, 7 and 10.5: height and whether rounding is per line or once for the total; no extra after the last line.
- S2. `lineSpacing(-5)`: ignored as 0, or applied; the environment value read back.
- S3. A wrapping text with spacing in a proposed height that fits `n` lines only with spacing 0: number of lines shown.
- S4. A first- and last-baseline alignment of a two-line spaced text beside a one-line text.

### Truncation and height

- T1. A long single word-run under `lineLimit(1)` with `head`, `middle`, `tail` at three widths: the frame width. Compare in the same probe with the
  width of candidate strings (ellipsis plus a suffix, prefix plus ellipsis plus suffix, prefix plus ellipsis) by `verbatim:`. Is the width that of the
  kept string, or the offered width?
- T2. Which characters are kept: does tail truncation cut at a character or a word boundary, is the space before the ellipsis kept, how does
  `middle` share the room between the two ends. Candidate widths as in T1, with glyphs of unequal advance (`i`, `W`).
- T3. A multi-line text under `lineLimit(2)` with each of the three modes: which lines are cut (last only, or the first for `head`), and whether the
  last line is filled by characters or by whole words.
- T4. No line limit, a proposed height for 2 of 4 lines, and for less than 1 line: lines shown and frame. A height between `n` and `n+1` lines.
  Widths too small for the ellipsis itself, and width 0.
- T5. A text with explicit breaks under a limit below its line count, where each line fits: is an ellipsis added to the last shown line (width).

### Scaling

- F1. `lineLimit(1)` with factor 0.5 at widths of 100%, 90%, 75%, 60%, 50% and 40% of the ideal width: frame width and height. Candidates: the
  height shrinks with the font, or stays that of the full font; the factor is continuous or in steps; the baseline moves.
- F2. Without a line limit, at a width that wraps and a height for one line: wrap first or scale first. With `lineLimit(2)`, the same.
- F3. Factor 1, above 1, 0 and negative: the frame against no modifier.
- F4. Two texts in an `HStack` with one scalable: which one gives way.
- F5. `fixedSize()` with a factor in a narrow frame: no scaling is expected.
- F6. Whether text tightens before it scales or truncates with `allowsTightening` at its default: a width a little below the ideal (1 to 3 points),
  with no factor: cut off with an ellipsis, or squeezed into the width.

### Fixed size

- X1. A long text in `frame(width: 100, height: 20)` under `fixedSize()`, `fixedSize(horizontal: true, vertical: false)`, `(false, true)` and
  `(false, false)`: frames of the text and of the frame.
- X2. `fixedSize` with `lineLimit(2)`, with `lineLimit(3, reservesSpace: true)` and in an `HStack` with a flexible color.
- X3. `fixedSize` on a `VStack` of texts and on a color: the ideal size of a non-text child (only as a control for the general modifier).

### Case

- C1. Mixed-case strings and `ß`, `ﬁ`, Turkish `i` with `\.locale` `tr`, Greek with final sigma: width against the converted string by
  `verbatim:`. Does the environment locale decide the mapping.
- C2. `textCase` on `verbatim:`, on a `String`, on a key with an interpolated value: whether all are converted, including the argument.
- C3. An inner `textCase(nil)` inside an outer `.uppercase`: the inner wins or not. The default read from the environment in a plain view and in a
  list section header (where a control may set its own).

### Kerning

- K1. Widths of `n` characters with `k` = -3, 0, 3, 10: does the width change by `n * k` or `(n - 1) * k`; a single character; an empty string;
  height. Also a two-line text: each line.
- K2. `Text.kerning(a)` inside `View.kerning(b)`: which wins. Two kernings on one `Text` and two on a view: which wins.
- K3. Wrapping under kerning: the width at which the second word moves down.
- K4. `kerning(0)` against no modifier for a pair the font kerns (`AV`), in both test fonts.

### Underline, strikethrough and alignment

- U1. Frames with and without each line, each pattern and a color, over one and several lines: equal or not (also a font with a large descender).
- U2. `Text.underline()` inside `.underline(false)` of a view and the reverse; `isActive: false` on the `Text`: which is drawn (public rendering, as
  far as a probe may sample it under PROMPT.md §7.1).
- A1. Three lines under the three alignments with `lineLimit(2)` and truncation: frames equal, as [Text](Text.md) M1 records without a limit.

### Selection

- V1. A text under each of the two selectability values: frame, structural snapshot (whether a UIKit view or interaction appears below the hosting
  view), and `allowsSelection` of `EnabledTextSelectability` and `DisabledTextSelectability`.

### Values

These are to be recorded whole.

- E1. The defaults of a fresh and of a mounted `EnvironmentValues`: `lineLimit`, `lineSpacing`, `minimumScaleFactor`, `truncationMode`, `textCase`.
