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
