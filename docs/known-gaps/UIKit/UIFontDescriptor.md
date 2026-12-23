<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIFontDescriptor

What the area leaves out. The memo is `docs/spec/UIKit/UIFontDescriptor.md`. `api-docs/UIKit.json` holds every member the
pages of `UIFontDescriptor` (https://developer.apple.com/documentation/uikit/uifontdescriptor) and of its nested types
list, read on 2026-12-22.

## Declared, to stay trapping

- `init(coder:)` and `encode(with:)`: archiving.
- `preferredFontDescriptor(withTextStyle:compatibleWith:)` with traits that are not nil: the target declares no
  initializer of `UITraitCollection`.

## What the target cannot match

- The faces of the designs `rounded`, `monospaced` and `serif`: the setting of the system font
  (`docs/spec/UIKit/UIFontTextStyles.md`, T6) gives none, and no Apple font can be used. Their names, metrics and
  text widths are not recorded either.
