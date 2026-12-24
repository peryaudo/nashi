<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/AccessibilityModifiers

[The memo](../../spec/SwiftUI/AccessibilityModifiers.md) scopes the area. None of the members below is declared on the
target, so code that uses one does not compile. The list is from https://developer.apple.com/documentation/swiftui/view-accessibility.

- The `isEnabled:` forms: `accessibilityIdentifier(_:isEnabled:)`, `accessibilityLabel(_:isEnabled:)`,
  `accessibilityValue(_:isEnabled:)`, `accessibilityHint(_:isEnabled:)`, `accessibilityHidden(_:isEnabled:)`, and
  `accessibilityLabel(content:)`.
- `accessibilityInputLabels`, `accessibilityLabeledPair`, `AccessibilityLabeledPairRole`.
- Actions: `accessibilityAction` in every form, `accessibilityActions`, `accessibilityAdjustableAction`,
  `accessibilityScrollAction`, `accessibilityScrollStatus`, `accessibilityZoomAction`, and their types.
- `accessibilityActivationPoint`, `accessibilityDragPoint`, `accessibilityDropPoint`, `accessibilityDirectTouch`.
- `accessibilityChildren`, `accessibilityRepresentation`, `accessibilityRespondsToUserInteraction`,
  `accessibilityCustomContent`.
- Rotors (`accessibilityRotor`, `accessibilityRotorEntry`), `accessibilityLinkedGroup`, `accessibilitySortPriority`,
  focus (`accessibilityFocused`, `accessibilityDefaultFocus`, `AccessibilityFocusState`).
- `accessibilityIgnoresInvertColors`, `accessibilityTextContentType`, `accessibilityHeading`, the `speech…` modifiers,
  `accessibilityChartDescriptor`, `accessibilityShowsLargeContentViewer`, `accessibilityQuickAction`,
  `assistiveAccessNavigationIcon`.
- The accessibility members of `Text`, `Image` and other views, `AccessibilityTechnologies`, and the accessibility
  values of `EnvironmentValues` other than `accessibilityEnabled`.
- Reading an identifier or a hint on the target: `UIAccessibilityIdentification` and `accessibilityHint` of UIKit are
  not declared ([UIKit/AccessibilityBasics](../UIKit/AccessibilityBasics.md)).

Public probes that wait for a type the target does not declare:

- `representable_written_properties`, `representable_trait_bits`, `representable_hidden_and_elements` and
  `representable_string_values`: `UIViewRepresentable`, of SwiftUI. The last also concatenates two `Text` values.
- `identifier_and_hint_read_back`: `UIAccessibilityIdentification`, of UIKit; it also reads `UIView.accessibilityHint`.

Under an accessibility client (the memo, "Under an accessibility client" and "Not probed"):

- The hosting view lists elements only when its content has one of the area's modifiers.
- No recording answers these yet, and they end the process: a modifier that changes the list (any but
  `accessibilityIdentifier` and `accessibilityHint`) in content with a `NavigationStack`, `NavigationView`,
  `NavigationLink`, `Picker` or `ProgressView`, on a `List`, or in content with a list row of several elements, a
  control, image, shape or section header; a disabled `Text`; a button labelled by an image or by several elements; a
  toggle label of several elements; `combine` of several sliders or of a modal element; several modal elements; a
  modifier on a color or shape beside other content; `accessibilityElement(children:)` on a `Group`
  or on nothing; and `accessibilityHidden(false)` around a hidden view.
- A label from a `LocalizedStringKey` with markdown keeps the markup, as `Text` does on the target; the oracle reads it
  without.
- Text frames follow the target's fonts.
