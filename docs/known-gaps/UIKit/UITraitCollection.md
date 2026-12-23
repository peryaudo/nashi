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
- The cases, `init(rawValue:)` and conformances of `UIImage.DynamicRange`, and `UIImage.Configuration.traitCollection`:
  `api-docs` does not list them, and their types are not transcribed whole. The collection holds these traits, and
  no public member names a dynamic range or reads a configuration's traits.
- Symbols introduced after iOS 26.2.

Public probes left failing:

- `compile_undeclared_trait_members` (the undeclared types and members) and
  `compile_trait_enumeration_SwiftUI_inits` (SwiftUI's `UserInterfaceSizeClass`, `ColorSchemeContrast` and
  `LegibilityWeight`).
- `current_outside_callbacks`, `empty_collection_newer_traits`, `mutations_newer_traits`, `single_newer_traits` (the
  cases of `UIImage.DynamicRange`) and `image_configuration_traits` (`UIImage.Configuration.traitCollection`).
- `preferred_font_bold_legibility`, `preferred_font_category_from_merge_and_mutations`,
  `preferred_font_unspecified_category`, `preferred_font_without_category`: they record `fontName`, and the system
  font here has Nashi's name (docs/spec/UIKit/UIFontTextStyles.md, T7). Their point sizes and line heights match.

The seven probes of `UIKit/SystemFontMetrics` build and fail on the measured string sizes of the replacement font.

Not specified by this area:

- The system trait types (`UITraitUserInterfaceStyle`, `UITraitPreferredContentSizeCategory` and the rest), which the
  target apps name when they register for trait changes, and `UITraitBridgedEnvironmentKey`.
