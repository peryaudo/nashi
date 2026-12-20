<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/SystemFont

With the setting in effect, the Nashi-target judge reports 47/60 PASS and 13 FAIL. The system font is
the regular and bold face of Liberation Sans, which the probe host gives by the
setting of T6 in `docs/spec/UIKit/UIFontTextStyles.md` from `conformance/fonts`; shaping
uses the shared HarfBuzz backend. These measurements exceed the SystemFont width
allowance. The height records matched. The values below are points as
printed by the judge.

| Probe | Oracle width | Target width |
|---|---:|---:|
| caption1_country | 54.714844 | 51.357422 |
| caption1_digits | 137.490234 | 130.113281 |
| caption1_kerning | 67.992188 | 62.707031 |
| caption1_nation | 76.722656 | 72.041016 |
| caption2_country | 50.735352 | 47.077637 |
| caption2_digits | 127.515137 | 119.270508 |
| caption2_kerning | 63.099609 | 57.481445 |
| caption2_nation | 71.166992 | 66.037598 |
| footnote_country | 58.588867 | 55.637207 |
| footnote_kerning | 72.744141 | 67.932617 |
| headline_accent | 78.109790 | 82.186035 |
| title1_accent | 119.041016 | 129.212891 |
| weighted_light_accent | 74.183285 | 78.450684 |

These are replacement-face differences under T1–T5 of the spec memo.
