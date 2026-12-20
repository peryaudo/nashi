<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/TouchEvents

What the area leaves out. The memo is `docs/spec/UIKit/TouchEvents.md`.

## Not part of the area

- Other gestures: `UILongPressGestureRecognizer`, `UIPanGestureRecognizer`, `UIScreenEdgePanGestureRecognizer`,
  `UIPinchGestureRecognizer`, `UIRotationGestureRecognizer`, `UISwipeGestureRecognizer`, `UIHoverGestureRecognizer`. None is declared.
- Multi-touch: more than one finger, `isMultipleTouchEnabled` and `isExclusiveTouch` on `UIView`, and the effect of
  `numberOfTouchesRequired` above 1. The properties are declared; the views' two are unimplemented.
- `UIControl` target/action and event tracking, and controls including `UITextField`. `UIControl` is declared with three subclasses for [FormControls](../SwiftUI/FormControls.md).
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
| `UIResponder` | `next`, the four touch methods | first responder, presses, motion, remote control, input views, undo, menus and commands, key commands, text input mode, user activities, keyboard notifications and messages, `touchesEstimatedPropertiesUpdated(_:)`, the conformances |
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

## Not established: the button range of `UIEvent.ButtonMask.button(_:)`

The documentation gives no limits for the button number. The goldens of the `button_mask_*` probes record masks for -1, for
0 to 65, and for `Int.min` and `Int.max`; the target gives what they record. The range between the observed values, from 66 up to
`Int.max` - 1 and from `Int.min` + 1 up to -2, is **not established**, and neither is a rule for which numbers are supported.
The target returns an empty mask for those unobserved numbers as a target-only choice. This entry answers any request for more
observations of the range: the area adds no probe of button masks, of integer extremes or of non-finite points (ADR-0261,
amendments of 2026-12-20).
`UIKit/ButtonMaskRange` takes the question and removes this entry.

## Unimplemented for want of a source

- A touch delivered to a tap recognizer with `numberOfTapsRequired` or `numberOfTouchesRequired` above 1 ends in
  `nashiUnimplemented`. The properties themselves work.
- The limits of a tap: greatest duration, greatest movement, and the longest pause between two taps. The documentation gives no
  numbers. They need an injection with a chosen duration, distance and pause.

Target choices for the unresolved delivery questions: one hit test at began, cancellation before the deferred action, clear the touch view after cancellation, ask the recognizer delegate before the owning view, and use eligible recognizers in hit-view-to-ancestor order, respecting stored and delegate failure requirements, and delegate permission for simultaneous recognition. `UIKitTouchDeliveryTests.testInjectedTapDelivery` exercises the injected sequence on the target only and is not an oracle result.

The package-only tap injection accepts a caller-supplied timestamp (zero by default). The session transport delivers `nashi tap` through this injection path, using its default zero timestamp. The host clock still needs integration. `BuildTests.test_app_scenario_launch_matches_recorded_minimal_app` verifies the gesture action changes a running app's tree on the target only. The target test uses a single window and instantaneous taps; interruptions and recognition of multiple-tap gestures are outside its assertions. When a hit view is removed and deallocated during `touchesBegan`, the target finishes the previously collected recognizers, including those on surviving ancestors, and sends no further touch callbacks to the released view. The target-only test checks that the surviving recognizer completes and the released view and its recognizer do not leak. It also checks D35 with cancellation disabled, both when the recognizer succeeds and when it fails. The test exercises both delegate failure-requirement methods afresh per attempt and independent completed taps before a run loop turn. Dependency cycles are resolved by failing the unresolved recognizers, a target-only choice.

The target judge passed all 185 public TouchEvents probes. The focused `UIKitTouchDeliveryTests.testInjectedTapDelivery` also passed on the target. Its assertions are documentation-based and do not compare with an oracle.

## Deferred to UIKit/TextInput

The public focus and key-input probes and their oracle goldens remain available.
The target does not declare the first-responder APIs. `UIKeyInput` and `UITextField` are declared and unimplemented
(see [KeyboardNotifications](KeyboardNotifications.md)), for which `compile_UIKeyInput_deleteBackward`, `compile_UIKeyInput_hasText`,
`compile_UIKeyInput_insertText`, `compile_type_UIKeyInput`, `compile_UITextField_text` and `compile_type_UITextField` ask.
These probes await UIKit/TextInput:

- `compile_UIResponder_becomeFirstResponder`, `compile_UIResponder_canBecomeFirstResponder`,
  `compile_UIResponder_canResignFirstResponder`, `compile_UIResponder_isFirstResponder`,
  `compile_UIResponder_resignFirstResponder`
- `focus_acquisition`, `focus_default_responder`, `focus_detached`, `focus_refusal`,
  `focus_resignation`, `focus_resignation_refused`, `focus_transfer`, `focus_transfer_blocked`,
  `focus_transfer_candidate_refuses`, `focus_remove_ancestor`, `focus_remove_from_window`, `focus_text_field`
- `application_send_nil_target_focused`
- `key_input_empty_delete`, `key_input_insert`, `key_input_unicode_delete`, `key_input_nil_text`

UIKit sessions reject text requests until that area implements focus and key input.

After the text entry declarations, `make conform FILTER=UIKit/TouchEvents` reported 191/213 PASS (18 FAIL, 4 TRAP).
The six compile probes named before the list now pass. The listed first-responder and focused action probes fail to compile
because the first-responder API is absent. The four `key_input_*` probes trap in `UIControl.init(frame:)` because text
entry behavior remains unimplemented.
