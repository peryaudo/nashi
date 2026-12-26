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

## Oracle answers

Each names the public probes that show it.

- U1: on an `NSObject`, an app subclass, a `UIResponder`, a view controller and a gesture recognizer the element flag is
  false, the three strings and `accessibilityElements` nil, the traits 0 and the frame zero (`defaults_plain_object`,
  `defaults_app_subclass`, `defaults_nonview_uikit_objects`).
- U2: the hint of a new view, label, button, switch and text field is nil, detached and in a window, and so is
  `accessibilityElements` (`hint_defaults_detached_views`, `hint_defaults_attached_views`).
- U3–U5: every written value reads back, nil and `""` included; objects keep their values apart; a string written from a
  mutable string keeps the old text; a written hint and frame read back with no window (`writes_on_plain_object`,
  `writes_stay_with_their_object`, `strings_written_from_mutable_string`, `hint_and_value_written_on_views`,
  `frame_written_without_window`).
- U4: a written list reads back with its count; `[]` stays a list and nil removes it. It holds the written objects
  themselves in the written order, a repeated one as often as it was written, and a second write replaces the whole
  list, on a plain object, a view and a label. The write changes no element flag (`elements_written_on_plain_object`,
  `elements_emptied_and_removed`, `elements_keep_owner_flag`, `elements_written_on_view`).
- U6: a read and a write through `NSObject` or `AnyObject` reach the override (`override_read_through_base_types`,
  `override_written_through_base_type`, `override_in_view_subclass`).
- U7–U10: the inherited `accessibilityActivate()` returns false for every object, view and control asked, and runs no
  action, changes no switch and focuses no field (the `activate_*` probes).
- U11, U12: all status values are false but `isVideoAutoplayEnabled` and `isShakeToUndoEnabled`, the paired ear is 0
  (`status_values_unchanged_simulator`); `left` 2, `right` 4, `both` 6 (`hearing_ear_constants`); `announcement` 1008,
  `layoutChanged` 1001, `screenChanged` 1000, `pageScrolled` 1009, `pauseAssistiveTechnology` 1033,
  `resumeAssistiveTechnology` 1034 (`notification_raw_values`).
- U13: the four other notifications return, post nothing to `NotificationCenter.default` and change nothing on the
  argument (the `post_*` probes).

- U19: the inherited `accessibilityActivate()` also returns false for a search bar, a scroll view and its refresh
  control, which starts no refresh and moves no content, and to an override that calls it (`activate_container_views`,
  `activate_override_calling_inherited`).
- U20: a `UIColor`, a `UIImage`, a `UINavigationItem` and a `CALayer` read the defaults of U1. So do a mutable and an
  immutable `NSArray` of two objects and an empty one, but for `accessibilityElements`: each lists its own objects in
  order, the empty one an empty list, and the mutable one does again after a write of a list and then of nil
  (`defaults_value_and_collection_objects`). The golden of commit 03f1a2986f, from an earlier oracle run of the probe,
  reads nil in all of these, so this too differs between two states of a process; the target follows the golden.
- U21: writes read back on framework objects, on containers in a window, hidden and removed, and after a view moves;
  trait bits without a name are kept up to all 64; a list keeps strings, numbers and nested arrays; and overrides in
  subclasses of a controller, a recognizer, an image view and a scroll view are read through base types (the `writes_*`,
  `hint_written_*`, `frame_written_stays_*`, `elements_holding_*`, `elements_reversed_*` and `override_in_*` probes).
- U22: an override that answers true on every third call is what a read through `NSObject` returns, call by call
  (`activate_override_with_changing_answers`). Writes through `NSObject` reach a control subclass's setters, and its
  getters add to what `UIControl` reads (`override_in_control_subclass`). A second write replaces a gesture
  recognizer's label with nil, its value with `""`, its traits and its frame, and leaves what was not written again
  (`writes_replaced_on_gesture_recognizer`).

- U23: a `CALayer` reads its written members back, but its `accessibilityFrame` stays zero
  (`writes_on_framework_objects`). The inherited activation returns false for a slider, a segmented control and a
  layer, and does not change the slider's value (`activate_views_and_label`, `activate_override_calling_inherited`).
  The segmented control of the golden has no segments, since the target lacks `init(items:)`, and its selected index
  stays -1; an earlier version of the probe (commit f7cc9ea069) recorded false for one with three segments, its
  selection unchanged.

Not probed: the list of an `NSSet` or `NSDictionary` (the target gives none).

## A view given a list

Two recordings of `view_list_count_and_elements` differ in what `accessibilityElementCount()` and
`accessibilityElement(at:)` of a `UIView` answer after a list was written to its `accessibilityElements`:

- U14: in the golden, the count is 0 and the element at every index nil, with a list of two, after `[]` and after nil,
  and the count of a view only ever given nil is 0 (`view_list_count_and_elements`).
