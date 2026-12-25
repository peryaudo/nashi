<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Sheet

The behavior this area covers is in [the memo](../../spec/SwiftUI/Sheet.md). The list below is not covered. A name marked "declared" has a declaration on the target that traps when used.
Every other name has no declaration on the target. Pages read 2026-12-20: those in the memo's table, under https://developer.apple.com/documentation/swiftui. The topic lists of
S/modal-presentations name the rest.

## Left out by the item's goal

Detents, the drag indicator, interactive dismissal, the item form and the covers below are the subject of [Covers](../../spec/SwiftUI/Covers.md).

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
  effect. The sheet's shadow and a scaling of the presenter (R3 of the memo) are not drawn, because no recording shows them.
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

## Drawing

- The bottom corners are cut only in the picture `nashi screenshot` takes; drawing the window keeps them square, as the simulator's offscreen drawing does ([memo](../../spec/SwiftUI/Sheet.md#the-picture-of-the-screen)).
  Their radius of 62 points is read from one picture of one screen, and is not established for another screen size.
- `drawn_mask_control` does not build on the target: it names `CALayer.cornerCurve` with `.continuous`, of the type `CALayerCornerCurve`, which the target does not declare
  ([QuartzCore/CALayer](../QuartzCore/CALayer.md)). The corner radius of a view's own mask is drawn as before.
- The dark colors of the controls and bars in a sheet are not observed ([Appearance](Appearance.md#the-dark-style)).

## The first app's pushed screens

Of `tools/app-scenario clean-architecture-swiftui`, `country` matches, `back` is in [Searchable](Searchable.md#the-first-apps-later-steps), and these remain:

- `flag`: the last switch of the sheet's environment-override panel is on in the recording, bound to a copy of `EnvironmentValues.accessibilityEnabled` made in `onAppear`. The target copies true in the test
  app's sheet of that shape ([memo](../../spec/SwiftUI/Sheet.md#under-an-accessibility-client)); the first app's scenario has not been compared again.
- `flag` and `close`: the pushed list's hidden scroll indicator records frame y = 265.333333, height 543.666667 once the
  sheet has been up; the target keeps y = 802, height 7. No rule for this length is established.

## Accessibility probes

`Tests/SheetAccessibilityApp` has no `Package.swift`, which workers may not create, so `tools/app-scenario --source-directory` cannot run it (`nashi run` needs the manifest). Its logged lines were compared by hand
through `nashi install` and `nashi run`: each reader's lines match the recording; the order between readers differs in places. Its trees have not been compared.

The three `accessibility_*` probes pass. Not established, and named in [the memo](../../spec/SwiftUI/Sheet.md#evaluations-at-installation): which views a stack's or a sheet's installation evaluates again. The
target does so for a view that stores `@State`; a view that stores only other dynamic properties is not recorded.

## Resolved quarantine

- The former `navigation_bar_content` probe was quarantined because three oracle runs disagreed. The earlier oracle result records disagreement without individual run records, so it does not identify which fields varied. `tools/conform --discard` removed the quarantined source and its quarantine line. The replacement `navigation_bar_geometry` has a stable oracle golden for the toolbar-only geometry and settled presentation and dismissal state. The oracle answers are in the memo. The subsequent `make conform FILTER=SwiftUI/Sheet` reported 12/12 PASS, including the replacement, with no quarantined sheet probe.
- Under an accessibility client, not verified against the oracle: `EnvironmentValues.accessibilityEnabled` in a sheet presented at launch, in several hosting controllers, in a new `EnvironmentValues()`, and when a client attaches or leaves later.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIViewController.swift`:258: Default background of a sheet in the dark style (a sheet whose content draws no background of its own): the target draws systemBackground resolved dark, black.
