<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIFontMetrics: known gaps

- `UIContentSizeCategory`: only the constants and the raw value are declared, under `UIKit/UIContentSizeCategory`.
  `isAccessibilityCategory`, the comparisons and `Comparable`, the converting initializers, the change notification with its
  user info key and `DidChangeMessage` are not transcribed.
- `UITraitCollection`: only `init(preferredContentSizeCategory:)` and `preferredContentSizeCategory` are added. A collection
  made from both a style and a category, and the current collection, are not declared.
- `UIFont.preferredFont(forTextStyle:compatibleWith:)` with a non-nil collection stays with `UIKit/UIFontTextStyles`.
- A change of the size setting while an app runs, and `adjustsFontForContentSizeCategory`, are outside this item.
- Review finding open, not verified against the oracle: `docs/spec/UIKit/UIFontMetrics.md`:116: UIFontMetrics.scaledValue(for:) with NaN or infinite input, scaledFont(for:maximumPointSize:) with a NaN or infinite maximum, and scaledFont(for:) of a base whose scaled size rounds to zero are not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIView.swift`:1075: The preferredContentSizeCategory a UIColor dynamic provider receives when the color is resolved by SwiftUI or through UIColor.cgColor is not verified against the oracle.
