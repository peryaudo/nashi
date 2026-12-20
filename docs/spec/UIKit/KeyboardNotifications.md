<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/KeyboardNotifications

Spec memo for the names of the keyboard's notifications and the keys of their user info, all declared by `UIResponder`,
and for the declarations, without behavior, of the public types of text entry that code names beside them.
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

The types of text entry, read the same day the same way. `U` stands for `https://developer.apple.com/documentation/uikit`.
The page of each member declared was read too; its address is the `url` of its entry in `api-docs/UIKit.json`.

| Tag | Page |
|---|---|
| [traits] [keyinput] | U/uitextinputtraits, U/uikeyinput |
| [control] | U/uicontrol |
| [field] [fielddelegate] [reason] | U/uitextfield, U/uitextfielddelegate, U/uitextfield/didendeditingreason |
| [textview] | U/uitextview |
| [enums] | U/uikeyboardtype, U/uikeyboardappearance, U/uireturnkeytype, U/uitextautocapitalizationtype, U/uitextautocorrectiontype, U/uitextspellcheckingtype, U/uitextinlinepredictiontype, U/uitextsmartquotestype, U/uitextsmartdashestype, U/uitextsmartinsertdeletetype, U/uiwritingtoolsbehavior, U/uitextmathexpressioncompletiontype |

## Scope

- The eleven constants: that they exist, can be read, and have the oracle's text.
- Their `api-docs` entries stand under `UIKit/UIResponder`, the area of the type, which is transcribed in part.
  The entries and compile probes of `keyboardWillShowNotification`, `keyboardWillHideNotification` and
  `keyboardFrameEndUserInfoKey`, and those of the first two read through `UIApplication`, come from
  [the first app's inventory](FirstAppInventory.md) and stay as they are.
- The public types of text entry, as declarations only: they exist, with documented signatures, and every body is
  `nashiUnimplemented`. Their behavior belongs to `UIKit/TextInput`.
- The posting of the notifications belongs to `UIKit/TextInput`. It and everything else left out is in
  `docs/known-gaps/UIKit/KeyboardNotifications.md`.

## Declarations

- Each page shows a nonisolated, read-only constant of the class: `NSNotification.Name` for the six notifications, `String`
  for the five keys. They can be read off the main actor although `UIResponder` is isolated to it.
- Swift source has no stored `class let` declaration, so the target uses inherited, nonisolated `static let` constants.
- None is deprecated. The four show and hide pages name their platforms without versions, so those entries have an empty
  `availability`. The frame-change names are from iOS 5.0, the frame keys from 3.2, the animation keys from 3.0 and the
  locality key from 9.0.

### The types of text entry

Each entry stands in the area of its type, `UIKit/<Type>`, none of which is a target area. `membersTranscribed` is true for the
enumerations alone.

| Type | What is declared |
|---|---|
| `UITextInputTraits` [traits] | Refines `NSObjectProtocol`. The fifteen properties whose type is `Bool` or one of the twelve enumerations below, all optional and settable |
| the twelve enumerations [enums] | Every case, the two deprecated aliases `UIKeyboardType.alphabet` and `UIKeyboardAppearance.alert`, `init(rawValue:)` and `rawValue`, over `Int` |
| `UIKeyInput` [keyinput] | Refines `UITextInputTraits`. Its three members, all required |
| `UIControl` [control] | `init(frame:)`, `init(coder:)` |
| `UITextField` [field] | Subclass of `UIControl` that adopts `UIKeyInput`: `text`, `delegate`, the three members of `UIKeyInput`, and the enumeration `DidEndEditingReason` |
| `UITextFieldDelegate` [fielddelegate] | Refines `NSObjectProtocol`. The ten methods whose types the target has, all optional |
| `UITextView` [textview] | Subclass of `UIScrollView` that adopts `UIKeyInput`: `init(frame:)`, `init(coder:)`, `text`, the three members of `UIKeyInput` |

- T1. The enumerations that an optional requirement names are Objective-C enumerations over `Int`, since a requirement can be
  optional only where its types are visible to Objective-C. The pages list the cases and give no number for them, and the order on
  a page is not said to be the order of the numbers. Both directions of the raw value therefore trap on the target.
- T2. `UITextField` declares no initializer. Creating one reaches `UIControl.init(frame:)` or `UIControl.init(coder:)`, which trap.
  `UITextView` declares its own two, since the initializers it would inherit from `UIScrollView` work and would give a live view
  that is no text view. `init(frame:)` is documented on the page of `UIView`; the text view's page lists the one with a text
  container, whose type the target lacks.
- T3. `DidEndEditingReason.cancelled` is documented for tvOS alone [reason]. Its entry has `iOS` null, and the target does not declare it.
- T4. `delegate` is documented as weak. Accessors that trap store nothing, so the declaration has no `weak`.
- T5. The Objective-C names of the delegate's methods and of `secureTextEntry`, whose Swift name is `isSecureTextEntry`, are those
  the pages identify the symbols by.
- T6. `textField(_:shouldChangeCharactersIn:replacementString:)` is deprecated from iOS 27.0, after the oracle's 26.2.
  `textField(_:shouldChangeCharactersInRanges:replacementString:)` and `allowsNumberPadPopover` are from 26.0, so the oracle has all three.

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

For the types of text entry the `compileProbe` of each entry gives the probe's name, all under `UIKit/KeyboardNotifications`. A probe
names the type or forms the typed access in a closure it does not call, and records `compiled`. Nothing of these types is run: a call would trap
on the target and its answer belongs to `UIKit/TextInput`. The conformances of one type share one probe. What the entries of
`UIKeyInput`, `UITextField` and `UITextField.text` name under `UIKit/TouchEvents` exists already and is not repeated.
`DidEndEditingReason.cancelled` gets none (T3).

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
- Unspecified: confirm with a probe, all for `UIKit/TextInput`, none in this item:
  - the raw value of each case of the twelve enumerations and of `DidEndEditingReason`, and whether `init(rawValue:)` gives nil or
    a value for a number no case has. No rule generates the numbers, so every case must be recorded, with one number below and one above them;
  - which case each of `alphabet` and `alert` equals: compare each with every case of its type;
  - the value each property of `UITextInputTraits` has on a new `UITextField` and a new `UITextView`;
  - whether `text` of a new `UITextField` and of a new `UITextView` is nil or empty, and what it reads after nil is set;
  - of the two `textFieldDidEndEditing` methods, which is called on a delegate that implements both, and on one that implements only
    the older; likewise for the two methods that ask about a change of characters.
