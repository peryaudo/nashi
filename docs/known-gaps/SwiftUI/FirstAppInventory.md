<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/FirstAppInventory

The target build succeeds. After applying the witness inventory, the public
conformance judge reports 291/421 PASS (130 FAIL), including the new
`compile_View_modifier_unconstrained` witness. All failing probes are
listed below and remain unskipped.
The UIKit `UIImage` signature is now available and its compile probe passes.

## Missing signature dependencies

- `compile_ownership_member_StrokeStyle_init_lineWidth` and
  `compile_ownership_member_stroke` wait for CoreGraphics' `CGLineCap` and
  `CGLineJoin`, both named by the documented initializer signature.
- `compile_ownership_member_modelContainer` now has the documented `View`
  extension in SwiftData, which is built after SwiftUI. The focused judge
  reported 0/1 PASS because the witness's receiver `Text` lacks its `View`
  conformance. It waits for that conformance. The additional public witness
  `compile_View_modelContainer_EmptyView` checks the modifier independently
  and awaits its first oracle and target runs.

The stroke members remain undeclared until their signature dependencies are available.

## Body metatype witnesses

The additional public witnesses `compile_EmptyView_Body` and `compile_Never_Body`
both have oracle goldens recording `compiles: true`. Their earlier individual
host runs each reported 0 PASS and 1 FAIL at `import SwiftUI`. The target
integration test passed with both metatypes. Both witnesses pass in the combined
area's target-stage verdict.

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
  `_ViewModifier_Content<InventoryContentModifier>`; an earlier target run recorded
  `AnyView`. Now the witness fails to compile because `AnyView` lacks `View`.
- `PreviewProvider` omits the `_PreviewProvider` refinement. The oracle
  `compile_PreviewProvider_inheritance` records successful compilation when
  passing a conformer to a generic constraint naming `_PreviewProvider`.
  This probe fails on the target.
- `LocalizedStringKey.StringInterpolation.appendInterpolation(_:)` and
  `appendInterpolation(_:specifier:)` omit the `_FormatSpecifiable` constraint.
  The oracle `compile_StringInterpolation_numeric_constraint` records successful
  compilation for `Int`, `Double` and `Float`; it records no reflected type name.
- `Shape.body` uses a nonisolated opaque view result instead of the undocumented
  `_ShapeView<Self, ForegroundStyle>`. The oracle witness
  `SwiftUI/WitnessInventory/default_shape_type_names` records
  `_ShapeView<Rectangle, ForegroundStyle>`, `_ShapeView<RoundedRectangle, ForegroundStyle>`,
  `_ShapeView<Path, ForegroundStyle>`, and
  `_ShapeView<WitnessInventoryDefaultShape, ForegroundStyle>`. The target uses
  `EmptyView` as the opaque result's underlying type until the shape area implements
  this signature, so that reflected-name probe fails.

The probes and their goldens are retained. The remaining coverage of these
signatures and conformances belongs to the owning areas when they implement them.

## Further inventory coverage

The documented identified toolbar initializer (`ID == String`) is discussed in
the inventory memo's Generic conformances section. The inventory covers the
unidentified initializer and the String-valued ID witness, with no entry for the
identified initializer itself. Further collection witnesses, including the
limited-offset and offset-based index-forming overloads supplied by standard-library defaults,
are outside this declaration item's coverage.

### Conformances without an inventoried witness

The [witness inventory](../../spec/SwiftUI/WitnessInventory.md) records the
explicit protocol members accepted by the oracle. Its [known gaps](WitnessInventory.md)
identify concrete `body` getters removed after compiler rejection. The following
conformances have no concrete witness entry and are left undeclared under this
item's goal:

- `View`: `AnyView`, `Color`, `Divider`, `EquatableView`, `ForEach`,
  `GeometryReader`, `Group`, `HStack`, `Image`, `Optional`, `Section`, `Spacer`,
  `Text`, `TupleView`, `VStack`, and `ZStack`.
- `Scene`: `Group`.
- `ToolbarContent`: `Group` and `ToolbarItem`.

`EmptyView.body` and `Never.body` have entries and remain declared. The
other inventoried explicit witnesses remain declared with trapping bodies.
`List.init(_:id:rowContent:)` requires `ForEach` to conform to `View` and the
two titled `Picker` initializers require `Text` to conform to `View`. Those
initializers cannot be declared with their documented constraints until the
corresponding conformances are available.

The refreshed first-app report counts 247 of 252 SwiftUI reference rows declared
and 152 with passing compile evidence. Its five remaining rows are accounted
for by these gaps. The `.modelContainer(_:)` witness awaits the `Text`
conformance and `StrokeStyle.init(lineWidth:)` awaits the signature dependencies described above.
`List.init(_:id:)` and the partially declared `List.init()` row await the
`ForEach` conformance. `SwiftUI.Picker.init(_:selection:)` awaits the
`Text` conformance.

The following additional probes fail because they require the omitted
conformances directly or use them through generic constraints and dependent
members. In particular, most view modifier, initializer and builder witnesses
use `Text` as a view; `ViewModifier.Content` and the builder's conditional
result require `AnyView` as a view. The toolbar witnesses also use
`ToolbarItem` as `ToolbarContent`. The target-stage judge reports build errors
for these probes except `compile_constraints_TupleView_View`, which records
false in its three conformance checks where the oracle records true.

