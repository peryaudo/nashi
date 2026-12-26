<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/ObjectAccessibility

The area covers eight accessibility members of `NSObject`, and of `UIAccessibility` the status values and
`post(notification:argument:)` ([memo](../../spec/UIKit/ObjectAccessibility.md)).

## Not declared

- Other members of the informal protocol `UIAccessibility`
  (https://developer.apple.com/documentation/uikit/uiaccessibility-protocol): `accessibilityHeaderElements`,
  `accessibilityAttributedHint`, `accessibilityAttributedLabel`, `accessibilityAttributedValue`,
  `accessibilityLanguage`, `accessibilityTextualContext`, `accessibilityUserInputLabels`,
  `accessibilityAttributedUserInputLabels`, `accessibilityCustomRotors`, `accessibilityElementsHidden`,
  `accessibilityRespondsToUserInteraction`, `accessibilityViewIsModal`, `shouldGroupAccessibilityChildren`,
  `accessibilityDirectTouchOptions`, `accessibilityActivationPoint`, `accessibilityNavigationStyle`,
  `accessibilityPath`, `accessibilityIdentifier` and the block-based `…Block` properties.
- The container protocol (`UIAccessibilityContainer`): on an object that is no view, `accessibilityElementCount()`,
  `accessibilityElement(at:)` and `index(ofAccessibilityElement:)`; `accessibilityContainerType`,
  `UIAccessibilityElement`, `accessibilityContainer`, `accessibilityFrameInContainerSpace`.
- The action, focus, scrolling, reading-content, drag and drop, hit-testing and identification protocols:
  increment, decrement, escape, magic tap, scroll, zoom, custom actions (`UIAccessibilityCustomAction`), focus
  callbacks, `UIAccessibilityReadingContent`.
- Of the namespace `UIAccessibility`: the status and notification names (`…DidChangeNotification`,
  `announcementDidFinishNotification`, `elementFocusedNotification`), their user-info keys and message types,
  Guided Access requests and restrictions, `convertToScreenCoordinates(_:in:)`, `focusedElement(using:)`,
  `registerGestureConflictWithZoom()`, `zoomFocusChanged(zoomType:toFrame:in:)`, `AssistiveTechnologyIdentifier`,
  `ZoomType`, `DirectTouchOptions`.

## Behavior

- Settings cannot be switched on: no probe can change them on the oracle, and the target has no setting for them.
- What these members read for an object that is no view under an accessibility client is not recorded.
- Under an accessibility client the label of a system bar button item other than `done` and `flexibleSpace` is not
  recorded and ends the process. `UITabBarItem` and other objects that are no view read the defaults of `NSObject`.
- With no session, a view given a list answers count 0 and no element, as the golden records. An earlier oracle run
  of the same probe answered from the list (memo, "A view given a list").
- The session's tree of a view that was given a list ends the process. So do the count, element and index of a view
  that lists elements of its own.
- `post(notification:argument:)` ends the process for `pauseAssistiveTechnology` and `resumeAssistiveTechnology`: their
  argument is an identifier of `AssistiveTechnologyIdentifier`, which is not declared.

## Public probes left failing

Waiting on types the target does not declare (`UIButton`, `UIAction`, `UIControl.Event`):
`activate_bare_control`, `activate_by_element_flag`, `activate_disabled_button`, `activate_enabled_button`,
`activate_override_in_button_subclass`, `activate_switch`, `hint_defaults_attached_views`,
`hint_defaults_detached_views`.

Their recorded defaults of a label or a switch are those of an accessibility client, against the goldens of
AccessibilityBasics (memo, "Defaults of labels and switches that differ between recordings"). A recording in a fresh
launch that reads them before and after each call would settle it:

| Probe | Records | Oracle | Target |
|---|---|---|---|
| `elements_written_on_view` | `initial` and `written.itemsAreElements`, the label | true | false |
| `hint_and_value_written_on_views` | `labelText` | "Changed" | nil |
| `override_in_label_subclass` | `initial.element`, `.label`, `.traits` | false, "my Total", 65600 | true, "my nil", 65536 |
| `override_in_switch_subclass` | `initial.element`, `.value`, `.traits`, `written.value` | false, "my 1", 9007199254806529, "my 1" | true, "my nil", 65536, "my seven" |

`defaults_bar_button_items` and `defaults_nonview_uikit_objects` (its `barItem.element`, `.label` and `.traits`) record
a bar button item read under an accessibility client: an element titled by the item, with trait `button`. The target,
with no session, gives false, nil and no trait, which `defaults_system_item_labels` records for the same system item
`done`. No probe controls which of the two states it is recorded in or can have a launch of its own, so no recording is
asked that would settle it.
