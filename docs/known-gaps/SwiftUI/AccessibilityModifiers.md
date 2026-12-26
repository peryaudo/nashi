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
- Reading a hint on the target, and an identifier that a modifier writes: `accessibilityHint` of UIKit is
  not declared, and no modifier writes `UIView.accessibilityIdentifier` ([UIKit/AccessibilityBasics](../UIKit/AccessibilityBasics.md)).

Public probes that wait for a type the target does not declare:

- `representable_written_properties`, `representable_trait_bits`, `representable_hidden_and_elements` and
  `representable_string_values`: `UIViewRepresentable`, of SwiftUI. The last also concatenates two `Text` values.
- `identifier_and_hint_read_back`: `UIView.accessibilityHint`, of UIKit.

Under an accessibility client (the memo, "Under an accessibility client" and "Not probed"):

- The hosting view lists elements only when its content has one of the area's modifiers or is texts and symbols alone.
- The cases under "Not probed" in the memo take the nearest rule; `combine` of a `TextField` ends the process.
- A system symbol other than `star` and `chevron.right` has no label on the target, open, not verified against the
  oracle. The recordings show that iOS gives each of those two a label of its own (`Favorite`, `Forward`) and no rule
  that derives one from the name. A recording under a client of each other name apps use would settle it. A public probe
  cannot, though the item's count of probes has places left: a host window has no client. The test app holds all 16 steps
  of the item's goal.
- A symbol's element has the stand-in icon's size, up to 4 points off.
- A navigation container's content has no hosting view of its own, so its elements are listed by the outer view, and
  the navigation bar lists no title.
- A label from a `LocalizedStringKey` with markdown keeps the markup, as `Text` does on the target; the oracle reads it
  without.
- Text frames follow the target's fonts.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/AccessibilityElements.swift`:155: Under an accessibility client, the frame of the element of a `Button` whose label holds a color or shape behind or over its text (`Button {} label: { Text(..).padding().background(..) }`), with and without an accessibility modifier on the button, is open, not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TabViewLayout.swift`:136: Under an accessibility client, what `accessibilityLabel` or `accessibilityValue` written on the content of a `.tabItem` label does to the tab bar item is open, not verified against the oracle; the target ignores it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/AccessibilityElements.swift`:56: Under an accessibility client, whether a `Text` or `Button` under `.opacity(0)` is listed, in content with an accessibility modifier, is open, not verified against the oracle; the target lists it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/SymbolImages.swift`:184: Under an accessibility client, the elements of a Label whose icon is not a system symbol (an image made from a UIImage), alone and in a list row: the target lists the icon as an unlabelled image beside the title.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/AccessibilityElements.swift`:339: Under an accessibility client, the order of elements on one line under a right-to-left layout direction: the target lists them from the right.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/AccessibilityElements.swift`:157: Under an accessibility client, the label of a Button whose label holds a system symbol beside a text (star, chevron.right), and of a Label in a Button with the circle border shape: the target joins the symbol's label into the first and reads only the symbol's label for the second.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/AccessibilityElements.swift`:165: Under an accessibility client, the label of a Toggle whose label holds a system symbol (star, chevron.right) beside a text: the target joins the symbol's label into the toggle's label.
- Seen in `Tests/SwipeApp`: a screen lists no element once every view with an accessibility modifier has left a `Form` by scrolling, and a
  list row that holds a shape, color or scroll view traps under the accessibility client. The app keeps one modified text outside its form
  and its two horizontal scroll views above it.
