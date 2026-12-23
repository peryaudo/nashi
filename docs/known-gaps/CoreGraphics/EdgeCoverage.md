<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/EdgeCoverage

`make conform FILTER=CoreGraphics/EdgeCoverage` judged the Nashi target at 56/57 PASS (1 FAIL).

| Probe | Difference |
|---|---|
| `u13_circle_over_opaque_three_quarters` | Alpha at row 8, column 2: 166 for the golden's 168 |

It waits for the rule of curved coverage in the last byte
(`docs/spec/CoreGraphics/CurveCoverage.md`, "Left unexplained"): the circle's own coverage there
is one byte below `b9_circle_opaque`'s, and the second fill doubles it.
