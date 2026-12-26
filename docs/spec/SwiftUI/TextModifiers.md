<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TextModifiers

Spec memo for the modifiers that change how a `Text` is laid out and drawn: line limits, line spacing, scaling, truncation, fixed size, case,
kerning, underline, strikethrough and selection, with `multilineTextAlignment` as far as it now shows in a picture. Plain text, fonts and wrapping
are in [Text](Text.md); proposals and frames in [Layout](Layout.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/TextModifiers.md).

"Documented behavior" comes from pages. "Recorded answers" states what the public probes of the area show; where it differs from a page, it wins.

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
- "Line spacing" and "Blanks beside an ellipsis" below give one rule each.
- Underline, strikethrough, `textSelection` and `multilineTextAlignment` are expected to change no frame; the probes confirm that (questions U1,
  V1, A1). Their drawing is checked on the target by the unit test.
- [Text](Text.md) records an earlier golden, `SwiftUI/Text/height_constraint`: a text in too little height for all lines keeps a two-line frame at a
  45-point offer. It belongs to the default truncation of D9 and D10.

## Recorded answers

Probe names are under `SwiftUI/TextModifiers/`. Sizes are points; `lh` is a font's line height.

### Line limit

- L1. A limit counts shown lines of each text; a cut line ends in an ellipsis and the width is that of the kept text (`line_limit_explicit_lines`,
  `line_limit_wrapping_text`, `line_limit_each_text`). A wrapped text is never wider than its proposal, though a line keeps its breaking space.
- L2. 0 and -1 show one line (`line_limit_zero_and_negative`).
- L3. The inner setting wins. The environment's `lineLimit` holds the upper bound as written, also 0 and -2: `nil` for `a...`, `b` for `...b`,
  `a...b` and either `reservesSpace` form (`line_limit_environment_value`, `environment_written_values`). The lower bound is kept apart: an inner plain
  limit leaves an outer lower bound standing (`line_limit_inner_wins`, `line_limit_range_order`). A limit below that bound shows the limit's lines and reserves the bound's
  height (`line_limit_range_order`).
- L4-L5. A lower bound, and `reservesSpace: true`, give a non-empty text the height of that many lines, top aligned; the baselines are those of the
  lines shown; an empty string keeps its 14 points (`line_limit_from_bound`, `line_limit_reserves_space`, `line_limit_reserved_baselines`,
  `line_limit_range_empty_string`).
- L7. The reserved height is `(n - 1) * (lh + leading) + lh`, with the font's leading also for a named font and without `lineSpacing`
  (`line_limit_reserved_fractional_height`, `line_limit_reserved_with_spacing`).

### Line spacing

- S1-S3. The height is `n * lh + (n - 1) * s`, rounded up to a pixel once (`line_spacing_line_counts`, `line_spacing_rounding`); the lines a
  proposed height holds are counted with it (`line_spacing_in_limited_height`).
- S2. A negative spacing lays out as 0, though the environment keeps it (`line_spacing_negative`, `line_spacing_environment_value`; D7 says the value
  is never negative).
- S4. The last baseline includes the spacing (`line_spacing_baseline_alignment`).

### Truncation

- T1-T3. Text is cut at any character. `tail` keeps the longest prefix, `head` the longest suffix; `middle` gives the front what fits half the room
  beside the ellipsis and the end what is left (`truncation_*_single_word`, `truncation_word_or_character`). The kept characters keep their kerning
  with what followed them (`tightening_slightly_narrow`).
- T4-T5. A proposed height shows the lines it holds, at least one; a width below the ellipsis clips to the width; lines left out add an ellipsis
  to the last one shown under `tail` also when it fits, while `head` and `middle` leave a fitting one as it is (`truncation_offered_height`,
  `truncation_narrow_widths`, `truncation_explicit_breaks`).

### Scaling

- F1-F2. A text that would be cut is set in the largest size, in quarter points from the font's size down to the factor's, at which nothing is cut
  within the limit and the proposed height; where none fits, in the factor's size, cut. The whole layout, height and baselines included, is that of
  the smaller size (`scale_factor_widths`, `scale_factor_proportional_font`, `scale_factor_two_lines`, `scale_factor_without_limit`,
  `scale_factor_baseline`).
- F3. The environment takes a factor above 1 or not above 0 as 1 (`scale_factor_environment_value`, `scale_factor_out_of_range`).
- F4. A horizontal stack places such a text under the proposal it was sized with (`scale_factor_in_row`).
- F6. Text does not tighten at the default (`tightening_slightly_narrow`).

### Fixed size

- X1-X3. A fixed axis is proposed no size; the view keeps its ideal size and is aligned in the frame around it; no scaling happens (`fixed_size_*`).

### Case

- C1-C3. The environment's locale decides the mapping, for every source of a string, arguments included; an inner `textCase(nil)` wins; a list
  section header reads `nil` (`text_case_*`).

### Kerning

