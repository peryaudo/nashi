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

## Public probe awaiting repair

- `compile_sheet` records `compiles: true` on the oracle. The target reports a compile error because the probe uses `Color.blue`, which is outside the declared Color members. The existing `Color.red` and `Color.clear` can exercise the same multiple-child builder signature. The probe is left in place for the probe author.

## Open after review

None yet.
