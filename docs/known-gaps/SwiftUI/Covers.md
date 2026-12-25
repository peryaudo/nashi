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

- `cover_item_new_id`: when a cover's item changes to another `id`, the oracle records `disappear:modal2`, `appear:modal2`, no `onDismiss`, and keeps the first content's frame at y 936. The
  target dismisses and presents as it does for a sheet (`onDismiss`, `disappear:modal1`, `appear:modal2`). No rule covers both; recordings of `onDismiss` and of the first content's later
  `onDisappear` for a change to a third item could settle it.
- `custom_call_count`: the oracle records 5 calls of `height(in:)` at presentation and 8 after dismissal. The target calls it once for each placement it computes. The counts follow no rule
  from these recordings.

## Not observed

- A floating sheet between 30 and 200 points high: the target floats one lower than the bottom safe area (34) 28 points in, and any other 8 points in. Heights between 500 and 778 points float
  8 points in. Recordings at 40, 100, 150, 600 and 750 points would settle both.
- A negative, infinite or NaN height or fraction: negative is taken as zero, an infinite one as the large sheet, NaN traps.
- Detents in a compact height, other than `large`, trap. `medium` on a screen of another height traps.
- What a custom detent reads of the system's environment values (color scheme, size class, type size): the target gives the defaults.
- The indicator in dark appearance (the target adds where light appearance takes), and the indicator's accessibility element, which the target does not give.
- A drag that starts in a list or scroll view does not move the sheet.

## Not probed

- What a custom detent reads for `dynamicTypeSize` and `verticalSizeClass` through its context. The target declares neither key, nor the window's trait overrides. A custom detent that logs both in a
  window with a larger type size, and on a compact height, would settle it.
