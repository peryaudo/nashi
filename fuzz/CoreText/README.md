<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText differential fuzzer: lines of text

See the [shared format and commands](../minimize/README.md).
Run the Linux side for seeds 0 through 999 with
`tools/conform --fuzz CoreText --seeds 0 1000`.
The differential command is `fuzz/CoreText/run --seeds 0 999`. The interpreter stages on the Nashi
target, where Core Text is built. The API scope and behavior are established by the memos in
[docs/spec/CoreText](../../docs/spec/CoreText).

## Cases

The generator uses SplitMix64 independently for every seed. A case is one of the four test fonts of
`conformance/fonts/` (by PostScript name: `LiberationSans`, `LiberationSans-Bold`,
`BIZUDGothic-Regular`, `BIZUDGothic-Bold`) with a size, up to 40 pieces of text, a width, and the
measurements. A piece is a Latin word or mark, a letter with its combining mark, a space, a no-break
space or a line break (LF, CR LF, CR, U+2028, U+2029), and in BIZ UDGothic also a kana, a kanji, a
fullwidth form, Japanese punctuation or U+3000. One case in five takes a size, a width, a height or a
text at the edge: a size of 0, below 0, very small or very large, a width of 0 or less, very small or
very large, no text or only blanks. `frame` and `suggest` pass the width and height as given. Half the texts keep their blanks apart and do not end in one.

Operations change the case or measure it, and any sequence of them runs. The text starts empty, the
font at BIZUDGothic-Regular 16 and the width at 100.

| Operation | Members | Records |
|---|---|---|
| `font` | `name`, `size` | PostScript name and size |
| `append` | `text`: at most 8 UTF-16 units | the text's length |
| `width` | `value` | the width |
| `metrics` | | ascent, descent, leading, cap height, x-height, units per em |
| `line` | | string range, typographic bounds, trailing white space width, glyph count |
| `carets` | | both offsets of every string index, the caret calls, the index at six places along the line |
| `truncate` | `type` 0 (start), 1 (end) or 2 (middle), `token` (may be empty, then nil), `fraction` of the line's width | whether a line came back, and its bounds and carets |
| `frame` | `height` | a framesetter's frame of the width: each line's range, bounds and origin, and the visible range |
| `suggest` | `height` | the suggested frame size and fit range for the width |

Numbers are compared exactly or within 1e-6, except the values under `width` and `height`, which may
differ by 0.5 point (PROMPT.md §7.3, text measurement with the test fonts). Caret positions and line
origins are held to 1e-6, as the public probes of the areas record them.

A `truncate`, `line`, `carets`, `frame` or `suggest` of a text the font has no glyph for records
`{"skipped": "uncovered"}`; only a minimized case can have one.

## What the cases leave out

The interpreter leaves these truncations out, because the target traps on inputs that are not
recorded ([known gaps](../../docs/known-gaps/CoreText/Truncation.md)); it records the reason:

- a start cut with no token of a text with a character of several scalars;
- a middle cut with a token of a text with two blanks side by side, or with a blank at its end.

Of seeds 0 through 999 about one truncation in nine is left out so.

The interpreter refuses, and the generator never makes:

- tabs, other white space, default-ignorable characters such as soft hyphen and zero-width space;
- supplementary characters, emoji, right-to-left and complex scripts;
- a combining mark with no letter before it in its piece, so none at the start of a text or after a
  space or a line break;
- a width, size, height or fraction that is NaN or infinite.

Not measured at all:

- the system font and font fallback, font matrices, fonts other than the four test fonts;
- attributes other than the font, among them paragraph styles, kerning and color, and strings of
  several fonts;
- justification, pen offsets for a flush, bounds with options, image bounds, drawing, runs and glyph
  measures;
- framesetter ranges other than the whole text, and frame paths other than one upright rectangle.

The simulator's side has not been run for these cases.
