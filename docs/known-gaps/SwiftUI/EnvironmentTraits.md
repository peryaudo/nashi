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
  Gaussian filter of its own. The difference of its pixels from the oracle's is recorded here, per probe, with the measured values, once the oracle has run; it is
  never called matching and no tolerance absorbs it.

## Not verified against the oracle

The oracle has not run for this area. Until it does, the order of each `allCases` (C1–C2), the scheme read beneath `colorScheme(_:)` (S1–S5), the
resolved colours (S6–S7) and the blur profile (B7) are open as the memo states them.

## Not named by the goal

- A dark host appearance: the probes run in the simulator's default style and do not change it.
- `colorSchemeContrast`, `dynamicTypeSize` and `DynamicTypeSize`, `ContentSizeCategory.isAccessibilityCategory`, `ContentSizeCategory.init(_:)`,
  `ColorScheme.init(_:)` and `LayoutDirection.init(_:)` from UIKit traits, and the comparison operators of `ContentSizeCategory`.
- The pixels of `Color.primary`, `Color.secondary` and the other `Color` system colours beneath a scheme, and asset catalogue colours.
