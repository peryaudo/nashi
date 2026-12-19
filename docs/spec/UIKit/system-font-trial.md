# System font metrics trial

ADR-0261's first-app trials (see the entry about the first app's text-dependent
frames in `DECISIONS.md`) call for measuring the risk of replacing the system
font with an OFL font. This is a test-only measurement. No framework code or
Apple font files are involved.

## Oracle observations

The public area `UIKit/SystemFontMetrics` has a probe for
each of the SwiftUI styles title, headline, callout, caption, caption2, footnote
and body, using the corresponding UIKit preferred font (`.title1`, `.headline`,
`.callout`, `.caption1`, `.caption2`, `.footnote`, `.body`) at default content
size (`.large`, using compatible traits explicitly). The probes measured each string with
`(string as NSString).size(withAttributes: [.font: font])`.

The seven public probes are the complete input to this measurement trial.
They use explicit `.large` traits and leave process-wide content size unchanged.

Official API references:

- https://developer.apple.com/documentation/uikit/uifont/preferredfont(fortextstyle:compatiblewith:)
- https://developer.apple.com/documentation/uikit/uifont/textstyle
- https://developer.apple.com/documentation/foundation/nsstring/size(withattributes:)

The public golden contract for `tools/system-font-trial/compare.py`
is schema 1, one file per style named `<style>.json`, with `probe` equal to
`UIKit/SystemFontMetrics/<style>`. The seven goldens each contain these six `value` records:

- `pointSize`, `ascender`, `descender`, `lineHeight` as numeric scalars
- `strings`, the ordered string array below
- `sizes`, the corresponding ordered array of `[width, height]` point pairs

The common strings are `Countries`, `United States`,
`Population: 123,456,789`, `WWW iii`, `AV To office`, and `São Paulo`.
They sample short and longer labels, digits, narrow and wide glyphs,
pair kerning, a potential ligature, and a precomposed accented character.

## Candidates and reproduction

The installed Noto Sans and Liberation Sans fonts are OFL 1.1 according to
`/usr/share/doc/fonts-noto-core/copyright` and
`/usr/share/doc/fonts-liberation/copyright`. These files were examined locally.
Noto upstream is https://github.com/googlei18n/noto-fonts and Liberation
upstream is https://github.com/liberationfonts. The trial uses the existing
FreeType dependency (ADR-0253), under FTL. FreeType pkg-config version is
26.1.20 on this machine. No fonts are copied into the repository at this step.

| Face | Installed package version | SHA-256 |
|---|---|---|
| Noto Sans Regular | 20201225-2 | `89c3c497f618fdaa0b2d1e98fef93582f28c71debd2c4a8cdf41f190ced2909d` |
| Noto Sans Bold | 20201225-2 | `e83493c945848ecd4a9ad0f6d19164541a0d3e23a9c952304a00a46e00272ac5` |
| Liberation Sans Regular | 1:2.1.5-3 | `4659bc0c58c5028dd488ec928d41d9265db43d9b669fc14ca8b0832daca7b144` |
| Liberation Sans Bold | 1:2.1.5-3 | `3973aa5054fb467dd5627245d3dc82e37bf16fe075756156a570455871351582` |

```sh
trial=$(mktemp -d)
c++ -O2 -std=c++17 tools/system-font-trial/measure.cpp $(pkg-config --cflags --libs freetype2) -o "$trial/measure"
python3 tools/system-font-trial/compare.py "$trial/measure" \
    /usr/share/fonts/truetype/noto/NotoSans-Regular.ttf \
    /usr/share/fonts/truetype/noto/NotoSans-Bold.ttf \
    /usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf \
    /usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf
```

FreeType's scalable design metrics are converted to points by point size /
units per em. Width is the sum of design-unit glyph advances and FreeType's
unscaled pair kerning, without hinting; the candidate string height is the
font's line height. This estimates single-line Latin text only. OpenType
shaping (including contextual kerning and ligatures), fallback, wrapping and
rasterization are outside this experiment. It evaluates both regular and bold
weights for every style to show sensitivity to the choice of face.

## Measured differences

The public oracle goldens in `conformance/goldens/UIKit/SystemFontMetrics/`
record the following point values. For all six strings of each style the
recorded string height equals the recorded `lineHeight`.

| Probe | Point size | Ascender | Descender | Line height |
|---|---:|---:|---:|---:|
| title | 28 | 26.660156 | -6.753906 | 33.414063 |
| headline | 17 | 16.186523 | -4.100586 | 20.287109 |
| callout | 16 | 15.234375 | -3.859375 | 19.093750 |
| caption | 12 | 11.425781 | -2.894531 | 14.320313 |
| caption2 | 11 | 10.473633 | -2.653320 | 13.126953 |
| footnote | 13 | 12.377930 | -3.135742 | 15.513672 |
| body | 17 | 16.186523 | -4.100586 | 20.287109 |

All 168 candidate measurements completed successfully. The comparator showed
signed candidate-minus-oracle differences per string. For each family the
regular and bold faces have identical vertical metrics in this experiment.
The differences below are in points, using the point sizes from the oracle.

