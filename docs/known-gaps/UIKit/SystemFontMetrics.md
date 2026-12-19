<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps — UIKit/SystemFontMetrics

The `make conform FILTER=UIKit/SystemFontMetrics` judge reported 0/7 PASS
(7 FAIL). All seven baseline probes failed to compile with `no such module
'UIKit'` on the official Linux toolchain:

- `title`
- `headline`
- `callout`
- `caption`
- `caption2`
- `footnote`
- `body`

They await target support for `UIFont.preferredFont(forTextStyle:compatibleWith:)`,
`UITraitCollection(preferredContentSizeCategory:)`, and NSString measurement
with font attributes, and the corresponding transition of the baseline area
onto the target. All seven have oracle goldens. The FreeType trial compares
those oracle records directly; see [system font trial](../../spec/UIKit/system-font-trial.md).
