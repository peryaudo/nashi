<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/EnvironmentTraits

The behavior this area covers is in [the memo](../../spec/SwiftUI/EnvironmentTraits.md). The following is not covered. Unless marked "declared",
the name has no declaration on the target. "Declared" here means that it traps when used. Pages read 2026-12-20: those in the memo's table.

## Left out by the item's goal

- `preferredColorScheme(_:)`: the value it sends up to the enclosing presentation and back down
  (https://developer.apple.com/documentation/swiftui/view/preferredcolorscheme(_:)). The package does not reach it on its first screen.
- The effect of a content size category on fonts: text sizes and line heights under `environment(\.sizeCategory, _)` for each of the twelve
  categories and each text style are not recorded. SwiftUI's text styles follow the table of the Human Interface Guidelines
  ([UIFontTextStyles](../../spec/UIKit/UIFontTextStyles.md#content-size-categories)).
- The pixels of a blur beyond what the area's probes measure (B7 of the memo). The goal asks Nashi to draw a blur of a positive radius with a
  Gaussian filter of its own. The difference of its pixels from the oracle's is recorded here, per probe, with the measured values; it is
  never called matching and no tolerance absorbs it.

## Oracle comparison

The nine blur pixel profiles stay failing (PROMPT.md §7.6, "Single pixels in a line of an app"); their frames, structural snapshots and body counts agree. In this
red-on-blue profile each sample is `(R, 0, 255-R, 255)` on both platforms, so the red bytes say all four channels, from `-3r` to `+3r` and then the centre.
How the target filters is in [ViewBlur](../../spec/SwiftUI/ViewBlur.md#drawing). In the oracle's one-pixel-to-the-point picture an opaque edge is soft across the pixel outside the bounds,
whatever the radius; the target leaves its filter's own value in that pixel, and nothing beyond it.

| Probe / record | Oracle red bytes | Nashi red bytes | Largest difference |
| --- | --- | --- | --- |
| `blur_profile_10_opaque` / `step0RGBA` | 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10, 226, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255 | 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 122, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255 | 112 |
| `blur_profile_10_transparent` / `step0RGBA` | 0, 0, 1, 1, 1, 2, 2, 3, 4, 5, 6, 8, 10, 13, 16, 19, 22, 26, 31, 37, 43, 50, 57, 65, 73, 82, 92, 102, 112, 122, 132, 142, 152, 161, 170, 179, 188, 197, 205, 211, 218, 223, 228, 232, 236, 239, 242, 245, 247, 249, 250, 251, 252, 252, 253, 253, 254, 254, 255, 255, 255, 255 | 0, 0, 1, 1, 1, 2, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 22, 27, 32, 37, 43, 50, 58, 65, 74, 83, 92, 102, 112, 122, 133, 143, 153, 163, 172, 181, 190, 197, 205, 212, 218, 223, 228, 233, 237, 240, 243, 245, 247, 249, 250, 251, 252, 253, 253, 254, 254, 254, 255, 255, 255, 255 | 2 |
| `blur_profile_1_opaque` / `step0RGBA` | 0, 0, 10, 226, 255, 255, 255, 255 | 0, 0, 77, 255, 255, 255, 255, 255 | 67 |
| `blur_profile_1_transparent` / `step0RGBA` | 1, 15, 73, 170, 235, 254, 255, 255 | 1, 15, 77, 178, 240, 254, 255, 255 | 8 |
| `blur_profile_2_opaque` / `step0RGBA` | 0, 0, 0, 0, 0, 10, 226, 255, 255, 255, 255, 255, 255, 255 | 0, 0, 0, 0, 0, 102, 255, 255, 255, 255, 255, 255, 255, 255 | 92 |
| `blur_profile_2_transparent` / `step0RGBA` | 0, 2, 8, 23, 52, 97, 150, 197, 229, 246, 252, 254, 255, 255 | 1, 3, 10, 26, 57, 102, 153, 198, 229, 245, 252, 254, 255, 255 | 5 |
| `blur_profile_4_opaque` / `step0RGBA` | 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10, 226, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255 | 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 115, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255 | 105 |
| `blur_profile_4_transparent` / `step0RGBA` | 0, 1, 2, 4, 7, 12, 20, 31, 46, 65, 88, 113, 139, 164, 187, 206, 222, 234, 242, 248, 251, 253, 254, 255, 255, 255 | 0, 1, 2, 4, 7, 13, 21, 33, 48, 68, 90, 115, 140, 165, 187, 207, 222, 234, 242, 248, 251, 253, 254, 255, 255, 255 | 3 |
| `blur_update_positive` / `step0RGBA` | 1, 15, 73, 170, 235, 254, 255, 255 | 1, 15, 77, 178, 240, 254, 255, 255 | 8 |
| `blur_update_positive` / `step1RGBA` | 0, 1, 2, 4, 7, 12, 20, 31, 46, 65, 88, 113, 139, 164, 187, 206, 222, 234, 242, 248, 251, 253, 254, 255, 255, 255 | 0, 1, 2, 4, 7, 13, 21, 33, 48, 68, 90, 115, 140, 165, 187, 207, 222, 234, 242, 248, 251, 253, 254, 255, 255, 255 | 3 |
| `blur_update_positive` / `step2RGBA` | 0, 0, 1, 1, 1, 2, 2, 3, 4, 5, 6, 8, 10, 13, 16, 19, 22, 26, 31, 37, 43, 50, 57, 65, 73, 82, 92, 102, 112, 122, 132, 142, 152, 161, 170, 179, 188, 197, 205, 211, 218, 223, 228, 232, 236, 239, 242, 245, 247, 249, 250, 251, 252, 252, 253, 253, 254, 254, 255, 255, 255, 255 | 0, 0, 1, 1, 1, 2, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 22, 27, 32, 37, 43, 50, 58, 65, 74, 83, 92, 102, 112, 122, 133, 143, 153, 163, 172, 181, 190, 197, 205, 212, 218, 223, 228, 233, 237, 240, 243, 245, 247, 249, 250, 251, 252, 253, 253, 254, 254, 254, 255, 255, 255, 255 | 2 |

## Not named by the goal

- `UIView.drawHierarchy(in:afterScreenUpdates:)` traps without an active image-renderer bitmap or with empty bounds. The public probes render into a nonempty bitmap.

- A dark host appearance: the probes run in the simulator's default style and do not change it.
- `colorSchemeContrast`, `dynamicTypeSize` and `DynamicTypeSize`, `ContentSizeCategory.isAccessibilityCategory`, `ContentSizeCategory.init(_:)`,
  `ColorScheme.init(_:)` and `LayoutDirection.init(_:)` from UIKit traits, and the comparison operators of `ContentSizeCategory`.
- The pixels of `Color.primary`, `Color.secondary` and the other `Color` system colours beneath a scheme, and asset catalogue colours.
