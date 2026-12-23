<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIFontDescriptor

What the area leaves out. The memo is `docs/spec/UIKit/UIFontDescriptor.md`. `api-docs/UIKit.json` holds every member the
pages of `UIFontDescriptor` (https://developer.apple.com/documentation/uikit/uifontdescriptor) and of its nested types
list, read on 2026-12-22.

## Public probes left failing

`make conform FILTER=UIKit/UIFontDescriptor` on the target printed `public 78/80 PASS (2 TRAP)`.

`variant_face_on_name` traps at `UIFontDescriptor.postscriptName`: a face without a family or name ("Bold",
"Regular") names one of the fonts installed on the simulator, and records its traits. The target has none of them.

`variant_symbolic_system_others` traps at `UIFont.init(descriptor:size:)`: it makes system fonts with the condensed,
monospace and vertical traits and records their widths and line heights. The system font of the setting
(`docs/spec/UIKit/UIFontTextStyles.md`, T6) has no such faces. The trap also hides its records of the descriptors'
traits and equality, which the target gave before the fonts were asked for. `variant_symbolic_absent_traits`
asks those again, with the fonts of the expanded, UI-optimized and class traits.

## Declared, to stay trapping

- `init(coder:)` and `encode(with:)`: archiving.
- `preferredFontDescriptor(withTextStyle:compatibleWith:)` with traits that are not nil: the target declares no
  initializer of `UITraitCollection`.

## What the target cannot match

- The condensed, monospaced and vertical variants of the system font, and the faces of the designs `rounded`,
  `monospaced` and `serif`: the setting of the system font
  (`docs/spec/UIKit/UIFontTextStyles.md`, T6) gives none, and no Apple font can be used. Their names, metrics and
  text widths are not recorded either.
- `fontAttributes` of a system font's descriptor, and its `object(forKey:)` for any key but size, text style and a
  family given to it: the names of a system font are not recorded.
- The trait combinations and descriptors the memo lists under "Choices of Nashi" and "Not probed".
