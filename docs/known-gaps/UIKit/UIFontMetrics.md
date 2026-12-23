<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIFontMetrics: known gaps

- `UIContentSizeCategory`: only the constants and the raw value are declared, under `UIKit/UIContentSizeCategory`.
  `isAccessibilityCategory`, the comparisons and `Comparable`, the converting initializers, the change notification with its
  user info key and `DidChangeMessage` are not transcribed.
- `UITraitCollection`: only `init(preferredContentSizeCategory:)` and `preferredContentSizeCategory` are added. A collection
  made from both a style and a category, and the current collection, are not declared.
- `UIFont.preferredFont(forTextStyle:compatibleWith:)` with a non-nil collection stays with `UIKit/UIFontTextStyles`.
- A change of the size setting while an app runs, and `adjustsFontForContentSizeCategory`, are outside this item.
