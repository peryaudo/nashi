<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Sheet

The behavior this area covers is in [the memo](../../spec/SwiftUI/Sheet.md). The list below is not covered. A name marked "declared" has a declaration on the target that traps when used.
Every other name has no declaration on the target. Pages read 2026-12-20: those in the memo's table, under https://developer.apple.com/documentation/swiftui. The topic lists of
S/modal-presentations name the rest.

## Left out by the item's goal

- Detents: `presentationDetents(_:)`, `presentationDetents(_:selection:)`, `PresentationDetent` with its members, `CustomPresentationDetent`, `presentationDragIndicator(_:)`,
  `presentationContentInteraction(_:)` and `PresentationContentInteraction`. The sheet here has only its default, the large detent.
- Interactive dismissal: dismissing by a swipe down, with the write of `false` that SwiftUI then makes to the binding, and `interactiveDismissDisabled(_:)`. No probe can deliver a touch in the oracle's host
  app ([TouchEvents](../../spec/UIKit/TouchEvents.md)).
- `sheet(item:onDismiss:content:)`.
- Full-screen covers: `fullScreenCover(isPresented:onDismiss:content:)` and `fullScreenCover(item:onDismiss:content:)`.

## Not named by the goal

- Popovers: `popover(isPresented:attachmentAnchor:arrowEdge:content:)`, `popover(item:attachmentAnchor:arrowEdge:content:)`, `PopoverAttachmentAnchor`.
- Adaptation and sizing: the change to a full-screen cover in a vertically compact environment (landscape iPhone), `presentationCompactAdaptation(_:)`,
  `presentationCompactAdaptation(horizontal:vertical:)`, `PresentationAdaptation`, `presentationSizing(_:)` and its types, `presentationPlacement(_:)`, `PresentationPlacement`. The form sheet on a
  regular-width screen (iPad) is also left out.
- Look: `presentationCornerRadius(_:)`, `presentationBackground(_:)`, `presentationBackground(alignment:content:)`, `presentationBackgroundInteraction(_:)` and its type, and the visionOS breakthrough
  effect. The dimming, shadow, corner shape and scaling of the presenter (R3 of the memo) are not compared, because a frame does not show them.
- Dismissing from inside: `EnvironmentValues.dismiss` with `DismissAction`, `EnvironmentValues.isPresented`, and the deprecated `presentationMode`.
- Several presentations at once: two `sheet` modifiers on one view, a sheet presented from inside a sheet, and a sheet set to show while another presentation is running.
- The frames during the animations of presentation and dismissal.

The entries of the types named here that exist are under `SwiftUI/<Type>`, which are not target areas. What is missing stays so until these areas are queued.

## Outside the limits of the goal

At most the probes of the first review round cover these. Such probes may fail on the target with their goldens unchanged, and that is no finding against the item:

- Feedback that does not come to rest, for example an `onDismiss` or an `onAppear` in the content that turns the binding back each time.
- Non-finite or degenerate input, for example content with an infinite or negative frame, or a zero-size window.

## Open after review

- The large-title row in the first app's `flag` recording in [first-app-trees.md](../../first-app-trees.md) has frame (0, 132, 402, 52) and remains unverified on the target.

## The first app's pushed screens

The steps `country`, `flag`, `close` and `back` of `tools/app-scenario clean-architecture-swiftui`, compared with the
step `search` left out, since the target does not yet take the text there
([Searchable](Searchable.md#the-first-apps-later-steps)). Apart from what `launch` already reports, these remain:

- The title labels' widths of the replacement font (`UILabel` frames), and the `accessibility` entries.
- `flag`: the last switch of the sheet's environment-override panel is on in the recording and off on the target. The
  panel binds `EnvironmentValues.accessibilityEnabled`; the root's panel records it off. The probe goldens read false in a sheet in the probe host
  ([memo](../../spec/SwiftUI/Sheet.md#accessibility-probes)), and what makes it true under the scenario runner is not established, so the target keeps the inherited value.
- `flag` and `close`: the pushed list's hidden scroll indicator records frame y = 265.333333, height 543.666667 once the
  sheet has been up; the target keeps y = 802, height 7. No rule for this length is established.

## Accessibility probes

`accessibility_before_any_read`, `accessibility_read_then_sheet` and `accessibility_read_then_push` do not build on the target. Their walk of the window reads `isAccessibilityElement`, `accessibilityElements`,
`accessibilityElementCount()` and `accessibilityElement(at:)` on `NSObject`. The target declares only the first, on `UIView`, `api-docs/UIKit.json` has no entry for the other three, and the container members
are outside UIKit/AccessibilityBasics. The values their goldens record (false everywhere) are what the target gives, checked by the unit test `test_swiftui_accessibility_environment`.

## Resolved quarantine

- The former `navigation_bar_content` probe was quarantined because three oracle runs disagreed. The earlier oracle result records disagreement without individual run records, so it does not identify which fields varied. `tools/conform --discard` removed the quarantined source and its quarantine line. The replacement `navigation_bar_geometry` has a stable oracle golden for the toolbar-only geometry and settled presentation and dismissal state. The oracle answers are in the memo. The subsequent `make conform FILTER=SwiftUI/Sheet` reported 12/12 PASS, including the replacement, with no quarantined sheet probe.
