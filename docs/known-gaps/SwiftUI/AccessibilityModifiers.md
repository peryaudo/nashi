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

Public probes that trap:

- `trait_set_mutations`, `trait_remove_absent`, `trait_remove_present` and `trait_remove_several`:
  `AccessibilityTraits.remove(_:)`, which waits for the goldens of the last three (the memo, "Host-window answers").

Under an accessibility client, a view with any of the area's modifiers traps until the oracle's recording of
`Tests/AccessibilityModifiersApp` settles what the tree holds.
