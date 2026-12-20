<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/FirstAppInventory

The public compile witnesses have oracle goldens. The Nashi target builds with the
first-app SwiftUI declarations. The area's `make conform FILTER=SwiftUI/FirstAppInventory`
run of the 417 probes including the follow-up inventory witnesses compiled in the Linux
host stage and reported `no such module 'SwiftUI'` for every probe, 0/417 PASS (417 FAIL).
The two additional
body metatype witnesses report the same import failure individually, bringing the
area to 419 probes awaiting target routing. The first 180 are the ownership witnesses.
All probe IDs remain listed below, with original goldens and sources retained and
no skips. The report records Linux compile status independently of oracle ownership evidence.

A direct type-check of the same 417 public sources with the built target's compiler and ProbeKit
flags returned exit 1, with errors in 20 probe files identified in the sections below.
Four additional Binding generic constraint witnesses await their runtime verdict.
This is a compiler diagnostic, independent of the conformance judge.

### Missing target types and macro plugin

- `compile_ownership_member_Image_init_uiImage` waits for UIKit's `UIImage`.
- `compile_ownership_member_StrokeStyle_init_lineWidth` and
  `compile_ownership_member_stroke` wait for CoreGraphics' `CGLineCap` and `CGLineJoin`,
  which are named in the documented initializer signature.
- `compile_ownership_member_modelContainer` waits for SwiftData's `ModelContainer`
  and the module build dependency.
- `compile_ownership_macro_Entry` waits for a host plugin implementing the declared macro.
- `compile_ownership_macro_Preview` and `compile_ownership_member_Preview_fixedLayout`
  were among the macro plugin diagnostics in that type-check. The headless Preview
  plugin now supports both forms in target integration tests; the public witnesses
  still await target routing.

### Remaining inventory coverage and compiler issue

- `compile_conformances_Binding`, `compile_Binding_collection_witnesses`,
  `compile_constraints_Binding_Sequence`, `compile_constraints_Binding_Collection`,
  `compile_constraints_Binding_BidirectionalCollection`, and
  `compile_constraints_Binding_RandomAccessCollection` await the collection
  conformances. The added inventory establishes the associated-type relationships
  and index declarations. However, an optimized target build still aborts in the
  default `Collection.formIndex(after:)` witness with a SIL memory lifetime verifier
  error. The explicit formIndex witness is now in the inventory, with its oracle golden pending. The optimized target build still needs verification.
- `compile_ViewBuilder_buildEither_first`, `compile_ViewBuilder_buildEither_second`,
  `compile_ViewBuilder_conditional_type`, and `compile_ViewBuilder_conditional_constraint`
  need the declaration of `_ConditionalContent`. Its use in the signature and its
  View constraints are established, and the type and conformance entries are now present. The target declaration still needs implementation and verification.
- `compile_ViewModifier_body_never`, `compile_conformances_ModifiedContent`,
  `compile_ownership_member_modifier`, `compile_requirements_EnvironmentalModifier`,
  `compile_requirements_ViewModifier`, `compile_type_ModifiedContent`, and
  `compile_ViewModifier_content_type` need the underlying generic
  `_ViewModifier_Content` type declaration. The oracle now records the alias's
  underlying type name, and the type and conformance entries are now present. The target declaration still needs implementation and verification.

The additional raw-value, identifiable, interpolation and builder expression witnesses
now have corresponding declarations and produced no diagnostic in the direct target
type-check. Their conformance verdict awaits the target-stage judge.

Probe IDs below are relative to this area.

