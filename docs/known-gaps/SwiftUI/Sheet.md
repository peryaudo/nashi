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

- The former `navigation_bar_content` probe was quarantined because three oracle runs disagreed. The first app's `flag` recording in [first-app-trees.md](../../first-app-trees.md) gives the sheet frame as (0, 62, 402, 812) and the navigation bar's upper row as (0, 78, 402, 54), with a second large-title row at (0, 132, 402, 52). In the target's public `navigation_bar_content` result from `make conform FILTER=SwiftUI/Sheet` (`step0ModalFrame`, `step0BarFrames`, `step0LocalFrames`), the sheet is (0, 62, 402, 812), the toolbar-only navigation bar is (0, 78, 402, 54), and the modal content is (0, 132, 402, 708). After dismissal `step1ModalFrame` is null and `step1BarFrames` is empty. The recorded 16-point clearance agrees with the first app's upper bar origin. There is no stable oracle golden for the toolbar-only scenario, and the large-title row of the first app is still unverified on the target.
  The `SwiftUI/SheetQuarantined` fix item had a local conformance result of 11/12 PASS (1 QUARANTINED). The earlier oracle result records disagreement without individual run records, so it does not identify which fields varied. `tools/conform --discard` removed the quarantined source, quarantine line and one cached entry. The replacement `navigation_bar_geometry` isolates settled geometry and presentation state as separate records, omitting the broad evaluation, event order and hierarchy observations that could vary. The local `make conform FILTER=SwiftUI/Sheet` after replacement reported 11/12 PASS (1 NO_GOLDEN). The replacement has yet to receive three matching oracle runs under PROMPT.md §7.2 and pass conformance. If it still varies, comparison of individual oracle results is needed to identify the unstable records.
