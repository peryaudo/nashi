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

- `custom_call_count`: only the counts of calls of `height(in:)` differ (ADR-0313). Over its eight steps the oracle records 9, 0, 2, 3, 10, 0, 4 and 6 and the target gives 6, 2, 3, 1, 9, 3, 9
  and 2; both record 0 before the first step. The first four steps have one custom detent beside `large`, the others two custom ones. The target calls it when it places the sheet and when the sheet
  is dismissed, and the oracle's counts follow no rule from these recordings. A probe that repeats one state change and one selection change several times, counting after each the calls beside the
  runs of the presenter's and the content's `body`, could settle it. `test_custom_call_count_probe_matches_all_but_its_counts` holds its other records.

## Not observed

- Open, not verified against the oracle: a tap at the middle of that button, and with it the action count, the binding's write and the dismissal that the tap itself makes. No public call delivers a touch in the probe host; `large_detent_dismiss_button_hit` records the hit test and calls the action from code. A recording of an app under real touches would settle it.

- Open, not verified against the oracle: the accessibility label, traits and frame of an image-only button with an accessibility label in a top-trailing overlay of a `.large` sheet, whether it can be hit at that frame, and whether its activation dismisses the sheet. The probe host is no accessibility client, and `large_detent_labeled_image_button` records no element that carries the label. A recording under a client would settle it.

- Label-based scenario replay only searches the accessibility properties of individual view nodes. SwiftUI can publish a button's label, traits and frame in its hosting view's `accessibilityElements` list. The target snapshot includes that list, but the replay's button selector only considers `UIButton` nodes. A button carried by the list is therefore unavailable to that selector.

- A negative, infinite or NaN height or fraction: negative is taken as zero, an infinite one as the large sheet, NaN traps.
- Detents in a compact height, other than `large`, trap. `medium` on a screen of another height traps.
- What a custom detent reads of the system's environment values other than the color scheme (size class, type size): the target gives the defaults.
- The indicator in a dark window (the target adds where light appearance takes; the recordings of it did not agree), and the indicator's accessibility element, which the target does not give.
- A drag that starts in a list or scroll view does not move the sheet.

## Not probed

- What a custom detent reads for `dynamicTypeSize` and `verticalSizeClass` through its context. The target declares neither key, nor the window's trait overrides. A custom detent that logs both in a
  window with a larger type size, and on a compact height, would settle it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Covers.swift`:145: Keyboard avoidance in a floating sheet: where a text field low in a `.medium` or `.height(_:)` sheet goes while the keyboard is up. The target does not move the content.
- Review finding open, not verified against the oracle: what `GeometryProxy.size` and `frame(in: .local)` give inside a floating sheet. No golden records them. The target gives the sizes of the
  layout, before the scale (402 by 300 for the size at `.height(300)`, beside a global width of 386). A GeometryReader as the content of a sheet at `.medium` and at `.height(300)` that records
  both beside `frame(in: .global)` would settle it.
- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/Covers.md`:217: Accessibility frames inside a floating sheet: the frame of a labeled element that is the content of a `.medium` or `.height(_:)` sheet. No golden records it; the target reports the frame on the screen, after the sheet's scale.