- `compile_ownership_function_withAnimation`
- `compile_ownership_macro_Entry`
- `compile_ownership_macro_Preview`
- `compile_ownership_member_Alignment_bottomTrailing`
- `compile_ownership_member_Alignment_leading`
- `compile_ownership_member_Alignment_trailing`
- `compile_ownership_member_Animation_delay`
- `compile_ownership_member_Animation_easeInOut_duration`
- `compile_ownership_member_Animation_linear_duration`
- `compile_ownership_member_Animation_linear_duration_typed`
- `compile_ownership_member_Button_init_action_label`
- `compile_ownership_member_CircularProgressViewStyle_init`
- `compile_ownership_member_ColorScheme_dark`
- `compile_ownership_member_ColorScheme_light`
- `compile_ownership_member_Color_clear`
- `compile_ownership_member_Color_init`
- `compile_ownership_member_ContentMode_fit`
- `compile_ownership_member_ContentSizeCategory_allCases`
- `compile_ownership_member_Divider_init`
- `compile_ownership_member_Edge_Set_bottom`
- `compile_ownership_member_Edge_Set_leading`
- `compile_ownership_member_Edge_Set_top`
- `compile_ownership_member_EmptyView_init`
- `compile_ownership_member_EnvironmentValues_accessibilityEnabled_set`
- `compile_ownership_member_EnvironmentValues_accessibilityEnabled`
- `compile_ownership_member_EnvironmentValues_colorScheme_set`
- `compile_ownership_member_EnvironmentValues_colorScheme`
- `compile_ownership_member_EnvironmentValues_init`
- `compile_ownership_member_EnvironmentValues_layoutDirection_set`
- `compile_ownership_member_EnvironmentValues_layoutDirection`
- `compile_ownership_member_EnvironmentValues_locale_set`
- `compile_ownership_member_EnvironmentValues_locale`
- `compile_ownership_member_EnvironmentValues_sizeCategory_set`
- `compile_ownership_member_EnvironmentValues_sizeCategory`
- `compile_ownership_member_Font_Weight_light`
- `compile_ownership_member_Font_callout`
- `compile_ownership_member_Font_caption2`
- `compile_ownership_member_Font_caption`
- `compile_ownership_member_Font_footnote`
- `compile_ownership_member_Font_headline`
- `compile_ownership_member_Font_subheadline`
- `compile_ownership_member_Font_title`
- `compile_ownership_member_ForEach_init_identifiable`
- `compile_ownership_member_ForEach_init`
- `compile_ownership_member_GeometryProxy_size`
- `compile_ownership_member_GeometryReader_init_content`
- `compile_ownership_member_GeometryReader_init_content_typed`
- `compile_ownership_member_Group_init`
- `compile_ownership_member_GroupedListStyle_init`
- `compile_ownership_member_HStack_init`
- `compile_ownership_member_HorizontalAlignment_leading`
- `compile_ownership_member_Image_init_uiImage`
- `compile_ownership_member_LayoutDirection_leftToRight`
- `compile_ownership_member_LayoutDirection_rightToLeft`
- `compile_ownership_member_List_init_id`
- `compile_ownership_member_List_init`
- `compile_ownership_member_NavigationLink_init_destination`
- `compile_ownership_member_NavigationLink_init_value`
- `compile_ownership_member_NavigationPath_init`
- `compile_ownership_member_NavigationStack_init_path`
- `compile_ownership_member_NavigationStack_init`
- `compile_ownership_member_Path_addRoundedRect`
- `compile_ownership_member_Path_init_cgPath`
- `compile_ownership_member_Path_init_rect`
- `compile_ownership_member_Path_init`
- `compile_ownership_member_PreviewLayout_fixed`
- `compile_ownership_member_Preview_fixedLayout`
- `compile_ownership_member_ProgressView_init`
- `compile_ownership_member_Rectangle_init`
- `compile_ownership_member_RoundedRectangle_init_cornerRadius`
- `compile_ownership_member_Section_init_header`
- `compile_ownership_member_SegmentedPickerStyle_init`
- `compile_ownership_member_Spacer_init_minLength`
- `compile_ownership_member_Spacer_init`
- `compile_ownership_member_StackNavigationViewStyle_init`
- `compile_ownership_member_State_init_initialValue`
- `compile_ownership_member_StrokeStyle_init_lineWidth`
- `compile_ownership_member_TextAlignment_center`
- `compile_ownership_member_Text_font_title`
- `compile_ownership_member_Text_init`
- `compile_ownership_member_ToolbarItem_init`
- `compile_ownership_member_VStack_init_alignment`
- `compile_ownership_member_VStack_init`
- `compile_ownership_member_WindowGroup_init`
- `compile_ownership_member_ZStack_init`
- `compile_ownership_member_animation`
- `compile_ownership_member_aspectRatio`
- `compile_ownership_member_background`
- `compile_ownership_member_blur`
- `compile_ownership_member_bold`
- `compile_ownership_member_colorScheme`
- `compile_ownership_member_disabled`
- `compile_ownership_member_environment`
- `compile_ownership_member_equatable`
- `compile_ownership_member_fill`
- `compile_ownership_member_flipsForRightToLeftLayoutDirection`
- `compile_ownership_member_fontWeight`
- `compile_ownership_member_font`
- `compile_ownership_member_frame_maxWidth_maxHeight`
- `compile_ownership_member_frame_maxWidth`
- `compile_ownership_member_frame_width_height`
- `compile_ownership_member_hidden`
- `compile_ownership_member_ignoresSafeArea`
- `compile_ownership_member_modelContainer`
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
- `compile_ownership_member_overlay_alignment`
- `compile_ownership_member_overlay`
- `compile_ownership_member_padding_edges`
- `compile_ownership_member_padding_length`
- `compile_ownership_member_padding`
- `compile_ownership_member_preference`
- `compile_ownership_member_refreshable`
- `compile_ownership_member_resizable`
- `compile_ownership_member_searchable`
- `compile_ownership_member_sheet`
- `compile_ownership_member_stroke`
- `compile_ownership_member_toolbar`
- `compile_ownership_type_Animation`
- `compile_ownership_type_App`
- `compile_ownership_type_Binding`
- `compile_ownership_type_Button`
- `compile_ownership_type_CircularProgressViewStyle`
- `compile_ownership_type_ColorScheme`
- `compile_ownership_type_Color`
- `compile_ownership_type_ContentSizeCategory`
- `compile_ownership_type_Divider`
- `compile_ownership_type_EmptyView`
- `compile_ownership_type_EnvironmentKey`
- `compile_ownership_type_EnvironmentValues`
- `compile_ownership_type_Environment`
- `compile_ownership_type_EnvironmentalModifier`
- `compile_ownership_type_ForEach`
- `compile_ownership_type_GeometryReader`
- `compile_ownership_type_Group`
- `compile_ownership_type_GroupedListStyle`
- `compile_ownership_type_HStack`
- `compile_ownership_type_Image`
- `compile_ownership_type_LayoutDirection`
- `compile_ownership_type_List`
- `compile_ownership_type_LocalizedStringKey`
- `compile_ownership_type_NavigationLink`
- `compile_ownership_type_NavigationPath`
- `compile_ownership_type_NavigationStack`
- `compile_ownership_type_Path`
- `compile_ownership_type_PreferenceKey`
- `compile_ownership_type_PreviewProvider`
- `compile_ownership_type_ProgressView`
- `compile_ownership_type_Rectangle`
- `compile_ownership_type_RoundedRectangle`
- `compile_ownership_type_Scene`
- `compile_ownership_type_Section`
- `compile_ownership_type_SegmentedPickerStyle`
- `compile_ownership_type_Shape`
- `compile_ownership_type_Spacer`
- `compile_ownership_type_StackNavigationViewStyle`
- `compile_ownership_type_State`
- `compile_ownership_type_StrokeStyle`
- `compile_ownership_type_Text`
- `compile_ownership_type_ToolbarItem`
- `compile_ownership_type_UIApplicationDelegateAdaptor`
- `compile_ownership_type_UIHostingController`
- `compile_ownership_type_VStack`
- `compile_ownership_type_ViewBuilder`
- `compile_ownership_type_ViewModifier`
- `compile_ownership_type_View`
- `compile_ownership_type_WindowGroup`
- `compile_ownership_type_ZStack`

