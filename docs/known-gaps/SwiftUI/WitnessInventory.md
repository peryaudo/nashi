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

The target-stage public judge reports 134/137 PASS (3 FAIL) after the first-app
build adds the documented conformances with constrained default witnesses.

- `body_kind_Group_Scene` fails to compile because direct lookup of `Body` on
  `Group<WindowGroup<Text>>` selects the `View` constraint.
- `body_kind_Group_ToolbarContent` fails for the same reason with
  `Group<ToolbarItem<Void, Text>>`. The probes using the respective generic
  protocol requirements pass. The direct associated-type witness needs
  inventory coverage for the conditional `Group` conformances.
- `default_shape_type_names` fails because the target uses `EmptyView` for the
  shape bodies in place of the undocumented `_ShapeView` result, as described
  in [FirstAppInventory](FirstAppInventory.md).

All three probes remain public and unskipped.