- `compile_App_main`
- `compile_ContentBuilder_typealias`
- `compile_ForEach_content_constraint`
- `compile_Group_content_constraint`
- `compile_NavigationLink_init_value_hashable`
- `compile_Picker_init_title`
- `compile_Picker_init_titleKey`
- `compile_SceneBuilder_buildBlock`
- `compile_SceneBuilder_buildBlock_pack`
- `compile_SceneBuilder_buildExpression`
- `compile_Toggle_init__isOn_label`
- `compile_ToolbarContentBuilder_buildBlock`
- `compile_ToolbarContentBuilder_buildExpression`
- `compile_ToolbarItem_id_witness`
- `compile_UIHostingController_init__coder`
- `compile_UIHostingController_init__rootView`
- `compile_UIHostingController_rootView`
- `compile_ViewBuilder_buildBlock_pack`
- `compile_ViewBuilder_buildBlock_single`
- `compile_ViewBuilder_buildBlock_unconstrained`
- `compile_ViewBuilder_buildEither_first`
- `compile_ViewBuilder_buildEither_second`
- `compile_ViewBuilder_buildExpression`
- `compile_ViewBuilder_buildIf`
- `compile_ViewBuilder_buildIf_unconstrained`
- `compile_ViewBuilder_buildLimitedAvailability`
- `compile_View_background_content`
- `compile_View_background_style`
- `compile_View_contentShape___eoFill`
- `compile_View_listStyle`
- `compile_View_navigationBarTitle_string`
- `compile_View_navigationTitle_string`
- `compile_View_navigationViewStyle`
- `compile_View_padding_length`
- `compile_View_pickerStyle`
- `compile_View_previewLayout`
- `compile_View_progressViewStyle`
- `compile_WindowGroup_init_content`
- `compile_conformances_AnyView`
- `compile_conformances_Button`
- `compile_conformances_Color`
- `compile_conformances_Divider`
- `compile_conformances_EquatableView`
- `compile_conformances_ForEach`
- `compile_conformances_GeometryReader`
- `compile_conformances_Group`
- `compile_conformances_HStack`
- `compile_conformances_Image`
- `compile_conformances_List`
- `compile_conformances_ModifiedContent`
- `compile_conformances_NavigationLink`
- `compile_conformances_NavigationStack`
- `compile_conformances_Optional`
- `compile_conformances_Picker`
- `compile_conformances_ProgressView`
- `compile_conformances_Section`
- `compile_conformances_Slider`
- `compile_conformances_Spacer`
- `compile_conformances_Text`
- `compile_conformances_Toggle`
- `compile_conformances_ToolbarItem`
- `compile_conformances_TupleView`
- `compile_conformances_VStack`
- `compile_conformances_WindowGroup`
- `compile_conformances_ZStack`
- `compile_constraints_NavigationStack_View`
- `compile_constraints_Optional_View`
- `compile_constraints_ToolbarItem_Identifiable`
- `compile_constraints_ToolbarItem_ToolbarContent`
- `compile_constraints_TupleView_View`
- `compile_initializer_result_types`
- `compile_ownership_macro_Preview`
- `compile_ownership_member_List_init_id`
- `compile_ownership_member_Preview_fixedLayout`
- `compile_ownership_member_animation`
- `compile_ownership_member_aspectRatio`
- `compile_ownership_member_background`
- `compile_ownership_member_blur`
- `compile_ownership_member_colorScheme`
- `compile_ownership_member_disabled`
- `compile_ownership_member_environment`
- `compile_ownership_member_flipsForRightToLeftLayoutDirection`
- `compile_ownership_member_frame_maxWidth`
- `compile_ownership_member_frame_maxWidth_maxHeight`
- `compile_ownership_member_frame_width_height`
- `compile_ownership_member_hidden`
- `compile_ownership_member_ignoresSafeArea`
- `compile_ownership_member_modifier`
- `compile_ownership_member_multilineTextAlignment`
- `compile_ownership_member_navigationBarTitle`
- `compile_ownership_member_navigationDestination`
- `compile_ownership_member_navigationTitle`
- `compile_ownership_member_offset`
- `compile_ownership_member_onAppear`
- `compile_ownership_member_onChange_initial`
- `compile_ownership_member_onChange_of`
- `compile_ownership_member_onDisappear`
- `compile_ownership_member_onPreferenceChange`
- `compile_ownership_member_onReceive`
- `compile_ownership_member_onTapGesture`
- `compile_ownership_member_opacity`
- `compile_ownership_member_overlay`
- `compile_ownership_member_overlay_alignment`
- `compile_ownership_member_padding`
- `compile_ownership_member_padding_edges`
- `compile_ownership_member_padding_length`
- `compile_ownership_member_preference`
- `compile_ownership_member_refreshable`
- `compile_ownership_member_searchable`
- `compile_ownership_member_sheet`
- `compile_ownership_member_toolbar`
- `compile_requirements_App`
- `compile_requirements_EnvironmentalModifier`
- `compile_requirements_PreviewProvider`
- `compile_requirements_Scene`
- `compile_requirements_ToolbarContent`
- `compile_requirements_View`
- `compile_requirements_ViewModifier`
- `compile_type_EquatableView`
- `compile_type_ModifiedContent`
- `compile_type_Picker`
- `compile_type_Slider`
- `compile_type_Toggle`
