<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/TouchEvents

What the area leaves out. The memo is `docs/spec/UIKit/TouchEvents.md`.

## Not part of the area

- Other gestures: `UILongPressGestureRecognizer`, `UIPanGestureRecognizer`, `UIScreenEdgePanGestureRecognizer`,
  `UIPinchGestureRecognizer`, `UIRotationGestureRecognizer`, `UISwipeGestureRecognizer`, `UIHoverGestureRecognizer`. None is declared.
- Multi-touch: more than one finger, `isMultipleTouchEnabled` and `isExclusiveTouch` on `UIView`, and the effect of
  `numberOfTouchesRequired` above 1. The properties are declared; the views' two are unimplemented.
- `UIControl` target/action and event tracking. Direct text entry in `UITextField` is covered by [TextInput](TextInput.md). `UIControl` is declared with three subclasses for [FormControls](../SwiftUI/FormControls.md).
- App-defined recognizers. The module `UIKit.UIGestureRecognizerSubclass` is not provided, and the methods for subclasses
  are not declared: the four touch and four press methods of the recognizer, `touchesEstimatedPropertiesUpdated(_:)`, `reset()`,
  `ignore(_:for:)` (two), `canPrevent(_:)`, `canBePrevented(by:)`, `shouldReceive(_:)`, `shouldRequireFailure(of:)`,
  `shouldBeRequiredToFail(by:)`.
- Movement and cancellation from outside: a finger that moves, an interruption by the system.
- Scenes: the steps of the responder chain from the window over its scene (`UIKit/SceneLifecycle`).

## Types transcribed in part

These have `membersTranscribed` false in `api-docs/UIKit.json`; the area of the type has to complete them.

| Type | Entries made here | Left out |
|---|---|---|
| `UIResponder` | `next`, the four touch methods, first responder | presses, motion, remote control, input views, undo, menus and commands, key commands, text input mode, user activities, keyboard notifications and messages, `touchesEstimatedPropertiesUpdated(_:)`, the conformances |
| `UITouch` | locations, `view`, `window`, `tapCount`, `timestamp`, `type`, `phase`, `gestureRecognizers`, `Phase` and `TouchType` (whole) | radius, force, precise locations, Pencil angles, estimated properties with `Properties`, the two SpriteKit methods, the conformances |
| `UIEvent` | `allTouches`, the three `touches(for:)`, `timestamp`, `type`, `subtype`, `EventType`, `EventSubtype` and `ButtonMask` (whole) | `coalescedTouches(for:)`, `predictedTouches(for:)`, `buttonMask`, `modifierFlags`, the conformances |
| `UIGestureRecognizer` | the initializers, target and action, locations, `state` with `State` (whole), `view`, the flags, `name`, `delegate`, `require(toFail:)` | `buttonMask`, `modifierFlags`, the allowed touch and press types, `requiresExclusiveTouchType`, the methods for subclasses, the conformances |
| `UIGestureRecognizerDelegate` | six methods | `gestureRecognizer(_:shouldReceive:)` with a `UIPress` |
| `UIApplication`, `UIWindow` | `sendEvent(_:)` of both, `sendAction(_:to:from:for:)` | see `AppLaunch.md` |

`UIGestureRecognizer.init(coder:)` is declared, as its page lists it, and stays unimplemented: the area decodes no nib files.
`buttonMaskRequired` is declared because `UITapGestureRecognizer` is transcribed whole; a press of a pointer's button is not injected.

## Without a documentation page

- `UITouch()` and `UIEvent()` are `NSObject`'s initializer and have no entry.

## Not verified against the oracle

The delivery of a touch is built after the documentation and shown on the target by unit tests only. It is **not verified against the
oracle** and may never be reported as matching: no public API delivers a touch inside the host app, so no probe of the area can.
`UIKit/TouchDeliveryOnOracle` compares it later and removes these entries. They are Q12 to Q18 of the memo:

- the way of the event through `UIApplication.sendEvent(_:)` and `UIWindow.sendEvent(_:)`, and the view a tap goes to, also with two windows;
- `touchesBegan(_:with:)`, `touchesMoved(_:with:)`, `touchesEnded(_:with:)` and `touchesCancelled(_:with:)` under a tap: which are called,
  their order along the responder chain, and the values of `UITouch` and `UIEvent` in them;
