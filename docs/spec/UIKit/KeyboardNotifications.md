<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/KeyboardNotifications

Spec memo for the names of the keyboard's notifications and the keys of their user info, all declared by `UIResponder`.
"Documented behavior" holds own-words summaries of the cited pages. The public oracle goldens resolve Q1–Q4 below.

## Sources

Read 2026-12-20, one page at a time, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/uikit/uiresponder/...`.
`R` stands for `https://developer.apple.com/documentation/uikit/uiresponder`.

| Tag | Page |
|---|---|
| [willShow] [didShow] | R/keyboardwillshownotification, R/keyboarddidshownotification |
| [willHide] [didHide] | R/keyboardwillhidenotification, R/keyboarddidhidenotification |
| [willChange] [didChange] | R/keyboardwillchangeframenotification, R/keyboarddidchangeframenotification |
| [begin] [end] | R/keyboardframebeginuserinfokey, R/keyboardframeenduserinfokey |
| [duration] [curve] | R/keyboardanimationdurationuserinfokey, R/keyboardanimationcurveuserinfokey |
| [local] | R/keyboardislocaluserinfokey |

## Scope

- The eleven constants: that they exist, can be read, and have the oracle's text.
- Their `api-docs` entries stand under `UIKit/UIResponder`, the area of the type, which is transcribed in part.
  The entries and compile probes of `keyboardWillShowNotification`, `keyboardWillHideNotification` and
  `keyboardFrameEndUserInfoKey`, and those of the first two read through `UIApplication`, come from
  [the first app's inventory](FirstAppInventory.md) and stay as they are.
- The posting of the notifications belongs to `UIKit/TextInput`. It and everything else left out is in
  `docs/known-gaps/UIKit/KeyboardNotifications.md`.

## Declarations

- Each page shows a nonisolated, read-only constant of the class: `NSNotification.Name` for the six notifications, `String`
  for the five keys. They can be read off the main actor although `UIResponder` is isolated to it.
- Swift source has no stored class constant, so the target declares read-only class properties that subclasses outside the
  module cannot override.
- None is deprecated. The four show and hide pages name their platforms without versions, so those entries have an empty
  `availability`. The frame-change names are from iOS 5.0, the frame keys from 3.2, the animation keys from 3.0 and the
  locality key from 9.0.

## Documented behavior

The notifications. This is the posting side, which the area does not build.

- D1. The "will" names are posted just before the keyboard is shown, is dismissed, or changes its frame; the "did" names just
  after [willShow] [didShow] [willHide] [didHide] [willChange] [didChange].
- D2. Posting is on the main actor. From iOS 16.1 the notification's object is the `UIScreen` the keyboard is on; before, it
  was nil. An app on visionOS never receives them (the six pages).

The user info

| Key | Value under it |
|---|---|
| `keyboardFrameBeginUserInfoKey` | `NSValue` with the `CGRect` of the keyboard before its animation [begin] |
| `keyboardFrameEndUserInfoKey` | `NSValue` with the `CGRect` after it [end] |
| `keyboardAnimationDurationUserInfoKey` | `NSNumber` with the seconds as a `Double` [duration] |
| `keyboardAnimationCurveUserInfoKey` | `NSNumber` with a `UIView.AnimationCurve` [curve] |
| `keyboardIsLocalUserInfoKey` | `NSNumber` with a Boolean: whether this app caused the keyboard; other visible apps on iPadOS get false [local] |

- D3. Both rectangles are in the screen's coordinates for the device's current orientation, so an app converts them to its view
  and intersects before it uses them [begin] [end].

## Oracle observations

Q1 and Q2. The eleven strings are recorded individually in the corresponding `raw_<member>` public probes.

| Member (probe suffix) | Recorded value |
|---|---|
| `keyboardWillShowNotification` | `UIKeyboardWillShowNotification` |
| `keyboardDidShowNotification` | `UIKeyboardDidShowNotification` |
| `keyboardWillHideNotification` | `UIKeyboardWillHideNotification` |
| `keyboardDidHideNotification` | `UIKeyboardDidHideNotification` |
| `keyboardWillChangeFrameNotification` | `UIKeyboardWillChangeFrameNotification` |
| `keyboardDidChangeFrameNotification` | `UIKeyboardDidChangeFrameNotification` |
| `keyboardFrameBeginUserInfoKey` | `UIKeyboardFrameBeginUserInfoKey` |
| `keyboardFrameEndUserInfoKey` | `UIKeyboardFrameEndUserInfoKey` |
| `keyboardAnimationDurationUserInfoKey` | `UIKeyboardAnimationDurationUserInfoKey` |
| `keyboardAnimationCurveUserInfoKey` | `UIKeyboardAnimationCurveUserInfoKey` |
| `keyboardIsLocalUserInfoKey` | `UIKeyboardIsLocalUserInfoKey` |

Q3. Each `inherited_<member>` golden records the same string through `UIResponder`, `UIApplication` and `UIView`.

Q4. Each `post_<member>` golden for the six notification names records one call to the matching observer, with the posted
name, identical sender, five user-info entries and all five original string payloads. Each of the other five observers records
zero calls. Existing `NotificationCenter` delivery handles app-created notifications using these names and keys.

## Compile probes

One for each of the eight entries this item adds, with the name the entry gives. Each reads the constant in a function that is
nonisolated and has an annotated result (`NSNotification.Name` or `String`) and records `compiles`.

## Probe coverage

The public probes record each of the eleven strings individually and read each through `UIResponder`, `UIApplication` and
`UIView`. For each of the six notification names, a separate public probe posts once on its own notification center with
an ordinary object and five distinct string payloads under the five keyboard keys. Each observer has its own log, so the
records distinguish delivery, sender identity, payload preservation and collisions without depending on observer order.
String payloads exercise the constants as keys in app-created notifications; D3 and the system's payload types remain open.
The holdout repeats the inheritance behavior through other responder subclasses and the delivery behavior with different
payloads. Its sources are under `conformance/holdout/`.

## Not probed

- D1 to D3. They need a keyboard to appear, which needs a focused text input. The inputs that would settle them: a text field in the
  key window becomes and resigns first responder while the probe logs, for all six names, the order, the thread, the object and
  the user info; with the software keyboard shown and with a hardware keyboard attached.
