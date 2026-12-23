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
- The conformances of `UITraitCollection` to `NSCopying`, `NSCoding` and `NSSecureCoding`.
- The `RawRepresentable` conformances of the enumerations declared here. Their raw values are undocumented, so
  `rawValue` and `init(rawValue:)` trap and the enumerations have no raw type yet.
- Symbols introduced after iOS 26.2.

Public probes that wait for these gaps: `compile_undeclared_trait_members` (the undeclared types and members),
`compile_trait_enumeration_SwiftUI_inits` (SwiftUI's types) and `compile_UITraitCollection_coding` (the coding
conformances).

Not specified by this area:

- The system trait types (`UITraitUserInterfaceStyle`, `UITraitPreferredContentSizeCategory` and the rest), which the
  target apps name when they register for trait changes, and `UITraitBridgedEnvironmentKey`.
