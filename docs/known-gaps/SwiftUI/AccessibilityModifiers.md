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
- The cases under "Not probed" in the memo end the process: among them a disabled `Picker` in content with a modifier
  that changes the list and no modal element, and a modifier on a `List`, `NavigationStack` or `NavigationView`, or on a
  `ForEach`, `Section` or `Group` of a list's rows.
- A navigation container's content has no hosting view of its own, so its elements are listed by the outer view, and
  the navigation bar lists no title.
- A list row holding a toggle is taller than on the oracle and a slider sits lower in its row, so the elements from
  there on lie lower.
- A label from a `LocalizedStringKey` with markdown keeps the markup, as `Text` does on the target; the oracle reads it
  without.
- Text frames follow the target's fonts.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/AccessibilityElements.swift`:152: Under an accessibility client, the frame of the element of a `Button` whose label holds a color or shape behind or over its text (`Button {} label: { Text(..).padding().background(..) }`), with and without an accessibility modifier on the button, is open, not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TabViewLayout.swift`:136: Under an accessibility client, what `accessibilityLabel` or `accessibilityValue` written on the content of a `.tabItem` label does to the tab bar item is open, not verified against the oracle; the target ignores it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/AccessibilityElements.swift`:61: Under an accessibility client, whether a `Text` or `Button` under `.opacity(0)` is listed, in content with an accessibility modifier, is open, not verified against the oracle; the target lists it.
