<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/AccessibilityBasics

The area covers the five accessibility properties of a view and `UIAccessibilityTraits`, as
[the memo](../../spec/UIKit/AccessibilityBasics.md) scopes them. No probe of the area has a golden yet; the probes that
still fail after the first review round are listed here with what the oracle records and what the target gives.

## Open

- Why the title labels of a navigation bar in the oracle's host app report inactive elements, while the first app's
  recorded tree (`apps/clean-architecture-swiftui/recorded-trees.json`) shows them as active elements with header
  traits. Q9 of the memo names the probes that may separate the causes; until a probe or the documentation states the
  rule, the target does not copy the recorded tree.
- Why one large title in the recorded tree carries traits 65600 and another 65536 (they differ by 64).
- The meaning of the bit 2^53 in the traits of `UISwitch` in the recorded tree; no documented constant is known to have it
  until the raw values (Q1) are recorded.

## Declared on `UIView` only

- The five properties are `NSObject` members on iOS. Nashi declares them on `UIView` (memo D1), so reading them on an
  object that is not a view (an `NSObject`, a `UIBarButtonItem`, a `UIAccessibilityElement`) does not compile on the target.

## Not declared, outside the area

- The `UIAccessibility` namespace: notifications and their posting (`post(notification:argument:)`, the
  `…DidChangeNotification` names), and the status queries (`isVoiceOverRunning` and the other settings).
- Custom actions and rotors (`accessibilityCustomActions`, `UIAccessibilityCustomAction`, the action methods of
  `UIAccessibilityAction` such as increment, decrement, activate, escape, scroll, zoom).
- Containers: `accessibilityElements`, `accessibilityElementCount()` and its relatives, `accessibilityContainer`,
  `accessibilityContainerType`, `UIAccessibilityElement`, `accessibilityFrameInContainerSpace`, and the
  `accessibilityElements` member of a tree node.
- The other properties of the informal protocol: `accessibilityHint`, `accessibilityIdentifier`, `accessibilityPath`,
  `accessibilityActivationPoint`, `accessibilityLanguage`, `accessibilityElementsHidden`, `accessibilityViewIsModal`,
  `shouldGroupAccessibilityChildren`, `accessibilityNavigationStyle`, the attributed variants of label, value and hint,
  `accessibilityRespondsToUserInteraction`, `accessibilityUserInputLabels`, `accessibilityTextualContext`, the block-based
  `…Block` properties, and `UIAccessibility.convertToScreenCoordinates(_:in:)`.
- VoiceOver and every other assistive technology's behavior: focus, reading order, announcements, gestures.
- SwiftUI's accessibility modifiers (`accessibilityLabel(_:)`, `accessibilityAddTraits(_:)`, `accessibilityHidden(_:)`
  and the rest), and how a SwiftUI view's accessibility appears on its hosting views.
