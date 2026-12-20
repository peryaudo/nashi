<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/EnvironmentTraits

The behavior this area covers is in [the memo](../../spec/SwiftUI/EnvironmentTraits.md). The following is not covered. Unless marked "declared",
the name has no declaration on the target. "Declared" here means that it traps when used. Pages read 2026-12-20: those in the memo's table.

## Left out by the item's goal

- `preferredColorScheme(_:)`: the value it sends up to the enclosing presentation and back down
  (https://developer.apple.com/documentation/swiftui/view/preferredcolorscheme(_:)). The package does not reach it on its first screen.
- The effect of a content size category on fonts: text sizes and line heights under `environment(\.sizeCategory, _)` for each of the twelve
  categories and each text style. No rule generates that table; it would have to be recorded whole (R68).
- The pixels of a blur beyond what the area's probes measure (B7 of the memo). The goal asks Nashi to draw a blur of a positive radius with a
  Gaussian filter of its own. The difference of its pixels from the oracle's is recorded here, per probe, with the measured values; it is
  never called matching and no tolerance absorbs it.

## Oracle comparison

The target judge reported 20/30 passing public probes. All three semantic swatch probes passed, including the state changes. The ten failures are described below.
The public blur probes complete with the oracle's frames, structural snapshots and body counts. The RGBA samples differ. For this red-on-blue profile each measured sample is `(R, 0, 255-R, 255)` on both platforms, so the red byte lists below specify all four channels. Each lists the offsets in the probe's order from `-3r` to `+3r`, followed by the centre sample. Nashi uses a separable Gaussian with a three-standard-deviation cutoff, sigma equal to the radius for transparent rendering and half the radius for opaque rendering. These are Nashi's filter choices. The oracle's opaque profiles are substantially narrower across all four radii.

| Probe / record | Oracle red bytes | Nashi red bytes |
| --- | --- | --- |
| `blur_profile_1_opaque` / `step0RGBA` | 0, 0, 10, 226, 255, 255, 255, 255 | 0, 0, 27, 228, 255, 255, 255, 255 |
| `blur_profile_1_transparent` / `step0RGBA` | 1, 15, 73, 170, 235, 254, 255, 255 | 1, 15, 77, 178, 240, 254, 255, 255 |
| `blur_profile_2_opaque` / `step0RGBA` | 0, 0, 0, 0, 0, 10, 226, 255, 255, 255, 255, 255, 255, 255 | 0, 0, 0, 1, 15, 77, 178, 240, 254, 255, 255, 255, 255, 255 |
| `blur_profile_2_transparent` / `step0RGBA` | 0, 2, 8, 23, 52, 97, 150, 197, 229, 246, 252, 254, 255, 255 | 1, 3, 10, 26, 57, 102, 153, 198, 229, 245, 252, 254, 255, 255 |
| `blur_profile_4_opaque` / `step0RGBA` | 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10, 226, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255 | 0, 0, 0, 0, 0, 0, 1, 3, 10, 26, 57, 102, 153, 198, 229, 245, 252, 254, 255, 255, 255, 255, 255, 255, 255, 255 |
| `blur_profile_4_transparent` / `step0RGBA` | 0, 1, 2, 4, 7, 12, 20, 31, 46, 65, 88, 113, 139, 164, 187, 206, 222, 234, 242, 248, 251, 253, 254, 255, 255, 255 | 0, 1, 2, 4, 7, 13, 21, 33, 48, 68, 90, 115, 140, 165, 187, 207, 222, 234, 242, 248, 251, 253, 254, 255, 255, 255 |
| `blur_profile_10_opaque` / `step0RGBA` | 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10, 226, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255 | 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 4, 7, 11, 17, 24, 34, 47, 61, 79, 97, 117, 138, 158, 176, 194, 208, 221, 231, 238, 244, 248, 251, 253, 254, 254, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255 |
| `blur_profile_10_transparent` / `step0RGBA` | 0, 0, 1, 1, 1, 2, 2, 3, 4, 5, 6, 8, 10, 13, 16, 19, 22, 26, 31, 37, 43, 50, 57, 65, 73, 82, 92, 102, 112, 122, 132, 142, 152, 161, 170, 179, 188, 197, 205, 211, 218, 223, 228, 232, 236, 239, 242, 245, 247, 249, 250, 251, 252, 252, 253, 253, 254, 254, 255, 255, 255, 255 | 0, 0, 0, 1, 1, 2, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 22, 27, 32, 37, 43, 50, 58, 66, 74, 83, 93, 102, 112, 122, 133, 143, 153, 162, 172, 181, 189, 197, 205, 212, 218, 223, 228, 233, 237, 240, 243, 245, 247, 249, 250, 251, 252, 253, 253, 254, 254, 255, 255, 255, 255, 255 |
| `blur_update_positive` / `step0RGBA` | 1, 15, 73, 170, 235, 254, 255, 255 | 1, 15, 77, 178, 240, 254, 255, 255 |
| `blur_update_positive` / `step1RGBA` | 0, 1, 2, 4, 7, 12, 20, 31, 46, 65, 88, 113, 139, 164, 187, 206, 222, 234, 242, 248, 251, 253, 254, 255, 255, 255 | 0, 1, 2, 4, 7, 13, 21, 33, 48, 68, 90, 115, 140, 165, 187, 207, 222, 234, 242, 248, 251, 253, 254, 255, 255, 255 |
| `blur_update_positive` / `step2RGBA` | 0, 0, 1, 1, 1, 2, 2, 3, 4, 5, 6, 8, 10, 13, 16, 19, 22, 26, 31, 37, 43, 50, 57, 65, 73, 82, 92, 102, 112, 122, 132, 142, 152, 161, 170, 179, 188, 197, 205, 211, 218, 223, 228, 232, 236, 239, 242, 245, 247, 249, 250, 251, 252, 252, 253, 253, 254, 254, 255, 255, 255, 255 | 0, 0, 0, 1, 1, 2, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 22, 27, 32, 37, 43, 50, 58, 66, 74, 83, 93, 102, 112, 122, 133, 143, 153, 162, 172, 181, 189, 197, 205, 212, 218, 223, 228, 233, 237, 240, 243, 245, 247, 249, 250, 251, 252, 253, 253, 254, 254, 255, 255, 255, 255, 255 |

The `scheme_update` probe does not compile on Nashi because it refers to `Color.blue`, whose public member is outside the current API inventory. The target records no values. The oracle's root count stays at one, the owner and both children advance from one to three, and the dependent reading is light, dark, light. Its frames remain `(181, 425, 40, 24)` for the dependent child and `(185, 457, 32, 20)` for the independent child at every step. The hosting view remains a single 402 × 874 view. A `Color(UIColor.blue)` fill would exercise the same layout and update path using the existing target API.

## Not named by the goal

- A dark host appearance: the probes run in the simulator's default style and do not change it.
- `colorSchemeContrast`, `dynamicTypeSize` and `DynamicTypeSize`, `ContentSizeCategory.isAccessibilityCategory`, `ContentSizeCategory.init(_:)`,
  `ColorScheme.init(_:)` and `LayoutDirection.init(_:)` from UIKit traits, and the comparison operators of `ContentSizeCategory`.
- The pixels of `Color.primary`, `Color.secondary` and the other `Color` system colours beneath a scheme, and asset catalogue colours.