## Names without a documentation page

The declarations of pages that do exist mention these. They have no page of their own, so they have no
entry and nothing is specified of them.

- `_FormatSpecifiable`: the constraint of the generic
  `LocalizedStringKey.StringInterpolation.appendInterpolation(_:)`, through which the first app interpolates an `Int`.
- `_ConditionalContent`: the result of `ViewBuilder.buildEither(first:)` and `buildEither(second:)`.
- `_PreviewProvider`: the protocol that `PreviewProvider` refines.

## Probes named by the inventory

The inventory has 198 further compile probes. The host-stage judge cannot import SwiftUI,
like the ownership probes above. Oracle request `001797744654796-f1a3c6fb` supplied goldens for 192 of them.
The subsequent oracle commit `2629f8b0e6` supplied goldens for the six repaired probes.

- `compile_Alignment_center`
- `compile_Animation_default`
- `compile_Animation_linear_property`
- `compile_App_main`
- `compile_Binding_constant`
- `compile_Binding_init__get_set`
- `compile_Binding_projectedValue`
- `compile_Binding_subscript_dynamicMember`
- `compile_Binding_wrappedValue`
- `compile_Color_red`
- `compile_ContentBuilder_typealias`
- `compile_EdgeInsets_init`
- `compile_Edge_Set_all`
- `compile_Edge_Set_horizontal`
- `compile_Edge_Set_trailing`
- `compile_EnvironmentValues_subscript`
- `compile_Environment_init`
- `compile_Environment_wrappedValue`
- `compile_FillStyle_init__eoFill_antialiased`
- `compile_HorizontalAlignment_center`
- `compile_LocalizedStringKey_StringInterpolation_appendInterpolation_string`
- `compile_LocalizedStringKey_StringInterpolation_appendInterpolation_value`
- `compile_LocalizedStringKey_StringInterpolation_appendLiteral`
- `compile_LocalizedStringKey_init`
- `compile_LocalizedStringKey_init__stringInterpolation`
- `compile_LocalizedStringKey_init__stringLiteral`
- `compile_NavigationLink_init_value_hashable`
- `compile_NavigationPath_append_codable`
- `compile_NavigationPath_append_hashable`
- `compile_Path_addRect`
- `compile_Path_init_callback`
- `compile_Picker_init_title`
- `compile_Picker_init_titleKey`
- `compile_SafeAreaRegions_all`
- `compile_SceneBuilder_buildBlock`
- `compile_SceneBuilder_buildBlock_pack`
- `compile_SceneBuilder_buildExpression`
- `compile_SearchFieldPlacement_automatic`
- `compile_Slider_init__value_in_step_onEditingChanged`
- `compile_State_init__wrappedValue`
- `compile_State_projectedValue`
- `compile_State_wrappedValue`
- `compile_Text_init_stringProtocol`
- `compile_Toggle_init__isOn_label`
- `compile_ToolbarContentBuilder_buildBlock`
- `compile_ToolbarContentBuilder_buildExpression`
- `compile_ToolbarItemPlacement_automatic`
- `compile_UIApplicationDelegateAdaptor_init`
- `compile_UIApplicationDelegateAdaptor_wrappedValue`
- `compile_UIHostingController_init__coder`
- `compile_UIHostingController_init__rootView`
- `compile_UIHostingController_rootView`
- `compile_VerticalAlignment_center`
- `compile_ViewBuilder_buildBlock_empty`
- `compile_ViewBuilder_buildBlock_pack`
- `compile_ViewBuilder_buildBlock_single`
- `compile_ViewBuilder_buildEither_first`
- `compile_ViewBuilder_buildEither_second`
- `compile_ViewBuilder_buildIf`
- `compile_ViewBuilder_buildLimitedAvailability`
- `compile_ViewModifier_body_never`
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
- `compile_cases_ContentMode`
- `compile_cases_ContentSizeCategory`
- `compile_cases_Image_ResizingMode`
- `compile_cases_RoundedCornerStyle`
- `compile_cases_TextAlignment`
- `compile_conformances_Alignment`
- `compile_conformances_Animation`
- `compile_conformances_AnyView`
- `compile_conformances_Binding`
- `compile_conformances_Button`
- `compile_conformances_CircularProgressViewStyle`
- `compile_conformances_Color`
- `compile_conformances_ColorScheme`
- `compile_conformances_ContentMode`
- `compile_conformances_ContentSizeCategory`
- `compile_conformances_Divider`
- `compile_conformances_Edge`
- `compile_conformances_EdgeInsets`
- `compile_conformances_Edge_Set`
- `compile_conformances_EmptyView`
- `compile_conformances_Environment`
- `compile_conformances_EnvironmentValues`
- `compile_conformances_EquatableView`
- `compile_conformances_FillStyle`
- `compile_conformances_Font`
- `compile_conformances_Font_Weight`
- `compile_conformances_ForEach`
- `compile_conformances_GeometryReader`
- `compile_conformances_Group`
- `compile_conformances_GroupedListStyle`
- `compile_conformances_HStack`
- `compile_conformances_HorizontalAlignment`
- `compile_conformances_Image`
- `compile_conformances_Image_ResizingMode`
- `compile_conformances_LayoutDirection`
- `compile_conformances_List`
- `compile_conformances_LocalizedStringKey`
- `compile_conformances_LocalizedStringKey_StringInterpolation`
- `compile_conformances_ModifiedContent`
- `compile_conformances_NavigationLink`
- `compile_conformances_NavigationPath`
- `compile_conformances_NavigationStack`
- `compile_conformances_Never`
- `compile_conformances_Optional`
- `compile_conformances_Path`
- `compile_conformances_Picker`
- `compile_conformances_Preview`
- `compile_conformances_PreviewLayout`
- `compile_conformances_PreviewTrait`
- `compile_conformances_ProgressView`
- `compile_conformances_Rectangle`
- `compile_conformances_RoundedCornerStyle`
- `compile_conformances_RoundedRectangle`
- `compile_conformances_SafeAreaRegions`
- `compile_conformances_SearchFieldPlacement`
- `compile_conformances_Section`
- `compile_conformances_SegmentedPickerStyle`
- `compile_conformances_Slider`
- `compile_conformances_Spacer`
- `compile_conformances_StackNavigationViewStyle`
- `compile_conformances_State`
- `compile_conformances_StrokeStyle`
- `compile_conformances_Text`
- `compile_conformances_TextAlignment`
- `compile_conformances_Toggle`
- `compile_conformances_ToolbarItem`
- `compile_conformances_TupleView`
- `compile_conformances_UIApplicationDelegateAdaptor`
- `compile_conformances_VStack`
- `compile_conformances_VerticalAlignment`
- `compile_conformances_WindowGroup`
- `compile_conformances_ZStack`
- `compile_requirements_App`
- `compile_requirements_DynamicProperty`
- `compile_requirements_EnvironmentKey`
- `compile_requirements_EnvironmentalModifier`
- `compile_requirements_InsettableShape`
- `compile_requirements_PreferenceKey`
- `compile_requirements_PreviewProvider`
- `compile_requirements_Scene`
- `compile_requirements_Shape`
- `compile_requirements_ToolbarContent`
- `compile_requirements_View`
- `compile_requirements_ViewModifier`
- `compile_type_Alignment`
- `compile_type_Animatable`
- `compile_type_AnyView`
- `compile_type_ContentMode`
- `compile_type_DynamicProperty`
- `compile_type_Edge`
- `compile_type_EdgeInsets`
- `compile_type_Edge_Set`
- `compile_type_EmptyContent`
- `compile_type_EquatableView`
- `compile_type_FillStyle`
- `compile_type_Font`
- `compile_type_Font_Weight`
- `compile_type_GeometryProxy`
- `compile_type_HorizontalAlignment`
- `compile_type_Image_ResizingMode`
- `compile_type_InsettableShape`
- `compile_type_ListStyle`
- `compile_type_LocalizedStringKey_StringInterpolation`
- `compile_type_ModifiedContent`
- `compile_type_NavigationViewStyle`
- `compile_type_Picker`
- `compile_type_PickerStyle`
- `compile_type_Preview`
- `compile_type_PreviewLayout`
- `compile_type_PreviewTrait`
- `compile_type_Preview_ViewTraits`
- `compile_type_ProgressViewStyle`
- `compile_type_RoundedCornerStyle`
- `compile_type_SafeAreaRegions`
- `compile_type_SceneBuilder`
- `compile_type_SearchFieldPlacement`
- `compile_type_ShapeStyle`
- `compile_type_Slider`
- `compile_type_TextAlignment`
- `compile_type_Toggle`
- `compile_type_ToolbarContent`
- `compile_type_ToolbarContentBuilder`
- `compile_type_ToolbarItemPlacement`
- `compile_type_TupleView`
- `compile_type_VerticalAlignment`

