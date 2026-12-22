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

## Documented behavior

- D1. SwiftUI sizes and places views so that system content such as the software keyboard does not cover them; `ignoresSafeArea` extends the safe area of a view at
  the given edges and for the given regions, all by default, and proposes the larger size to the view [safe].
- D2. `SafeAreaRegions.keyboard` is the area that matches the current extent of a software keyboard over the content; `container` is the area of the device and of
  containers such as bars [SAR].
- D3. A style as background ignores the safe area at the given edges, all by default; the page names no region [bg.style].

## Observed

- O1. On the 402 by 874 point screen, an overlay aligned to the bottom of the app's root moves up by 301 points while the search field is focused: its bottom goes from
  840 to 539, so the keyboard's safe area takes 335 points from the screen's bottom in place of the container's 34 [tree].

## Target rules

- K1. The keyboard is up while the first responder of the key window takes text input (`UIKeyInput`), however it got the focus: a tap, the search field or
  `becomeFirstResponder()`. It goes when that responder resigns or leaves the window. It takes 335 points from the screen's bottom (O1).
- K2. The safe area's bottom of hosted content is then the keyboard's top where that is higher than the container's.
- K3. `ignoresSafeArea` takes a view that ends at the safe area's bottom past the regions it names: with `keyboard` alone to the container's bottom, with `container`
  alone no further than the keyboard's top, with both to the screen's edge. Regions ignored by an outer modifier stay ignored by an inner one (D1, D2).
- K4. A style as background ignores both regions (D3, read as every region, the default of `ignoresSafeArea`).
- K5. A `GeometryReader` that ends at the keyboard's top reports the keyboard's height as its bottom inset; one that ignores the keyboard reports the container's.
- K6. A list that ends at the keyboard's top extends to the screen's edge with the keyboard's height as its bottom content inset, as the presented search list does.
- K7. A navigation stack's content ends above the keyboard, and its bars and lists extend under it.

K3, K5 and K7 are read from the documentation and from how the container's safe area behaves ([Layout](Layout.md)); only O1 is observed. The scenario
`Tests/KeyboardSafeAreaApp` asks the simulator for them with a text field, markers that ignore each region and geometry readers.

## Not probed

- The keyboard's height on another screen size or orientation, and for other keyboard types, input accessory views and input views.
- A background style under a keyboard: the recorded tree holds no color. A screenshot of a root with a background style while a field is focused would settle it.
- The place of the resting search capsule while another field has the keyboard.
- Sizing a hosting controller (`sizeThatFits`) and a sheet's content while the keyboard is up.
- The animation of the change, and the keyboard's notifications, which the target does not post.

## Unit tests

`BuildTests.test_keyboard_safe_area` in `Tests/NashiBuildTests/test_build.py` mounts readers that ignore each region, focuses a `UITextField` by a tap and the search field,
and dismisses by resigning and by removing the field. It checks K1–K3 and K5 on the target.
