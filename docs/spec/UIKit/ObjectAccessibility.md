<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/ObjectAccessibility

Spec memo for the accessibility members that UIKit gives every `NSObject` — `isAccessibilityElement`,
`accessibilityLabel`, `accessibilityValue`, `accessibilityHint`, `accessibilityTraits`, `accessibilityFrame`,
`accessibilityElements`, `accessibilityActivate()` — and for the namespace `UIAccessibility`: its status values and
`post(notification:argument:)`. What a view reads by default, and what the session's tree reports, stays in
[AccessibilityBasics](AccessibilityBasics.md), which also holds `UIAccessibilityTraits`.

## Sources

Read 2026-12-25 in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`, `A` for `U/uiaccessibility`, `N` for
`https://developer.apple.com/documentation/objectivec/nsobject-swift.class`.

| Tag | Page |
|---|---|
| [protocol] | U/uiaccessibility-protocol |
| [namespace] | A |
| [hint] [activate] [elements] | N/accessibilityhint, N/accessibilityactivate(), N/accessibilityelements |
| [status] | A/`<lowercased name>` for each of the status values listed below |
| [ear] | A/hearingdeviceear and …/left |
| [notification] | A/notification |
| [n.c] | A/notification/`<lowercased constant>` for the six constants |
| [post] | A/post(notification:argument:) |

[isElement], [label], [value], [traits] and [frame] are the pages of AccessibilityBasics, not read again. The pages of
`HearingDeviceEar.right`, `.both`, the two `init(rawValue:)` pages were not read; their `api-docs` entries take the type's
availability and the declaration the type's page lists.

## Members of every object

- [protocol]: the informal protocol `UIAccessibility` describes user interface elements to assistive apps. Standard
  views and controls implement it; `UIAccessibilityElement` implements it for elements that are not views. The
  members are declared on `NSObject`, so any object has them.
- All are main-actor instance properties, read-write: `isAccessibilityElement: Bool`, `accessibilityLabel: String?`,
  `accessibilityValue: String?`, `accessibilityHint: String?`, `accessibilityTraits: UIAccessibilityTraits`,
  `accessibilityFrame: CGRect`, `accessibilityElements: [Any]?` (iOS 8.0). The hint page has no prose.
- [elements]: an app sets the list on an object to add to the default hierarchy what assistive technologies should
  reach, for example the parts of a custom-drawn view. The system makes default elements for system-provided UI. The
  page does not say what the property reads before it is set, or whether the list is copied.
- [activate] (iOS 7.0): `accessibilityActivate() -> Bool` tells the element to activate itself; the system calls it
  when a VoiceOver user double-taps the element. An implementation activates and returns true on success, false
  otherwise. The page does not say what the inherited implementation does or returns for any class.
- Declarations in Nashi: the eight are `@objc open` members of an extension of `NSObject`, so that an app's subclass
  of `NSObject`, a view or a control overrides them and a read through a base type reaches the override. For this
  `UIAccessibilityTraits` bridges to `NSNumber`. `UIView` overrides seven of them (all but the hint) and keeps what
  AccessibilityBasics records. This replaces decision D1 of that memo.
- `accessibilityElementCount()`, `accessibilityElement(at:)` and the other container members stay as
  AccessibilityBasics has them, on `UIView` alone.

## UIAccessibility

- [namespace]: a struct that only serves as a namespace for UIKit's accessibility symbols.
- [status]: main-actor, read-only type properties, each telling whether a setting is on (iOS version that
  introduces it): `isVoiceOverRunning` (4.0), `isMonoAudioEnabled` (5.0), `isClosedCaptioningEnabled` (5.0, the
  Closed Captions + SDH setting), `isInvertColorsEnabled` (6.0, Classic Invert), `isGuidedAccessEnabled` (6.0),
  `isBoldTextEnabled` (8.0), `isDarkerSystemColorsEnabled` (8.0, Increase Contrast), `isGrayscaleEnabled` (8.0, Color
  Filters and Grayscale), `isReduceMotionEnabled` (8.0), `isReduceTransparencyEnabled` (8.0), `isSpeakScreenEnabled`
  (8.0), `isSpeakSelectionEnabled` (8.0), `isSwitchControlRunning` (8.0), `isShakeToUndoEnabled` (9.0),
  `isAssistiveTouchRunning` (10.0; the page says Guided Access must be on for a correct value),
  `isOnOffSwitchLabelsEnabled` (13.0), `isVideoAutoplayEnabled` (13.0), `shouldDifferentiateWithoutColor` (13.0),
  `prefersCrossFadeTransitions` (14.0, Reduce Motion and Prefer Cross-Fade Transitions),
  `buttonShapesEnabled` (14.0, deprecated 26.1), and `hearingDevicePairedEar` (10.0), of type `HearingDeviceEar`.