## Generic constraint witnesses

The 15 further compile witnesses below have oracle goldens and are affected by the host-stage
import failure, like the preceding probes.
Together with the 180 ownership and 198 original inventory witnesses, they made 393 probes before the follow-up.

- `compile_constraints_Binding_BidirectionalCollection`
- `compile_constraints_Binding_Collection`
- `compile_constraints_Binding_RandomAccessCollection`
- `compile_constraints_Binding_Sendable`
- `compile_constraints_Binding_SendableMetatype`
- `compile_constraints_Binding_Sequence`
- `compile_constraints_Environment_Sendable`
- `compile_constraints_Environment_SendableMetatype`
- `compile_constraints_NavigationStack_View`
- `compile_constraints_Optional_View`
- `compile_constraints_State_Sendable`
- `compile_constraints_State_SendableMetatype`
- `compile_constraints_ToolbarItem_Identifiable`
- `compile_constraints_ToolbarItem_ToolbarContent`
- `compile_constraints_TupleView_View`

## Body metatype witnesses

The public witnesses `compile_EmptyView_Body` and `compile_Never_Body` require
the SwiftUI module on the target runner, like the other inventory compile probes.
Both oracle goldens record `compiles: true`. Each filtered host run reported
0 PASS and 1 FAIL at `import SwiftUI`.

## Follow-up inventory witnesses

- `compile_Binding_collection_generic`
- `compile_Binding_collection_witnesses`
- `compile_Binding_id_witness`
- `compile_Binding_indices_generic`
- `compile_Binding_random_access_witness`
- `compile_ContentSizeCategory_allCases_type`
- `compile_Edge_Set_raw_witness`
- `compile_Edge_raw_witness`
- `compile_ForEach_content_constraint`
- `compile_Group_content_constraint`
- `compile_PreviewProvider_inheritance`
- `compile_PreviewTrait_fixedLayout_constraint`
- `compile_SafeAreaRegions_raw_witness`
- `compile_StringInterpolation_init`
- `compile_StringInterpolation_numeric_constraint`
- `compile_ToolbarItem_id_witness`
- `compile_ViewBuilder_buildBlock_unconstrained`
- `compile_ViewBuilder_buildExpression`
- `compile_ViewBuilder_buildIf_unconstrained`
- `compile_ViewBuilder_conditional_constraint`
- `compile_ViewBuilder_conditional_type`
- `compile_ViewModifier_content_type`
- `compile_cases_Edge`
- `compile_initializer_result_types`
