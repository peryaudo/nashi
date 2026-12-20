<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/SystemFont

System-font probes accompany [SwiftUI/Text](Text.md). The refreshed probe set establishes the environment alignment values, empty text height, and public font and Text equality. The target agrees with these observations. The updated mixed-neighbor spacing also passes. The latest target run reported 11/13 passing.

- `bold_styles`: each of the refreshed oracle and target `Font` and `Text` equality comparisons distinguishes the emphasis and explicit weight values. The bold caption2 sample still measures 41.666667 points on the oracle and 39.333333 on the target. The two system weights use the same configured bold face, and its glyph widths differ from the oracle font. The exact rendered weight cannot be independently identified by the public APIs in scope.
- `unknown_face_comparison`: the oracle records widths 41, 68 and 108.666667 at 12, 20 and 32 points, with width comparisons to different system weights varying by size. The target uses the configured system fallback, whose regular-through-medium weights share a face. For example, the oracle records false for the comparison with medium at 12 and regular at 20, while the target records true. The comparisons do not uniquely identify the oracle fallback face, and its precise metrics remain open.
