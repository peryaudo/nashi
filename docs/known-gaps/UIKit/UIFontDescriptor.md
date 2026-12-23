<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIFontDescriptor

What the area leaves out. The memo is `docs/spec/UIKit/UIFontDescriptor.md`. `api-docs/UIKit.json` holds every member the
pages of `UIFontDescriptor` (https://developer.apple.com/documentation/uikit/uifontdescriptor) and of its nested types
list, read on 2026-12-22.

## Public probes left failing

`make conform FILTER=UIKit/UIFontDescriptor` on the target printed `public 77/80 PASS (3 TRAP)`.

`variant_face_on_name` traps at `UIFontDescriptor.postscriptName`: a face without a family or name ("Bold",
"Regular") names one of the fonts installed on the simulator, and records its traits. The target has none of them.

`variant_symbolic_system_others` traps at `UIFont.init(descriptor:size:)`: it makes system fonts with the condensed,
monospace and vertical traits and records their widths and line heights. The system font of the setting
(`docs/spec/UIKit/UIFontTextStyles.md`, T6) has no such faces. The descriptors' traits and equality that it records
first are also in `variant_symbolic_absent_traits`.

`attribute_cascade_list` traps at `NSString.size(withAttributes:)`: it measures U+0E01, which no font of the target
has, with and without the cascade list and records that the widths are equal. The simulator takes the character from a
font of its own.

## Declared, to stay trapping

- `init(coder:)` and `encode(with:)`: archiving.
- `preferredFontDescriptor(withTextStyle:compatibleWith:)` with traits that are not nil: the target declares no
  initializer of `UITraitCollection`.

## What the target cannot match

- The condensed and vertical variants of the system font, a monospaced one made by a descriptor's trait or design, and
  the faces of the designs `rounded`, `monospaced` and `serif`: the setting of the system font
  (`docs/spec/UIKit/UIFontTextStyles.md`, T6) gives none, and no Apple font can be used. Their names, metrics and
  text widths are not recorded either.
- `fontAttributes` of a system font's descriptor, and its `object(forKey:)` for any key but size, text style and a
  family given to it: the names of a system font are not recorded.
- The trait combinations and descriptors the memo lists under "Choices of Nashi" and "Not probed".
- Review finding open, not verified against the oracle: `docs/known-gaps/UIKit/UIFontDescriptor.md`:36: On a system font's descriptor, addingAttributes(_:) with keys other than size and family (for example traits or featureSettings), withFace(_:) and withMatrix(_:) are not verified against the oracle and reach nashiUnimplemented.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIFontDescriptor.swift`:300: matchingFontDescriptors(withMandatoryKeys:) with a mandatory key other than face that the receiver does not hold (for example name, size or cascadeList on a family descriptor) is not verified against the oracle; Nashi returns the family's faces.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIFontDescriptor.swift`:220: On a system font's descriptor, the symbolicTraits of addingAttributes(_:) with a family, and its equality with withFamily(_:) of the same family, are not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIFontDescriptor.swift`:231: `monospacedSystemFont(ofSize:weight:).fontDescriptor.withDesign(.default)`, then `UIFont(descriptor:size:)`: whether the font stays monospaced.
