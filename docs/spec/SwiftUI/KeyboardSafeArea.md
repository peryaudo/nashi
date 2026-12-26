<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/KeyboardSafeArea

Spec memo for the safe area of hosted SwiftUI content while the software keyboard is up. The safe area without a keyboard and `ignoresSafeArea` are in
[Layout](Layout.md), the keyboard's acquisition by a field in [TextInput](../UIKit/TextInput.md), and the presented search field in [Searchable](Searchable.md).

## Sources

Read 2026-12-22 (`S` stands for `https://developer.apple.com/documentation/swiftui`).

| Tag | Page or observation |
|---|---|
| [safe] | S/view/ignoressafearea(_:edges:) |
| [SAR] | S/safearearegions |
| [bg.style] | S/view/background(_:ignoressafeareaedges:) |
| [tree] | the step `search` of `apps/clean-architecture-swiftui/recorded-trees.json`, against its step `launch` |
| [app] | `Tests/KeyboardSafeAreaApp/recorded-trees.json`: the steps `launch`, `focus` (a text field tapped) and `dismiss` |
| [stack] | `Tests/FieldsInNavigationApp/recorded-trees.json`: fields of a navigation stack, in a `Form` of its root and in a `safeAreaInset` of a pushed page |

## Documented behavior

- D1. SwiftUI sizes and places views so that system content such as the software keyboard does not cover them; `ignoresSafeArea` extends the safe area of a view at
  the given edges and for the given regions, all by default, and proposes the larger size to the view [safe].
- D2. `SafeAreaRegions.keyboard` is the area that matches the current extent of a software keyboard over the content; `container` is the area of the device and of
  containers such as bars [SAR].
- D3. A style as background ignores the safe area at the given edges, all by default; the page names no region [bg.style].

## Observed

- O1. On the 402 by 874 point screen, an overlay aligned to the bottom of the app's root moves up by 301 points while the search field is focused: its bottom goes from
  840 to 539, so the keyboard's safe area takes 335 points from the screen's bottom in place of the container's 34 [tree].

All of O2–O6 are from [app], on the same screen; the pages say nothing of them.

- O2. With the field focused, content ends at 539, and a geometry reader there reports a bottom inset of 335. One that ignores the keyboard ends at 840 with an inset
  of 34; one that ignores the container ends at 539 with 335; one that ignores both ends at 874 with 0. A centred view moves up.
- O3. While the keyboard is up, ignoring the container alone leaves the bottom where it is, also inside a modifier that ignores the keyboard: a flexible view under
  both, in either order, ends at 840, although it ends at 874 without the keyboard. Its top goes to 0.
- O4. A view of fixed height at the bottom of an overlay does not move when it ignores the keyboard, the container or both, with or without the keyboard. A stack with a
  spacer above such a view that ignores the keyboard grows to 840.
- O5. A view that does not reach the safe area's bottom does not grow.
- O6. After the field loses focus every recorded frame and inset is as at launch.

From [stack], with inline titles:

- O7. While a field of a navigation stack has the keyboard, the bar keeps its frame (62 to 116). Geometry readers over the stack and over its `Form` end at 539
  with a bottom inset of 335. On a pushed page a `safeAreaInset` field 40 high goes from 800 to 499, and a reader over the `ScrollView` above it ends at 491, above
  the field and its spacing, with a bottom inset of 383. The `Form`'s own views keep the screen's height, and its scroll indicator ends 3 above the keyboard.

## Target rules

- K1. The keyboard is up while the first responder of the key window takes text input (`UIKeyInput`), however it got the focus: a tap, the search field or
  `becomeFirstResponder()`. It goes when that responder resigns or leaves the window. It takes 335 points from the screen's bottom (O1, O2).
- K2. The safe area's bottom of hosted content is then the keyboard's top where that is higher than the container's (O2).
- K3. `ignoresSafeArea` takes a view that ends at the safe area's bottom to the container's bottom if it names `keyboard` alone, and to the screen's edge if it names
  both. With `container` alone it does not move the bottom under a keyboard (O2, O3).
- K4. A view takes the larger area in the dimensions in which it grows and stays where it is in the others (O4).
- K5. A style as background ignores both regions (D3, read as every region, the default of `ignoresSafeArea`).
- K6. A `GeometryReader` that ends at the keyboard's top reports the keyboard's height as its bottom inset; one that ignores the keyboard reports the container's (O2).
- K7. A list that ends at the keyboard's top extends to the screen's edge with the keyboard's height as its bottom content inset, as the presented search list does (O7).
- K8. A navigation stack's content ends above the keyboard, its bar stays, and its lists extend under the keyboard (O7).

## Not probed

- The keyboard's height on another screen size or orientation, and for other keyboard types, input accessory views and input views.
- The inset a geometry reader reports after ignoring the container inside a modifier that ignores the keyboard, and the alignment of a view that grows by less than
  the area offers.
- A background style under a keyboard: the recorded tree holds no color. A screenshot of a root with a background style while a field is focused would settle it.
- The place of the resting search capsule while another field has the keyboard.
- Sizing a hosting controller (`sizeThatFits`) and a sheet's content while the keyboard is up.
- The animation of the change, and the keyboard's notifications, which the target does not post.

## Unit tests

`BuildTests.test_keyboard_safe_area` in `Tests/NashiBuildTests/test_build.py` mounts readers that ignore each region, focuses a `UITextField` by a tap and the search field,
and dismisses by resigning and by removing the field. It checks K1–K4 and K6 on the target.