- [ear]: `HearingDeviceEar` is an option set with raw type `UInt` and the constants `left`, `right`, `both`.
- [notification]: `UIAccessibility.Notification` is a `RawRepresentable`, hashable struct with raw type `UInt32` and
  the constants `announcement` (4.0), `layoutChanged`, `screenChanged`, `pageScrolled` (4.2),
  `pauseAssistiveTechnology` (8.0), `resumeAssistiveTechnology` (8.0), nonisolated.
- [post] [n.c]: `post(notification:argument:)`, main actor, sends a notification to assistive apps. The argument is
  `nil` unless the notification says otherwise: the announcement string; an element to move to (optional, for layout
  and screen changes); a description of the scroll position; the identifier of the assistive technology to pause or
  resume, the two being posted in balance. With no assistive app no effect on the posting app is documented.
- The pages give no raw value and no default of any setting. The oracle's simulator is left as configured, so the
  status values are recorded there unchanged; the domain (all twenty Boolean values, the ear, and the raw values of
  the nine constants) is small and must be recorded whole.

## Unspecified: confirm with a probe

Defaults, on an instance of `NSObject` and of an app subclass that overrides nothing:

- U1. Each of the seven properties: for `isAccessibilityElement` true or false; for the three strings nil or `""`;
  traits raw value; frame zero or other; `accessibilityElements` nil or an empty array.
- U2. `accessibilityHint` of a new `UIView`, `UILabel`, `UIButton` and `UISwitch`, detached and in a window.

Writes and reads:

- U3. Whether each written value reads back on a plain object, nil and `""` included, and whether two objects keep
  their values apart. A string written from a mutable `NSMutableString` and then changed: the old or the new text.
- U4. `accessibilityElements` on a plain object and on a view: after writing a list, the same count, order and instances
  (`===`)? After writing `[]`, `[]` or nil? After writing nil? Is an element's own `isAccessibilityElement` or the
  owner's changed by the write?
- U5. `accessibilityHint` written on a view and on a label reads back; a written frame with no window reads back.

Overrides:

- U6. A subclass of `NSObject` that overrides each member: what a read through a variable typed `NSObject` or
  `AnyObject` answers, and whether a write through it reaches the override's setter. The same for a `UIView`,
  `UILabel` and `UISwitch` subclass, and what `super` reads inside the override.

Activation, the return value and what else happens:

- U7. A plain `NSObject`, and a subclass whose override returns true.
- U8. A new and an attached `UIView`, a `UILabel`, a `UIView` with a tap gesture recognizer (does its action run?).
- U9. `UIButton` with a `touchUpInside` and a primary action (do they run?), enabled and disabled; a `UIControl`;
  `UISwitch` (does `isOn` change, is `valueChanged` sent?); `UITextField` (does it become first responder?).
- U10. An object with `isAccessibilityElement` false and one with true: does the answer depend on it?

UIAccessibility:

- U11. Each status value and `hearingDevicePairedEar.rawValue` on the unchanged simulator.
- U12. Raw values of the six notification constants and the three ear constants; whether `both` equals
  `[left, right]`.
- U13. `post` with nil, a string and a view argument for each constant: it returns, and whether an observer on
  `NotificationCenter.default` sees anything, or a property of the argument changes.

## Under an accessibility client

The defaults a view reads under a session are those of AccessibilityBasics. No recording holds `accessibilityHint`,
an object that is no view, or a list an app writes; the oracle's host app does not show them.

## Ended the process

- `UIAccessibility.post(notification: .pauseAssistiveTechnology, argument:)`, a type method, on the main actor with no
  assistive technology running, the argument a `String` that names no assistive technology: the oracle's simulator
  raised `NSInvalidArgumentException`, asking for the identifier of the technology to pause (oracle observation,
  probe `post_scroll_pause_and_resume`, since discarded). Precondition: the argument is such an identifier.
  `resumeAssistiveTechnology` was not reached. No probe posts either constant: the identifiers are those of
  `AssistiveTechnologyIdentifier`, which the area does not declare. So U13 is asked for the other four constants.

## Probe coverage

Public probes: `compile_*` for the declarations in `api-docs/UIKit.json`; `defaults_*` and `hint_defaults_*` (U1, U2);
`writes_*`, `strings_*`, `elements_*`, `hint_and_value_*`, `frame_*` (U3–U5); `override_*` (U6); `activate_*`
(U7–U10); `status_*`, `notification_*`, `hearing_*` (U11, U12); `post_*` (U13). Holdout probes repeat part of these
behaviors with other inputs.
