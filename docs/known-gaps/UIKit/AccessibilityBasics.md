<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/AccessibilityBasics

The area covers the five accessibility properties of a view and `UIAccessibilityTraits`, as
[the memo](../../spec/UIKit/AccessibilityBasics.md) scopes them. The host-window goldens record inactive defaults for standard views and controls. The target uses those defaults and
preserves explicit writes.

## Open

- Why the title labels of a navigation bar in the oracle's host app report inactive elements, while the first app's
  recorded tree (`apps/clean-architecture-swiftui/recorded-trees.json`) shows them as active elements with header
  traits. Q9 of the memo names the probes that may separate the causes; until a probe or the documentation states the
  rule, the target does not copy the recorded tree.
- Why one large title in the recorded tree carries traits 65600 and another 65536 (they differ by 64).
- The switch bit 2^53 is `toggleButton` according to `trait_constants`. The condition that activates the switch
  properties in the app tree is unresolved. The host-window `switch_state` records inactive defaults.
- The condition that makes labels derive their text, controls derive their values and traits, and views derive their
  screen frames remains open. The host-window probes record nil strings, zero traits and zero frames, even after
  layout. Explicit element activation without other writes and activation of an accessibility service are untested.

- The first-screen replay after rebasing exits 1 at `tree[0].children[2] UILabel: key "accessibility" is missing`.
  The session serializer reads actual element properties, and the public host-window goldens do not establish
  when those properties become active in a standalone app. The four standalone fixture variants in
  [SessionRequests](../../spec/NashiHost/SessionRequests.md#standalone-accessibility-fixture-for-the-first-screen-finding)
  require app-scenario oracle requests. Record both the direct public element flag, label, value, traits and
  accessibility frame and the snapshot for expanded/inline titles and enabled/disabled, off/on and custom-label
  switches at zero and nonzero window origins. The area-probe flow cannot supply these standalone recordings.

- `UISearchBar.text` reads remain unimplemented. Observe the initial bar and `searchTextField.text` values,
  write text and nil through each in turn, and record both reads after each write. The accessibility probe
  observes only the accessibility properties after a bar text write.

## Probe setup gaps

These probes record inactive defaults on the oracle. Their setup references members outside the accessibility
inventory, so the target cannot compile the setup until the owning areas declare the members.

| Probe | Oracle | Target |
|---|---|---|
| `label_attributed_text` | false, nil strings, zero traits and frame | `UILabel.attributedText` absent |
| `label_disabled` | zero traits in both states | `UILabel.isEnabled` absent |
| `control_state` | false, nil strings, zero traits and frame throughout | `UIControl.isSelected` absent |
| `segmented_selection` | false, nil strings, zero traits and frame before and after selection | `UISegmentedControl.init(items:)` absent |
| `switch_state` | false, nil strings, zero traits and frame both off and on | `UISwitch.setOn(_:animated:)` absent |
| `hosting_navigation_inline` | one inactive title label, nil label and zero traits at layout and next turn | `View.navigationBarTitleDisplayMode(_:)` absent |
| `hosting_navigation_large` | two inactive title labels, nil labels and zero traits at layout and next turn | `View.navigationBarTitleDisplayMode(_:)` absent |

`make conform FILTER=UIKit/AccessibilityBasics` on the Nashi target recorded 52 of 59 public probes passing,
with the seven listed build errors and no traps. Both UIKit navigation probes passed.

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
