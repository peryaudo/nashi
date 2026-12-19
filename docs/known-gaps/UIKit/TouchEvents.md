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

## Unspecified: waiting for something this area does not have

- No probe can deliver a tap yet. `oracle/OracleHost` starts no UI test and ProbeKit has no call to inject a tap, so Q12 to Q18 of
  the memo have no oracle record. No result about a delivered tap may be reported as matching until one exists.
- The limits of a tap: greatest duration, greatest movement, and the longest pause between two taps. The documentation gives no
  numbers. They need an injection with a chosen duration, distance and pause.
