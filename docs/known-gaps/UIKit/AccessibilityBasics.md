<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/AccessibilityBasics

The area covers the five accessibility properties of a view and `UIAccessibilityTraits`, as
[the memo](../../spec/UIKit/AccessibilityBasics.md) scopes them. The host-window goldens record inactive defaults for standard views and controls; a standalone app reads other values
under the scenario runner (memo, "Under an accessibility client").

## Open

- Why one large title in the first app's recorded tree (`apps/clean-architecture-swiftui/recorded-trees.json`) carries
  traits 65600 and another 65536 (they differ by 64, `staticText`). The target reads 65536 on every title.
- What the fixture leaves open is listed under "Not probed" in the memo: slider rounding, nil and empty text, other
  controls, disabled controls, images and hidden or transformed views.
- No recording holds the title label inside a back button or the status label of a hosted refresh control; the target
  reads them as any other label.
- The first app's `UISlider` at `0/0/0/3/0` (every step) and `1/1/1/0/0/3/0` (flag step) holds no `accessibility`
  entry, unlike the fixture's UIKit slider. The target gives no entry on any slider a SwiftUI `Slider` hosts. Whether
  the hosting, the 10-point width or the transparent wrapper decides it is not recorded.
- The recordings hold one launch each way. Which part of the runner activates the properties is unknown; the target
  activates them for every session.
- The target's title frames differ from the recorded ones in width, as its test fonts and title metrics do. The
  other entries of the fixture have the recorded frames.
- The first app's replay has not been run again since the rule was implemented.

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

## Recorded tree nodes and what stays open

Every entry below is an observed `accessibility` object in `apps/clean-architecture-swiftui/recorded-trees.json`.
Paths are relative to the root `tree` of the named step (`0/1` means `tree.children[0].children[1]`). The frame is in
screen coordinates. The standalone fixture's rule covers the `UILabel` and `UISwitch` rows, apart from the
`staticText` bit of the 65600 title and the segmented control and inline SwiftUI titles named below. The `<private>`
rows stay open: they have no public view type to derive their properties from, and no recording of the fixture holds them.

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

## Element lists

- `accessibilityElements`, `accessibilityElementCount()` and `accessibilityElement(at:)` answer as recorded for a new view. Writing a list, and reading these of a view that lists its own elements, end the process.
  What a hosting view answers is not established; the target answers as for a new view.

## Not declared, outside the area

- The `UIAccessibility` namespace: notifications and their posting (`post(notification:argument:)`, the
  `…DidChangeNotification` names), and the status queries (`isVoiceOverRunning` and the other settings).
- Custom actions and rotors (`accessibilityCustomActions`, `UIAccessibilityCustomAction`, the action methods of
  `UIAccessibilityAction` such as increment, decrement, activate, escape, scroll, zoom).
- Containers: what `accessibilityElements`, `accessibilityElementCount()` and `accessibilityElement(at:)` answer for anything but a new view, their relatives, `accessibilityContainer`,
  `accessibilityContainerType`, `UIAccessibilityElement`, `accessibilityFrameInContainerSpace`, and the
  `accessibilityElements` member of a tree node, which only the segmented control of a SwiftUI `Picker` has on the target.
- The other properties of the informal protocol: `accessibilityHint`, `accessibilityIdentifier`, `accessibilityPath`,
  `accessibilityActivationPoint`, `accessibilityLanguage`, `accessibilityElementsHidden`, `accessibilityViewIsModal`,
  `shouldGroupAccessibilityChildren`, `accessibilityNavigationStyle`, the attributed variants of label, value and hint,
  `accessibilityRespondsToUserInteraction`, `accessibilityUserInputLabels`, `accessibilityTextualContext`, the block-based
  `…Block` properties, and `UIAccessibility.convertToScreenCoordinates(_:in:)`.
- VoiceOver and every other assistive technology's behavior: focus, reading order, announcements, gestures.
- SwiftUI's accessibility modifiers (`accessibilityLabel(_:)`, `accessibilityAddTraits(_:)`, `accessibilityHidden(_:)`
  and the rest), and how a SwiftUI view's accessibility appears on its hosting views.

## Left open by the standalone fixture

`Tests/AccessibilitySessionApp` has no sample for these nodes of
`apps/clean-architecture-swiftui/recorded-trees.json`, so its recordings cannot decide them. The table above holds
the recorded entries.

- The segmented control: the `<private>` nodes under `0/0/0/2/0/4/1` at launch, country, flag, close, search and back,
  and under `1/1/1/0/0/2/0/4/1` at flag, hold the segment titles "de", "ja" and "en" with traits 1, 9 or 64.
- The inline SwiftUI titles: `0/0/0/0/0/1/3/0/0/0/0/0/0` at launch holds "Countries", traits 65536;
  `0/0/0/0/0/1/2/0/0/0/0/0/0` at country, flag, close and `1/1/1/0/0/0/0/1/2/0/0/0/0/0/0` at flag hold "Canada",
  traits 65536.

## Text fields

- A plain `UITextField` has no entry under a session. `Tests/KeyboardSafeAreaApp` records one (nil label, the
  placeholder "Name" as value, traits 262144, 2359296 while focused). Only `UISearchTextField` answers it (memo D3).
- What D3 leaves to the recordings the memo lists under "Not probed".

Open for `UISearchTextField` under an accessibility client, not verified against the oracle. No recording holds
these states, so each needs a new recording of label, value and traits:

- A placeholder other than "Search", with the field empty and with text: label and value. Nashi keeps the label
  "Search".
- No placeholder and no text: label and value. Nashi keeps the label "Search" and reads a nil value.
- A field with text that is not being edited: traits.
- A disabled field: traits.
- Review finding open, not verified against the oracle: `Sources/UIKit/UISearchBar.swift`:113: `UISearchTextField.accessibilityValue` (and the label and traits) under an accessibility client with `isSecureTextEntry` true and non-empty text: Nashi reads the text itself as the value.
