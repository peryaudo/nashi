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
  switches at zero and nonzero window origins. Also include ordinary nonempty and empty labels and a plain
  view, using the comparison specified in the area's [standalone activation observations](../../spec/UIKit/AccessibilityBasics.md#standalone-activation-observations-still-needed).
  The area-probe flow cannot supply these standalone recordings.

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

## Recorded tree nodes with unresolved activation

Every entry below is an observed `accessibility` object in `apps/clean-architecture-swiftui/recorded-trees.json`.
Paths are relative to the root `tree` of the named step (`0/1` means `tree.children[0].children[1]`).
The public host-window goldens do not establish the conditions for these entries. Private-class entries
also lack a public view type from which to derive their properties. The frame is in screen coordinates.

| Step | Child-index path | Class | Label | Value | Traits | Frame |
|---|---|---|---|---|---:|---|
| launch | `0/0/0/0/0/0/0/0/0/0/5/0` | `UILabel` | `"Countries"` | `null` | 65536 | `[16,119.666667,155.333333,40.666667]` |
| launch | `0/0/0/0/0/1/3/0/0/0/0/0/0` | `UILabel` | `"Countries"` | `null` | 65536 | `[162,88.666667,77.666667,20.666667]` |
| launch | `0/0/0/0/0/2/0/0/0/0/0/0/0/0/0/2` | `<private>` | `"Search"` | `null` | 64 | `[74.333333,812,53.333333,20.333333]` |
| launch | `0/0/0/0/0/2/0/0/0/0/0/0/0/0/0` | `<private>` | `"Search"` | `"Search"` | 263168 | `[33,803,336,38]` |
| launch, country, flag, close | `0/0/0/1/0` | `UISwitch` | `null` | `"0"` | 9007199254740993 | `[345.666667,727.666667,63,28]` |
| launch, country, flag, close | `0/0/0/2/0/4/1/0/0` | `<private>` | `"de"` | `null` | 64 | `[376,768.666667,3,15.666667]` |
| launch, country, flag, close | `0/0/0/2/0/4/1/0` | `<private>` | `"de"` | `""` | 1 | `[376,760.333333,3,32]` |
| launch, country, flag, close | `0/0/0/2/0/4/1/1/0` | `<private>` | `"ja"` | `null` | 64 | `[379,768.666667,3,15.666667]` |
| launch, country, flag, close | `0/0/0/2/0/4/1/1` | `<private>` | `"ja"` | `""` | 1 | `[379,760.333333,3,32]` |
| launch, country, flag, close | `0/0/0/2/0/4/1/2/0` | `<private>` | `"en"` | `null` | 64 | `[382,768.666667,4,15.666667]` |
| launch, country, flag, close | `0/0/0/2/0/4/1/2` | `<private>` | `"en"` | `""` | 9 | `[382,760.333333,4,32]` |
| launch, country, flag, close | `0/0/0/4/0` | `UISwitch` | `null` | `"0"` | 9007199254740993 | `[345.666667,837.333333,63,28]` |
| launch, country, flag, close | `0/0/0/5/0` | `UISwitch` | `null` | `"0"` | 9007199254740993 | `[345.666667,873.333333,63,28]` |
| search | `0/0/0/0/0/2/0/0/0/0/0/0/0/0/0/3` | `<private>` | `"Clear text"` | `null` | 1 | `[290.666667,493.666667,19.666667,19]` |
| search, back | `0/0/0/0/0/2/0/0/0/0/0/0/0/0/0` | `<private>` | `"Search"` | `"Canada"` | 2360320 | `[17,484,308,38]` |
| search, back | `0/0/0/0/0/2/0/0/0/0/0/1/0/0/0/0/0` | `<private>` | `"Close"` | `null` | 257 | `[348,492.666667,36,21.333333]` |
| search, back | `0/0/0/0/0/2/0/0/0/0/0/1/0/0/0/0` | `<private>` | `"close"` | `null` | 1 | `[347,484,38,38]` |
| search, back | `0/0/0/1/0` | `UISwitch` | `null` | `"0"` | 9007199254740993 | `[345.666667,426.666667,63,28]` |
| search, back | `0/0/0/2/0/4/1/0/0` | `<private>` | `"de"` | `null` | 64 | `[376,467.666667,3,15.666667]` |
| search, back | `0/0/0/2/0/4/1/0` | `<private>` | `"de"` | `""` | 1 | `[376,459.333333,3,32]` |
| search, back | `0/0/0/2/0/4/1/1/0` | `<private>` | `"ja"` | `null` | 64 | `[379,467.666667,3,15.666667]` |
| search, back | `0/0/0/2/0/4/1/1` | `<private>` | `"ja"` | `""` | 1 | `[379,459.333333,3,32]` |
| search, back | `0/0/0/2/0/4/1/2/0` | `<private>` | `"en"` | `null` | 64 | `[382,467.666667,4,15.666667]` |
| search, back | `0/0/0/2/0/4/1/2` | `<private>` | `"en"` | `""` | 9 | `[382,459.333333,4,32]` |
| search, back | `0/0/0/4/0` | `UISwitch` | `null` | `"0"` | 9007199254740993 | `[345.666667,536.333333,63,28]` |
| search, back | `0/0/0/5/0` | `UISwitch` | `null` | `"0"` | 9007199254740993 | `[345.666667,572.333333,63,28]` |
| country, flag, close | `0/0/0/0/0/0/0/0/0/0/19/0` | `UILabel` | `"Canada"` | `null` | 65600 | `[16,119.666667,122.333333,40.666667]` |
| country, flag, close | `0/0/0/0/0/1/2/0/0/0/0/0/0` | `UILabel` | `"Canada"` | `null` | 65536 | `[170.666667,88.666667,60.666667,20.666667]` |
| country, flag, close | `0/0/0/0/0/1/2/0/2/0/0/0/0/0/0/0/0/0/0/1` | `<private>` | `"Back"` | `null` | 257 | `[16,72.666667,44,23]` |
| country, flag, close | `0/0/0/0/0/1/2/0/2/0/0/0/0/0/0/0/0/0/0` | `<private>` | `""` | `null` | 134217728 | `[16,62,44,44]` |
| flag | `1/1/1/0/0/0/0/1/1/0/0` | `UILabel` | `"Canada"` | `null` | 65536 | `[16,135.666667,122.333333,40.666667]` |
| flag | `1/1/1/0/0/0/0/1/2/0/0/0/0/0/0` | `UILabel` | `"Canada"` | `null` | 65536 | `[170.666667,104.666667,60.666667,20.666667]` |
| flag | `1/1/1/0/0/1/0` | `UISwitch` | `null` | `"0"` | 9007199254740993 | `[345.666667,727.666667,63,28]` |
| flag | `1/1/1/0/0/2/0/4/1/0/0` | `<private>` | `"de"` | `null` | 64 | `[376,768.666667,3,15.666667]` |
| flag | `1/1/1/0/0/2/0/4/1/0` | `<private>` | `"de"` | `""` | 1 | `[376,760.333333,3,32]` |
| flag | `1/1/1/0/0/2/0/4/1/1/0` | `<private>` | `"ja"` | `null` | 64 | `[379,768.666667,3,15.666667]` |
| flag | `1/1/1/0/0/2/0/4/1/1` | `<private>` | `"ja"` | `""` | 1 | `[379,760.333333,3,32]` |
| flag | `1/1/1/0/0/2/0/4/1/2/0` | `<private>` | `"en"` | `null` | 64 | `[382,768.666667,4,15.666667]` |
| flag | `1/1/1/0/0/2/0/4/1/2` | `<private>` | `"en"` | `""` | 9 | `[382,760.333333,4,32]` |
| flag | `1/1/1/0/0/4/0` | `UISwitch` | `null` | `"0"` | 9007199254740993 | `[345.666667,837.333333,63,28]` |
| flag | `1/1/1/0/0/5/0` | `UISwitch` | `null` | `"1"` | 9007199254740993 | `[345.666667,873.333333,63,28]` |
| back | `0/0/0/0/0/2/0/0/0/0/0/0/0/0/0/0` | `<private>` | `"Clear text"` | `null` | 1 | `[290.666667,493.666667,19.666667,19]` |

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

## Own-source standalone fixture

`Tests/AccessibilitySessionApp` contains the Xcode project and source for the
flow's separate scenario and launch-log recordings. The direct reads and settled tree entries are still
unobserved. Target replay also requires the segmented control initializer and
SwiftUI title display mode listed in the setup gaps above.
`nashi build Tests/AccessibilitySessionApp/src` accepted the Xcode project
and exited 3 on those two missing members. Neither appears in the target
API inventories. Project-path `nashi run` also requires a Swift package
manifest, which the worker hook refused to add. The latest
`make conform FILTER=UIKit/AccessibilityBasics` reports 52 of 59 passing and
the same seven setup build errors. None of those seven is in the passing list.
