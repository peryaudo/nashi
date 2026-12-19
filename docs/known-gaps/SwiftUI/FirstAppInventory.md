<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/FirstAppInventory

The public compile witnesses have successful oracle goldens. The Linux target lacks this
module in the filtered probe build, so these 92 probes wait for
harness/first-app-modules and SwiftUI/FirstAppDeclarations.
They remain public, with their original goldens, and are not skipped. The report records
their Linux compile status independently of oracle ownership evidence.

Probe IDs below are relative to this area.

- `compile_ownership_member_Button_init_action_label`
- `compile_ownership_member_Color_clear`
- `compile_ownership_member_Color_init`
- `compile_ownership_member_EmptyView_init`
- `compile_ownership_member_EnvironmentValues_init`
- `compile_ownership_member_ForEach_init`
- `compile_ownership_member_ForEach_init_identifiable`
- `compile_ownership_member_GeometryReader_init_content`
- `compile_ownership_member_Group_init`
- `compile_ownership_member_HStack_init`
- `compile_ownership_member_Image_init_uiImage`
- `compile_ownership_member_List_init`
- `compile_ownership_member_List_init_id`
- `compile_ownership_member_NavigationLink_init_destination`
- `compile_ownership_member_NavigationLink_init_value`
- `compile_ownership_member_NavigationPath_init`
- `compile_ownership_member_NavigationStack_init`
- `compile_ownership_member_NavigationStack_init_path`
- `compile_ownership_member_ProgressView_init`
- `compile_ownership_member_Rectangle_init`
- `compile_ownership_member_Section_init_header`
- `compile_ownership_member_Spacer_init`
- `compile_ownership_member_Spacer_init_minLength`
- `compile_ownership_member_Text_init`
- `compile_ownership_member_ToolbarItem_init`
- `compile_ownership_member_VStack_init`
- `compile_ownership_member_VStack_init_alignment`
- `compile_ownership_member_WindowGroup_init`
- `compile_ownership_member_aspectRatio`
- `compile_ownership_member_background`
- `compile_ownership_member_blur`
- `compile_ownership_member_bold`
- `compile_ownership_member_environment`
- `compile_ownership_member_equatable`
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
- `compile_ownership_member_onAppear`
- `compile_ownership_member_onChange_initial`
- `compile_ownership_member_onChange_of`
- `compile_ownership_member_onReceive`
- `compile_ownership_member_onTapGesture`
- `compile_ownership_member_padding`
- `compile_ownership_member_padding_edges`
- `compile_ownership_member_padding_length`
- `compile_ownership_member_refreshable`
- `compile_ownership_member_resizable`
- `compile_ownership_member_searchable`
- `compile_ownership_member_sheet`
- `compile_ownership_member_toolbar`
- `compile_ownership_type_App`
- `compile_ownership_type_Binding`
- `compile_ownership_type_Button`
- `compile_ownership_type_Color`
- `compile_ownership_type_EmptyView`
- `compile_ownership_type_Environment`
- `compile_ownership_type_EnvironmentKey`
- `compile_ownership_type_EnvironmentValues`
- `compile_ownership_type_EnvironmentalModifier`
- `compile_ownership_type_ForEach`
- `compile_ownership_type_GeometryReader`
- `compile_ownership_type_Group`
- `compile_ownership_type_HStack`
- `compile_ownership_type_Image`
- `compile_ownership_type_List`
- `compile_ownership_type_LocalizedStringKey`
- `compile_ownership_type_NavigationLink`
- `compile_ownership_type_NavigationPath`
- `compile_ownership_type_NavigationStack`
- `compile_ownership_type_PreferenceKey`
- `compile_ownership_type_ProgressView`
- `compile_ownership_type_Rectangle`
- `compile_ownership_type_Scene`
- `compile_ownership_type_Section`
- `compile_ownership_type_Spacer`
- `compile_ownership_type_State`
- `compile_ownership_type_Text`
- `compile_ownership_type_ToolbarItem`
- `compile_ownership_type_UIApplicationDelegateAdaptor`
- `compile_ownership_type_UIHostingController`
- `compile_ownership_type_VStack`
- `compile_ownership_type_View`
- `compile_ownership_type_ViewBuilder`
- `compile_ownership_type_ViewModifier`
- `compile_ownership_type_WindowGroup`
