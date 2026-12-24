<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/TouchEvents

What the area leaves out. The memo is `docs/spec/UIKit/TouchEvents.md`.

## Not part of the area

- Other gestures: `UILongPressGestureRecognizer`, `UIPanGestureRecognizer`, `UIScreenEdgePanGestureRecognizer`,
  `UIPinchGestureRecognizer`, `UIRotationGestureRecognizer`, `UISwipeGestureRecognizer`, `UIHoverGestureRecognizer`. None is declared.
- Multi-touch: several fingers on one recognizer, `isExclusiveTouch` on `UIView`, and the effect of
  `numberOfTouchesRequired` above 1. The properties are declared; `isExclusiveTouch` is unimplemented.
- `UIControl` target/action and event tracking. Direct text entry in `UITextField` is covered by [TextInput](TextInput.md). `UIControl` is declared with three subclasses for [FormControls](../SwiftUI/FormControls.md).
- App-defined recognizers. The module `UIKit.UIGestureRecognizerSubclass` is not provided, and the methods for subclasses
  are not declared: the four touch and four press methods of the recognizer, `touchesEstimatedPropertiesUpdated(_:)`, `reset()`,
  `ignore(_:for:)` (two), `canPrevent(_:)`, `canBePrevented(by:)`, `shouldReceive(_:)`, `shouldRequireFailure(of:)`,
  `shouldBeRequiredToFail(by:)`.
- Movement and cancellation from outside: a tap recognizer does not fail for a finger that moves, and an interruption
  by the system other than the move to the background cancels nothing.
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

## Delivery: what the recording does not give

`docs/spec/UIKit/TouchEvents.md`, "Delivery of a tap", states what the oracle records; its "Not probed" names the rest.

- The window's system recognizer (`com.apple.UIKit.HomeAffordanceGate` in the recording's `states` lines) is not provided.

## Unimplemented for want of a source

- A touch delivered to a tap recognizer with `numberOfTapsRequired` or `numberOfTouchesRequired` above 1 ends in
  `nashiUnimplemented`. The properties themselves work.
- The limits of a tap: greatest duration, greatest movement, and the longest pause between two taps. The documentation gives no
  numbers. They need an injection with a chosen duration, distance and pause.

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

- Review finding open, not verified against the oracle: `Sources/UIKit/UIView.swift`:1557: Which touch callbacks a hit view gets after removing itself from its window in touchesBegan(_:with:) when no gesture recognizer takes part in the tap.