- the tap recognizer under a tap: its states, the number, order and moment of its action messages, and its locations;
- `cancelsTouchesInView`, `delaysTouchesBegan`, `delaysTouchesEnded`, `isEnabled` and the delegate's methods in their effect on a tap;
- several recognizers on one view or along the superviews, and `require(toFail:)`;
- changes made within a callback: a view that leaves its window, a recognizer or a target that is removed.

The documentation is silent or disagrees on these; whatever the target does is a choice and no unit test asserts it:
the order of the action and `touchesCancelled`; `UITouch.view` after recognition; whether the delegate or the view is asked first
by `gestureRecognizerShouldBegin(_:)`; which of several recognizers wins; how often the window hit-tests for one tap.

## Unimplemented for want of a source

- A touch delivered to a tap recognizer with `numberOfTapsRequired` or `numberOfTouchesRequired` above 1 ends in
  `nashiUnimplemented`. The properties themselves work.
- The limits of a tap: greatest duration, greatest movement, and the longest pause between two taps. The documentation gives no
  numbers. They need an injection with a chosen duration, distance and pause.

Target choices for the unresolved delivery questions: one hit test at began, cancellation before the deferred action, clear the touch view after cancellation, ask the recognizer delegate before the owning view, and use eligible recognizers in hit-view-to-ancestor order, respecting stored and delegate failure requirements, and delegate permission for simultaneous recognition. `UIKitTouchDeliveryTests.testInjectedTapDelivery` exercises the injected sequence on the target only and is not an oracle result.

The package-only tap injection accepts a caller-supplied timestamp (zero by default). The session transport delivers `nashi tap` through this injection path, using its default zero timestamp. The host clock still needs integration. `BuildTests.test_app_scenario_launch_matches_recorded_minimal_app` verifies the gesture action changes a running app's tree on the target only. The target test uses a single window and instantaneous taps; interruptions and recognition of multiple-tap gestures are outside its assertions. When a hit view is removed and deallocated during `touchesBegan`, the target finishes the previously collected recognizers, including those on surviving ancestors, and sends no further touch callbacks to the released view. The target-only test checks that the surviving recognizer completes and the released view and its recognizer do not leak. It also checks D35 with cancellation disabled, both when the recognizer succeeds and when it fails. The test exercises both delegate failure-requirement methods afresh per attempt and independent completed taps before a run loop turn. Dependency cycles are resolved by failing the unresolved recognizers, a target-only choice.

The target judge passed all 185 public TouchEvents probes. The focused `UIKitTouchDeliveryTests.testInjectedTapDelivery` also passed on the target. Its assertions are documentation-based and do not compare with an oracle.

## First-responder focus and key input

The `UIKit/TextInput` implementation supplies these APIs and focused nil-target action dispatch. `make conform FILTER=UIKit/TouchEvents` reported 213/213 PASS, including all `focus_*`, `key_input_*` and first-responder compile probes. Remaining editing interaction, selection, keyboard and drawing gaps are in [TextInput](TextInput.md).

## SwiftUI behavior unverified under a tap or typed text

For a backlog line of its own. `Tests/TouchDeliveryApp` covers UIKit delivery alone; these need SwiftUI apps under the
oracle's taps and typing. The named files say what the target does.

| Gaps file (`docs/known-gaps/SwiftUI/`) | Unverified |
|---|---|
| `Appearance.md` | no action under `disabled(true)`; the tap region of an offset view; a tap on a view at opacity 0 or under an overlay |
| `Controls.md` | `Button` and `onTapGesture(count:perform:)` actions, their count and moment; tap region and nested gestures; pressed look |
| `FormControls.md` | tap on a `Toggle` and its label; `Slider` drag and `onEditingChanged`; segmented `Picker` taps; look while touched |
| `List.md` | touch region of a `Button` or `NavigationLink` row; scrolling by finger; the indicator frame after a touch on the list, its empty area or a control in a row |
| `NavigationStack.md`, `NavigationView.md` | push and pop by tap and the path writes; disabled links; a tap on a row beside its label |
| `Searchable.md`, `SearchableField.md` | focus by tap, typing, cancel and `dismissSearch`; the binding writes and their order; the clear image's tap; pull to refresh |
| `Shapes.md` | the tap region under `contentShape(_:eoFill:)` |
| `Sheet.md` | interactive dismissal by a swipe and `interactiveDismissDisabled(_:)` |