- K1-K4. `k` is added after every character, the last one too; the width is not below 0; the height stays. The first of two settings on one `Text`
  wins, a `Text` over a view, and the inner view over the outer. `kerning(0)` leaves the font's pairs (`kerning_*`).

### Underline, strikethrough and alignment

- U1. Neither changes a frame (`underline_*_frames`, `strikethrough_*_frames`).
- U2. A `Text`'s own setting wins over the views', the inner view over the outer (`underline_precedence`, `strikethrough_precedence`).
- Where they are drawn, for LiberationSans (`underline_drawn_place`, `strikethrough_drawn_place`, `alignment_of_underlined_line`): both are as thick
  as the font's underline rounded up to a pixel and run along each line, not under its trailing spaces. The underline is placed as Core Text's single one
  ([StringAttributes](../CoreText/StringAttributes.md), O16): in whole pixels, its top is `max(t, floor(p) - t)` below the baseline, for its
  thickness `t` and the font's underline position `p` below it. The probes here read it for LiberationSans alone; that other fonts follow the
  same rule is taken from Core Text. The strikethrough is centered half the x-height above the baseline.
- The strokes and gaps of a pattern, in line thicknesses and from the line's start: `dot` 3 and 3, `dash` 10 and 5, `dashDot` 10, 3, 3, 3,
  `dashDotDot` 10, 3, 3, 3, 3, 3; the same for both lines at both sizes read (`underline_drawn_place`, `strikethrough_drawn_place`).
- Padding under `fixedSize` passes no proposal on (`fixed_size_non_text_children`); kerning adds to the font's pair kerning (`kerning_widths`).
- A1. The alignments give equal frames (`alignment_with_spacing`, `alignment_with_truncation`).

### Selection and values

- V1. Selectability changes no frame and no view below the hosting view; `allowsSelection` is true for the enabled and false for the disabled type
  (`selection_*`).
- E1. The defaults are `nil`, 0, 1, `tail` and `nil` (`environment_default_values`).

### Line spacing

Probes under `SwiftUI/SystemFont/line_spacing_*`; a line's height is `lh`, the font's leading `l`, the spacing `s` (0 where unset).

- One rule for the step from a line's top to the next: `lh + min(l, 0) + max(l, s, 0)`. So of a positive leading and the spacing the larger counts
  (body, `l` 1.71: 0 to 1.7 change nothing, 2 does), and a negative leading counts beside the spacing (caption2, `l` -0.13: 0.5 gives
  `lh - 0.13 + 0.5`). Only a text style's system font has a leading ([CustomFonts](CustomFonts.md) O16), so a named or fixed-size font gives `lh + s`.
- The first baseline does not move; the last one is the steps before it, rounded up to a pixel, below the first
  (`line_spacing_last_baseline_row`). The target lets a thousandth of a pixel not round up, since it holds a style's leading to six decimals.
- The height reserved by `lineLimit(_:reservesSpace:)` is that of L7, without the spacing; the lines shown keep it between them
  (`line_spacing_reserved_lines`).

### Blanks beside an ellipsis

- One rule: no white space stands on either side of the ellipsis, under `head`, `middle` and `tail`, a no-break space included
  (`truncation_blank*`, `truncation_no_break_space_at_cut`, `SystemFont/truncation_blanks_middle_default_font`).

### Underline in the system font

- At 12, 17 and 34 points an underline's pixel rows are 4 to 6, 6 to 8 and 12 to 17 below the baseline at 3 pixels per point
  (`SystemFont/underline_rows_at_size_*`). They allow a top of one multiple of the size, between 0.1127 and 0.1225, brought to the nearest pixel,
  and a thickness of one multiple above 0.0556 and at most 0.0588, rounded up to a pixel. The target takes 240/2048 and 117/2048 within those
  ranges, beside the system font's other vertical metrics; a strikethrough keeps the face's thickness.

## Not probed

- The system font's underline at other sizes, weights and designs, in a text of several styles (which keeps the face's metrics), and the system
  font's strikethrough: rows at sizes 10, 20, 28 and 48 would narrow the two multiples.
- `reservesSpace: false` after an outer lower bound: the target leaves the bound. `...b` after one: the target drops it, as `a...` drops an
  outer upper bound.
- A reserved height under a proposed height smaller than it: the target keeps the reserved height.
- A word wider than the line under a scale factor and no line limit: the target takes a size at which it breaks inside the word.
- Kerning under a scale factor (the target does not scale it), and kerning of a ligature font.
- The places of both lines in other fonts and sizes, the system font among them.
- The accessibility label of a text under `textCase`: the target reads the text as written. No probe can record it: in a host window without an
  accessibility client a `Text` gives no element and no label (`SwiftUI/AccessibilityModifiers/carrier_text`, "Host-window answers" of
  [AccessibilityModifiers](AccessibilityModifiers.md)). A recording of an app under a client, as that memo's, could settle it.
- Non-finite spacing and kerning: the target takes 0.
