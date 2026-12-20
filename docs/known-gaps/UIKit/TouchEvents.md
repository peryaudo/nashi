<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/TouchEvents

What the area leaves out. The memo is `docs/spec/UIKit/TouchEvents.md`.

## Not part of the area

- Other gestures: `UILongPressGestureRecognizer`, `UIPanGestureRecognizer`, `UIScreenEdgePanGestureRecognizer`,
  `UIPinchGestureRecognizer`, `UIRotationGestureRecognizer`, `UISwipeGestureRecognizer`, `UIHoverGestureRecognizer`. None is declared.
- Multi-touch: more than one finger, `isMultipleTouchEnabled` and `isExclusiveTouch` on `UIView`, and the effect of
  `numberOfTouchesRequired` above 1. The properties are declared; the views' two are unimplemented.
- `UIControl` with its target and action and its event tracking, and the controls built on it.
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

## Unimplemented for want of a source

- A touch delivered to a tap recognizer with `numberOfTapsRequired` or `numberOfTouchesRequired` above 1 ends in
  `nashiUnimplemented`. The properties themselves work.
- The limits of a tap: greatest duration, greatest movement, and the longest pause between two taps. The documentation gives no
  numbers. They need an injection with a chosen duration, distance and pause.

Target choices for the unresolved delivery questions: one hit test at began, cancellation before the deferred action, clear the touch view after cancellation, ask the recognizer delegate before the owning view, and use eligible recognizers in hit-view-to-ancestor order, respecting stored failure requirements and delegate permission for simultaneous recognition. `UIKitTouchDeliveryTests.testInjectedTapDelivery` exercises the injected sequence on the target only and is not an oracle result.

The package-only tap injection accepts a caller-supplied timestamp (zero by default). The host clock and real interaction transport still need integration. The target test uses a single window and instantaneous taps; interruption or removal during delivery, multiple taps, and the delegate failure-requirement callbacks are outside its assertions.

## Public mask boundary pending oracle coverage

`make conform FILTER=UIKit/TouchEvents` judged the target at 175/177 PASS. The repaired coordinate-array probes all pass. The two remaining failures are `button_mask_boundary_63` and `button_mask_boundary_64`: both expect zero while the current full-width shift produces nonzero values. The goldens for buttons 1 through 3 and the new extremes do not establish which of buttons 4 through 62 produce masks. The upper limit and intervening behavior require oracle observations before changing the rule.

The focused `UIKitTouchDeliveryTests.testInjectedTapDelivery` passed on the target. Its assertions are documentation-based and do not compare with an oracle.