- The golden of commit b5178a345a, from an earlier oracle run of the same probe without its last record, holds the
  other state: the count is the list's, the element at an index is the object the list holds there, after `[]` the
  count is 0 and after nil it is `NSNotFound` (9223372036854775807).

The written list itself reads back in the state of the golden (`elements_written_on_view`). The target follows the
rule of the views and bar items: it answers as the earlier run while a session serves it, and as the golden otherwise.

- U15: the element is nil, and the call returns, at the index equal to the count and at -1 with a list, and at -1
  after `[]` and after nil (`view_list_index_out_of_range`).

- U17: `index(ofAccessibilityElement:)` of such a view returns `NSNotFound` for every object asked: one listed once,
  one listed twice and one not listed, and so it does after `[]` and after nil (`view_list_index_of_objects`;
  declaration from N/index(ofaccessibilityelement:), read 2026-12-26). No recording holds the index in the state where
  the count follows the list: under a session the target ends the process for a view with a list that is not empty, and
  otherwise returns `NSNotFound` for every view that lists no elements of its own.

The index on a view never given a list is `NSNotFound` too (last record of `view_list_index_of_objects`).

## Bar button items

- U16 (an earlier version of `defaults_bar_button_items` and of `defaults_nonview_uikit_objects`, commits
  804a678294 and d39b242bff, under the client state of "Two states of a process"): every item asked is an element with
  no value and the trait `button` (raw 1) alone: one titled "Done", a disabled one titled "Save" (no `notEnabled`),
  one with a nil title, one with an image and no title, the system items `done` and `flexibleSpace`, and one with a
  custom label that has text. The labels are "Done" and "Save" for the titled items and "Done" for the system item
  `done`, and nil for the rest, the custom view's text included. Both probes now write an item's members and read them
  back: what was written is read.
- U18 (`defaults_system_item_labels`): each of the 26 system items, `done` included, is no element and reads a nil
  label and value and no trait. A `UILabel` with text read as no element just before (`labelElement`).

The two recordings of `done` differ with the label's, so an item follows the rule of the views: the target reads the
values of U16 while a session serves it and those of `NSObject` otherwise, and keeps written ones. Under a session the
labels of the system items other than `done` and `flexibleSpace` are not recorded and end the process.

## Two states of a process

The oracle answers the probes of a request in one process. In some requests views and bar button items read the values
of "Under an accessibility client" in AccessibilityBasics with no session: a `UILabel` with text is an element
labelled by its text with trait `staticText`, a `UISwitch` is an element whose value is its state and stays so after a
value is written, and a bar button item is an element with trait `button` (raw 1), no value, and its title as label
("Done" also for the system item `done`, nil for an untitled, image or custom-view item and for `flexibleSpace`).
Earlier versions of the `override_in_*`, `elements_written_on_view`, `hint_and_value_*` and `defaults_bar_*` probes
recorded these (commits 804a678294 to d39b242bff). Other requests read false, nil and no trait
(`defaults_system_item_labels`, AccessibilityBasics). Something an earlier probe of the process does switches it over;
what is not identified. Constraint on probes: none records a default of a view or bar button item that differs between
the two states; it writes the value before reading it. The target takes the client values only while a session serves
it.

## Under an accessibility client

The defaults a view reads under a session are those of AccessibilityBasics. No recording holds `accessibilityHint`,
an object that is no view, or a list an app writes; the oracle's host app does not show them. The target ends the
process when a session's tree is asked for and a view holds a written list.

## Ended the process

- `UIAccessibility.post(notification: .pauseAssistiveTechnology, argument:)`, a type method, on the main actor with no
  assistive technology running, the argument a `String` that names no assistive technology: the oracle's simulator
  raised `NSInvalidArgumentException`, asking for the identifier of the technology to pause (oracle observation,
  probe `post_scroll_pause_and_resume`, since discarded). Precondition: the argument is such an identifier.
  `resumeAssistiveTechnology` was not reached. No probe posts either constant: the identifiers are those of
  `AssistiveTechnologyIdentifier`, which the area does not declare. So U13 is asked for the other four constants.

`post_with_container_and_string_arguments` is quarantined: three oracle runs did not agree on it, so what is posted to
`NotificationCenter.default` for a container or string argument is not established.

## Probe coverage

Public probes: `compile_*` for the declarations in `api-docs/UIKit.json`; `defaults_*` and `hint_defaults_*` (U1, U2);
`writes_*`, `strings_*`, `elements_*`, `hint_and_value_*`, `frame_*` (U3–U5); `override_*` (U6); `activate_*`
(U7–U10); `status_*`, `notification_*`, `hearing_*` (U11, U12); `post_*` (U13). `defaults_bar_*` writes to other bar button items, and `view_list_*` the count and
elements of a view given a list (U14, U15), `view_list_index_of_*` the index in it (U17), and
`defaults_system_*` every system item (U18). `UITabBarItem` is not declared
in `api-docs` and is not asked. Holdout probes repeat part of these
behaviors with other inputs.
