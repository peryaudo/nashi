# System font metrics trial

ADR-0261's first-app trials (see the entry about the first app's text-dependent
frames in `DECISIONS.md`) call for measuring the risk of replacing the system
font with an OFL font. This is a test-only measurement. No framework code or
Apple font files are involved.

## Required oracle observations

Pending the oracle run. The public area `UIKit/SystemFontMetrics` has a probe for
each of the SwiftUI styles title, headline, callout, caption, caption2, footnote
and body, using the corresponding UIKit preferred font (`.title1`, `.headline`,
`.callout`, `.caption1`, `.caption2`, `.footnote`, `.body`) at default content
size (`.large`, using compatible traits explicitly). Measure each string with
`(string as NSString).size(withAttributes: [.font: font])`.

The seven public probes are the complete input to this measurement trial.
They use explicit `.large` traits and leave process-wide content size unchanged.

Official API references:

- https://developer.apple.com/documentation/uikit/uifont/preferredfont(fortextstyle:compatiblewith:)
- https://developer.apple.com/documentation/uikit/uifont/textstyle
- https://developer.apple.com/documentation/foundation/nsstring/size(withattributes:)

The requested public golden contract for `tools/system-font-trial/compare.py`
is schema 1, one file per style named `<style>.json`, with `probe` equal to
`UIKit/SystemFontMetrics/<style>`. Record these six `value` records:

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

## Pending oracle comparison

The local measurer compiled with `-Wall -Wextra -Werror` and returned the
following sample values for the string `Countries` at an experimental point
size of 17. This size is chosen for the smoke test and has no oracle basis yet.

| Face | Ascender | Descender | Line height | Width |
|---|---:|---:|---:|---:|
| Noto Sans Regular | 18.1730 | -4.9810 | 23.1540 | 77.3160 |
| Noto Sans Bold | 18.1730 | -4.9810 | 23.1540 | 82.4670 |
| Liberation Sans Regular | 15.3896 | -3.6025 | 19.5483 | 72.7563 |
| Liberation Sans Bold | 15.3896 | -3.6025 | 19.5483 | 79.3389 |

The comparator exits with a missing-file diagnostic until oracle goldens
exist. Once recorded, its table shows signed candidate-minus-oracle point
differences and checks the §7.3 `SystemFont/` size tolerance (maximum of
5% of the oracle component or 2pt). The separate frame columns compare the
same width and height differences to 0.5pt at 2x and 1/3pt at 3x. At 1x,
the frame limit is 1pt per component. These are estimates for a frame sized
solely by measured text. Even a line within the system-font tolerance may
exceed the frame tolerance, shift later rows, or wrap at a different width.
The same frame tolerance applies to position, so accumulated line height
errors can matter even when an individual frame fits its limit. General
floating-point values including the font metrics themselves have the §7.3
absolute or relative 1e-6 allowance, which is much smaller than the
system-font size allowance.

Not probed: actual line wrapping and multiline character ranges; the effect
of font weight, shaping, locale, or dynamic type other than the default;
actual text-dependent frame changes in the app. These require additional
measurements with constrained widths around line breaks, explicit weights
and changing content size, and app tree recordings. No candidate can be
selected against the simulator until the requested baseline is recorded.