| Style | Noto ascender Δ | Noto descender Δ | Noto line height Δ | Liberation ascender Δ | Liberation descender Δ | Liberation line height Δ |
|---|---:|---:|---:|---:|---:|---:|
| title | +3.2718 | -1.4501 | +4.7219 | -1.3125 | +0.8203 | -1.2168 |
| headline | +1.9865 | -0.8804 | +2.8669 | -0.7969 | +0.4980 | -0.7388 |
| callout | +1.8696 | -0.8286 | +2.6983 | -0.7500 | +0.4688 | -0.6953 |
| caption | +1.4022 | -0.6215 | +2.0237 | -0.5625 | +0.3516 | -0.5215 |
| caption2 | +1.2854 | -0.5697 | +1.8550 | -0.5156 | +0.3223 | -0.4780 |
| footnote | +1.5191 | -0.6733 | +2.1923 | -0.6094 | +0.3809 | -0.5649 |
| body | +1.9865 | -0.8804 | +2.8669 | -0.7969 | +0.4980 | -0.7388 |

The following table gives the minimum and maximum signed width difference
across the six strings. The count in parentheses is the number of strings
whose width **and** height meet the §7.3 `SystemFont/` size allowance (the
larger of 5% of the oracle component or 2pt), out of six. The measurements
are all single-line natural sizes. This assesses the size component of that
rule; line breaking and per-line ranges have yet to be measured.

| Style | Noto Regular | Noto Bold | Liberation Regular | Liberation Bold |
|---|---|---|---|---|
| title | +3.7400 to +16.6136 (0) | +10.7960 to +28.0376 (0) | +2.3926 to +10.1719 (5) | +7.0684 to +17.2266 (0) |
| headline | -2.4373 to +0.4642 (0) | +3.1938 to +6.7389 (0) | -10.4821 to +0.3409 (2) | -2.0651 to +4.0762 (5) |
| callout | +0.5590 to +4.9232 (0) | +4.5910 to +11.4512 (0) | -3.2969 to +2.1562 (6) | +2.4609 to +5.6719 (4) |
| caption | -1.8122 to -0.1388 (0) | +1.8026 to +4.2413 (0) | -7.3770 to -0.4922 (2) | -1.4355 to +2.1445 (6) |
| caption2 | -3.0391 to -0.7074 (6) | +1.2012 to +3.0500 (5) | -8.2446 to -1.0312 (2) | -2.7983 to +1.3857 (6) |
| footnote | -1.0491 to +0.5351 (0) | +2.4860 to +5.5850 (0) | -6.2397 to +0.1523 (4) | +0.1968 to +3.0088 (5) |
| body | +1.2912 to +7.5219 (0) | +5.5752 to +14.4579 (0) | -2.3076 to +3.1875 (6) | +3.3120 to +7.8940 (1) |

The general absolute or relative 1e-6 allowance of §7.3 for scalar
font metrics is exceeded by every candidate ascender, descender and line
height. The measured sizes are also compared against the frame allowance
(1pt at 1x, 0.5pt at 2x, 1/3pt at 3x), using width and height of each string
as the dimensions of a hypothetical intrinsic frame.

| Candidate face | Size within /42 | Frame 1x /42 | Frame 2x /42 | Frame 3x /42 | Max abs width Δ | Max abs height Δ |
|---|---:|---:|---:|---:|---:|---:|
| Noto Regular | 6 | 0 | 0 | 0 | 16.6136 | 4.7219 |
| Noto Bold | 5 | 0 | 0 | 0 | 28.0376 | 4.7219 |
| Liberation Regular | 27 | 7 | 0 | 0 | 10.4821 | 1.2168 |
| Liberation Bold | 27 | 12 | 1 | 0 | 17.2266 | 1.2168 |

## Candidate selection and text-dependent frames

Choose Liberation Sans as the replacement family for the system font in the
first-app path, with its regular and bold faces as the test fonts for the
text dependencies item. Its vertical metrics are much closer to the oracle
at every size, and it has the highest measured size match counts. Its best
size match per style is regular for title, callout and body, and bold for
headline, caption, caption2 and footnote. Selecting the nearer size measurements
by style gives 39/42 (92.9%) in the size allowance, but only 16/42 at 1x,
1/42 at 2x and 0/42 at 3x. This is an estimate of the best sizing achievable
with these two faces on this set of strings. The probes do not establish
visual weight equivalence, so these counts alone do not prescribe weight
mapping for every style. The three remaining failures of that size estimate
are title `São Paulo` (+10.1719pt width), headline `São Paulo` (+4.0762pt),
and footnote `São Paulo` (+3.0088pt).

Even the closer family's height errors alone exceed the one-pixel frame
allowance at 3x for every style, and exceed it at 2x except caption2. For
example, its body line is 0.7388pt shorter than the oracle (2.22 pixels at
3x), which would move subsequent rows if their heights were determined by
those lines. Its body `AV To office` regular width is 2.3076pt less than the
oracle, roughly 6.92 pixels at 3x. Width differences near a wrapping boundary
can change the line count, and height differences can accumulate through a
stack of rows. These are dimension and position risks even when the
individual string satisfies the looser `SystemFont/` measurement allowance.
A replacement that uses the recorded public font metrics for layout can
remove these measured vertical differences, but the width and wrapping
problem still needs measurement with the planned shaper. The experiment
supports raising the tree-frame tolerance question identified by ADR-0261
with the planner. The existing §7.3 tolerances continue to apply.

Not probed: actual line wrapping and multiline character ranges; the effect
of font weight, shaping, locale, or dynamic type other than the default;
actual text-dependent frame changes in the app. These require additional
measurements with constrained widths around line breaks, explicit weights
and changing content size, and app tree recordings.

The baseline judge `make conform FILTER=UIKit/SystemFontMetrics` reported
0/7 PASS (7 FAIL), all with `no such module 'UIKit'` on the official Linux
toolchain. These are oracle-only baseline probes until their subject is
implemented on the target. See
[known gaps](../../known-gaps/UIKit/SystemFontMetrics.md).
