<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/FirstAppInventory

The target build succeeds. The public conformance judge reports 411/418 PASS
(7 FAIL). All seven failing probes are listed below and remain unskipped.
The UIKit `UIImage` signature is now available and its compile probe passes.

## Missing signature dependencies

- `compile_ownership_member_StrokeStyle_init_lineWidth` and
  `compile_ownership_member_stroke` wait for CoreGraphics' `CGLineCap` and
  `CGLineJoin`, both named by the documented initializer signature.
- `compile_ownership_member_modelContainer` waits for the SwiftUI build dependency
  on SwiftData. The target builds SwiftData after SwiftUI.

The dependent SwiftUI members remain undeclared until those dependencies are available.

## Body metatype witnesses

The additional public witnesses `compile_EmptyView_Body` and `compile_Never_Body`
both have oracle goldens recording `compiles: true`. Their earlier individual
host runs each reported 0 PASS and 1 FAIL at `import SwiftUI`. The target
integration test passed with both metatypes. The combined area's target-stage
verdict including these two witnesses remains to be verified.
## Undocumented signature types

The [signature types memo](../../spec/SwiftUI/SignatureTypesInventory.md) records
that four names have no documentation page of their own. The declaration goal
permits these signature differences:

- `ViewBuilder.buildEither(first:)` and `buildEither(second:)` return `AnyView`
  and each has the single generic parameter for its input branch. The oracle
  compile witnesses name `_ConditionalContent<A, B>` and record successful
  compilation for `compile_ViewBuilder_conditional_type` and
  `compile_ViewBuilder_conditional_constraint`. These probes fail on the target.
- `ViewModifier.Content` aliases `AnyView`. The oracle golden for
  `compile_ViewModifier_content_type` records
  `_ViewModifier_Content<InventoryContentModifier>`; the target records `AnyView`.
- `PreviewProvider` omits the `_PreviewProvider` refinement. The oracle
  `compile_PreviewProvider_inheritance` records successful compilation when
  passing a conformer to a generic constraint naming `_PreviewProvider`.
  This probe fails on the target.
- `LocalizedStringKey.StringInterpolation.appendInterpolation(_:)` and
  `appendInterpolation(_:specifier:)` omit the `_FormatSpecifiable` constraint.
  The oracle `compile_StringInterpolation_numeric_constraint` records successful
  compilation for `Int`, `Double` and `Float`; it records no reflected type name.

The probes and their goldens are retained. The remaining coverage of these
signatures and conformances belongs to the owning areas when they implement them.

## Further inventory coverage

The documented identified toolbar initializer (`ID == String`) is discussed in
the inventory memo's Generic conformances section. The inventory covers the
unidentified initializer and the String-valued ID witness, with no entry for the
identified initializer itself. Further collection witnesses, including the
limited-offset and offset-based index-forming overloads supplied by standard-library defaults,
are outside this declaration item's coverage.
