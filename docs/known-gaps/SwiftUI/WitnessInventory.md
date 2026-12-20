<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/WitnessInventory

## Witnesses without an entry

None for lack of a listed conformance: the pages of all the conforming types were read on 2026-12-19
and list each conformance the 67 names need. They are tabled in
[the memo](../../spec/SwiftUI/WitnessInventory.md).

The first oracle run (001797751549355-6005ab82) rejected direct access to `body` on
`AnyView`, `Divider`, `EmptyView`, `EquatableView`, `GeometryReader`, `HStack`, `Image`,
`Section`, `Spacer`, `Text`, `ToolbarItem`, `TupleView`, `VStack` and `ZStack` with
"value of type ... has no member 'body'". Their type pages list the conformances but no
member pages. The corresponding inventory entries were removed. Repaired compile probes
check access through the documented protocol requirement, which does not establish a public
concrete witness.

The second oracle run (001797751819213-11896152) rejected `ForEach.body`, `Optional.body`
and all three conditional `Group.body` entries. The first run found ambiguous `Body` names;
the second found no exact match for the getter under the documented View, Scene or ToolbarContent
constraints. Its candidates belonged to other conditional conformances. Those five entries were
removed as well. The repaired probes test access through the respective documented protocol
requirements. Neither oracle run established an accessible concrete witness for those constraints,
and the isolation of the concrete getter cannot be established by direct access.

`Color.body` likewise has no member page. The direct access resolved to the ShapeStyle
default with result `_ShapeView<Rectangle, Color>`, while the compiler reported `Color.Body`
as `Never`. The entry was removed because that default is not the View witness.

For `Button`, `NavigationLink`, `NavigationStack`, `Picker`, `ProgressView`, `Slider`,
`Toggle` and `WindowGroup`, the isolation attempts produced main-actor warnings. The
compiler also rejected the opaque-result conversions in these attempts. The probes now
discard the getter result inside an unevaluated reference, leaving the isolation question
to the next oracle compilation.

## A result type without a documentation page

`Shape.body` has a page (https://developer.apple.com/documentation/swiftui/view/body-44706), which gives
its result as `_ShapeView<Self, ForegroundStyle>`. `_ShapeView` has no page: 404, and no node in the
SwiftUI navigation index. Its kind, constraints, members and conformances are not documented, and it has no entry.
The entry of `Shape.body` quotes the signature of the page; its compile probe names the
result as `S.Body`. A declaration on the target that uses a documented type in its place differs from the entry.

## Known only as the requirement's declaration

For the entries whose `note` says that the member has no page of its own, the isolation of the member, the
type behind `Body` and `InsetShape`, and whether the type declares the member or takes a default
implementation are not documented. The memo's U1 to U4 state what probes can settle.

## Linux results

The target-stage public judge reports 50/137 PASS (87 FAIL). The three direct shape
body compile witnesses pass with concrete `EmptyView` results. The two inset
metatype witnesses pass with opaque `InsettableShape` results. The compiler
had previously crashed when the three direct shape body getters used opaque
results.

`default_shape_type_names` fails because the target uses `EmptyView` for the
shape bodies in place of the undocumented `_ShapeView` result, as described in
[FirstAppInventory](FirstAppInventory.md).

The following 86 probes fail to compile because the target omits the conformances
whose concrete `body` witness entries were removed. They require those conformances
directly, specialize another declared type with `Text` as a view, or use the
`AnyView` modifier content alias as a view. They remain public and unskipped.

- `body_kind_AnyView`
- `body_kind_Button`
- `body_kind_Color`
- `body_kind_Divider`
- `body_kind_EquatableView`
- `body_kind_ForEach`
- `body_kind_GeometryReader`
- `body_kind_Group_Scene`
- `body_kind_Group_ToolbarContent`
- `body_kind_Group_View`
- `body_kind_HStack`
- `body_kind_Image`
- `body_kind_List`
- `body_kind_ModifiedContent`
- `body_kind_NavigationLink`
- `body_kind_NavigationStack`
- `body_kind_Optional`
- `body_kind_Picker`
- `body_kind_ProgressView`
- `body_kind_Section`
- `body_kind_Slider`
- `body_kind_Spacer`
- `body_kind_Text`
- `body_kind_Toggle`
- `body_kind_ToolbarItem`
- `body_kind_TupleView`
- `body_kind_VStack`
- `body_kind_WindowGroup`
- `body_kind_ZStack`
- `compile_AnyView_body`
- `compile_Button_body`
- `compile_Color_body`
- `compile_Divider_body`
- `compile_EquatableView_body`
- `compile_ForEach_body`
- `compile_GeometryReader_body`
- `compile_Group_body_Scene`
- `compile_Group_body_ToolbarContent`
- `compile_Group_body_View`
- `compile_HStack_body`
- `compile_Image_body`
- `compile_List_body`
- `compile_ModifiedContent_body`
- `compile_NavigationLink_body`
- `compile_NavigationStack_body`
- `compile_Optional_body`
- `compile_Picker_body`
- `compile_ProgressView_body`
- `compile_Section_body`
- `compile_Slider_body`
- `compile_Spacer_body`
- `compile_Text_body`
- `compile_Toggle_body`
- `compile_ToolbarItem_body`
- `compile_TupleView_body`
- `compile_VStack_body`
- `compile_WindowGroup_body`
- `compile_ZStack_body`
- `compile_nonisolated_AnyView`
- `compile_nonisolated_Button`
- `compile_nonisolated_Color`
- `compile_nonisolated_Divider`
- `compile_nonisolated_EquatableView`
- `compile_nonisolated_ForEach`
- `compile_nonisolated_GeometryReader`
- `compile_nonisolated_Group_Scene`
- `compile_nonisolated_Group_ToolbarContent`
- `compile_nonisolated_Group_View`
- `compile_nonisolated_HStack`
- `compile_nonisolated_Image`
- `compile_nonisolated_ModifiedContent`
- `compile_nonisolated_NavigationLink`
- `compile_nonisolated_NavigationStack`
- `compile_nonisolated_Optional`
- `compile_nonisolated_Picker`
- `compile_nonisolated_ProgressView`
- `compile_nonisolated_Section`
- `compile_nonisolated_Slider`
- `compile_nonisolated_Spacer`
- `compile_nonisolated_Text`
- `compile_nonisolated_Toggle`
- `compile_nonisolated_ToolbarItem`
- `compile_nonisolated_TupleView`
- `compile_nonisolated_VStack`
- `compile_nonisolated_WindowGroup`
- `compile_nonisolated_ZStack`
