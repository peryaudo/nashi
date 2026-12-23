<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UITraitCollection

Listed in `api-docs/UIKit.json` and not declared:

- The overloads of `init(_:value:)`, `replacing(_:value:)` and both subscripts constrained to
  `_UICustomRawRepresentableTraitDefinition`: that protocol has no documentation page (R6).
- `splitViewControllerLayoutEnvironment` and `tabAccessoryEnvironment` (and `init(tabAccessoryEnvironment:)`), on
  `UITraitCollection` and `UIMutableTraits`: their types belong to classes that are not declared.
- `UIMutableTraits.headroomUsageLimit`: its type is named through `UITraitHDRHeadroomUsageLimit`, which is not
  declared.
- The initializers of the enumerations that take SwiftUI values (`init(_:)` of `UIUserInterfaceStyle`,
  `UIUserInterfaceSizeClass`, `UITraitEnvironmentLayoutDirection`, `UIAccessibilityContrast`, `UILegibilityWeight`):
  their parameter types are SwiftUI's.
- `UIImage.Configuration`: `init(locale:)`, `locale`, `applying(_:)`, `withTraitCollection(_:)`, `withLocale(_:)`,
  `init(coder:)` and `encode(with:)` trap; no probe records what they give.
- Symbols introduced after iOS 26.2.

Public probes left failing:

- `compile_undeclared_trait_members` (the undeclared types and members) and
  `compile_trait_enumeration_SwiftUI_inits` (SwiftUI's `UserInterfaceSizeClass`, `ColorSchemeContrast` and
  `LegibilityWeight`).

The seven probes of `UIKit/SystemFontMetrics` build and fail on the measured string sizes of the replacement font.

Not specified by this area:

- The system trait types (`UITraitUserInterfaceStyle`, `UITraitPreferredContentSizeCategory` and the rest), which the
  target apps name when they register for trait changes, and `UITraitBridgedEnvironmentKey`.
- Review finding open, not verified against the oracle: `Sources/UIKit/UITraitCollection.swift`:172: `UITraitCollection.current` is not set to a view's traits during its drawing and layout callbacks (`draw(_:)`, `layoutSubviews()`), so in a view whose style differs from the device's it reads the device's traits.
- Review finding open, not verified against the oracle: `Sources/UIKit/UITraitCollection.swift`:155: `UITraitCollection.description` for a `userInterfaceStyle` other than `.dark`, including `.light` and raw values outside the cases, is unverified.
- Review finding open, not verified against the oracle: `Sources/UIKit/UITraitValues.swift`:230: `changedTraits(from:)` between collections that differ in `hdrHeadroomUsageLimit`: the trait's place in the list and its `name` and `identifier` are unverified.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIFont.swift`:152: `UIFont.preferredFont(forTextStyle:compatibleWith:)` with `.extraLargeTitle` or `.extraLargeTitle2` and a content size category other than `.large` traps; the sizes are unverified.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIFont.swift`:208: For a font from `preferredFont(forTextStyle:compatibleWith:)` with `legibilityWeight: .bold`, the weight of characters drawn by fallback fonts is unverified (the target draws them regular).
