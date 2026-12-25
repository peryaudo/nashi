<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Covers

The behavior this area covers is in [the memo](../../spec/SwiftUI/Covers.md). The names below are not covered and have no declaration on the target.
Pages under https://developer.apple.com/documentation/swiftui.

## Not named by the goal

- `presentationContentInteraction(_:)`, `presentationCompactAdaptation(_:)`, `presentationCompactAdaptation(horizontal:vertical:)`, `presentationSizing(_:)`, `presentationCornerRadius(_:)`,
  `presentationBackground(_:)`, `presentationBackground(alignment:content:)`, `presentationBackgroundInteraction(_:)`, `presentationPlacement(_:)`, `presentationBreakthroughEffect(_:)`, with
  their types.
- Popovers, inspectors, `EnvironmentValues.isPresented`, the deprecated `presentationMode`.
- Compact height (landscape): a sheet that becomes a cover, and `medium` being inactive. The iPad form sheet.
- Several presentations at once: two modifiers on one view and a presentation from inside a presentation.

## Not matched

- The glass material of a floating sheet or of its controls (ADR-0301).
- The frames during the animations of presentation, dismissal and resizing.
- The behavior of a drag (thresholds, the order of calls, resistance when disabled): no probe can deliver a touch, so the target's choice stands (memo, "Not reachable by a probe").

## Probes left failing

- `custom_call_count`: the oracle records 9, 0, 2 and 3 calls of `height(in:)` in the presentation, state change, selection change and dismissal with one custom detent, and 10, 0, 4 and 6 with two.
  The target calls it when it places the sheet. The counts follow no rule from these recordings. The same probe records, when the sheet with the two custom detents (heights 389 and 30) is
  presented with the taller one selected, content that fills the card with no bottom inset; the target gives it the inset of 34, as for every other sheet of that height. A recording of a set with
  a detent of 30 and a taller selected one could settle that.
- `indicator_visible_one_detent`, which also drew the indicator in a dark window, was quarantined (the oracle's runs did not agree) and discarded.
  `indicator_visible_medium_sheet` records the light window alone; the indicator in dark appearance stays unrecorded.

## Not observed

- A detent height between 60 and 100, between 100 and 150 or between 750 and 770 points traps. Recordings at 70, 80, 90, 110, 120, 130, 140, 755, 760 and 765 points would settle them.
- A negative, infinite or NaN height or fraction: negative is taken as zero, an infinite one as the large sheet, NaN traps.
- Detents in a compact height, other than `large`, trap. `medium` on a screen of another height traps.
- What a custom detent reads of the system's environment values other than the color scheme (size class, type size): the target gives the defaults.
- The indicator in dark appearance (the target adds where light appearance takes), and the indicator's accessibility element, which the target does not give.
- A drag that starts in a list or scroll view does not move the sheet.

## Not probed

- What a custom detent reads for `dynamicTypeSize` and `verticalSizeClass` through its context. The target declares neither key, nor the window's trait overrides. A custom detent that logs both in a
  window with a larger type size, and on a compact height, would settle it.
