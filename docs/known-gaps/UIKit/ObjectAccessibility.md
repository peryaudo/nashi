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
- Under a session `index(ofAccessibilityElement:)` of a view with a list that is not empty ends the process: no
  recording holds the index there.
- An array given no list reads its own objects, as the golden records. An earlier oracle run of the same probe read
  no list (memo, U20).
- The session's tree of a view that was given a list ends the process. So do the count, element and index of a view
  that lists elements of its own.
- `post(notification:argument:)` ends the process for `pauseAssistiveTechnology` and `resumeAssistiveTechnology`: their
  argument is an identifier of `AssistiveTechnologyIdentifier`, which is not declared.

## Public probes left failing

- `activate_by_element_flag`, `hint_defaults_attached_views`, `hint_defaults_detached_views` need `UIButton`.
- `activate_bare_control` and `activate_switch` need `UIAction`, `UIControl.Event` and `UIControl.addAction(_:for:)`
  to observe whether activation dispatches control events.
- `activate_disabled_button`, `activate_enabled_button` and `activate_override_in_button_subclass` need `UIButton`
  and the same control event APIs.

- Review finding open, not verified against the oracle: `docs/spec/UIKit/ObjectAccessibility.md`:152: Under an accessibility client, what a UIBarButtonItem reads by default (element flag, label, value, traits), and what accessibilityElementCount() and accessibilityElement(at:) of a UIView given a list answer, including after the list is set to nil: no current recording holds these, though the target computes them from earlier ones.
