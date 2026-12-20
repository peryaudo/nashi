<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/SystemFont

The Nashi-target judge reports 0/42 PASS and 42 TRAP. Every probe reaches
`nashiUnimplemented("NSString.size(withAttributes:)")` because UIKit is
built before CoreText and cannot use its registered-font registry or
HarfBuzz shaper. Liberation Sans runtime resolution and shaped width
measurement remain to be implemented after the dependency is resolved.

The public probes affected are:

- `body_accent`, `body_country`, `body_digits`, `body_kerning`, `body_nation`, `body_wide`
- `callout_accent`, `callout_country`, `callout_digits`, `callout_kerning`, `callout_nation`, `callout_wide`
- `caption1_accent`, `caption1_country`, `caption1_digits`, `caption1_kerning`, `caption1_nation`, `caption1_wide`
- `caption2_accent`, `caption2_country`, `caption2_digits`, `caption2_kerning`, `caption2_nation`, `caption2_wide`
- `footnote_accent`, `footnote_country`, `footnote_digits`, `footnote_kerning`, `footnote_nation`, `footnote_wide`
- `headline_accent`, `headline_country`, `headline_digits`, `headline_kerning`, `headline_nation`, `headline_wide`
- `title1_accent`, `title1_country`, `title1_digits`, `title1_kerning`, `title1_nation`, `title1_wide`
