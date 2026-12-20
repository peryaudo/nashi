<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/SystemFont

System-font probes accompany [SwiftUI/Text](Text.md). The first target run reported 8/12 passing.

- `bold_styles` records distinct semibold and bold widths at each style on the oracle. The target resolves those weights separately but the configured Liberation Sans family has one bold face for both weights. The target reports equal widths for both weights, including titles and body. The probe also records 41.666667 points for the bold caption2 sample, versus 39.333333 on the target. A width equality Boolean does not account for the target font family.
- `environment_alignment` records environment values from `onAppear`. On the target that modifier traps. The environment properties and modifiers are implemented; the setup waits for view appearance lifecycle support or an observation through an implemented entry point.
- `mixed_neighbor_spacing` records 10.642415 points after body Text before a color and 6.433919 points after the color before Text. The target uses 8 points in both directions. The other two recorded Text-to-Text gaps match the following style's rounded leading. The rules for Text adjacent to other view types, at other styles and sizes, remain open.
- `unknown_face_comparison` records false for equality with the width of the system font at the same size, and true for its height comparison. The target falls back to its system font and records true for both comparisons. The fallback face and the relationship of its width to UIKit's font need further observation.
