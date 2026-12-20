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

The target-stage public judge previously reported 134/137 PASS (3 FAIL) after
the first-app build added the documented conformances with constrained default
witnesses. The subsequent judge reported 136/137 PASS (1 FAIL) with the two
generic `Group` metatype forms. The original direct lookup probes have been
restored, and separate probes retain the generic forms. The restored set awaits
fresh oracle and target results.

- `body_kind_Group_Scene` previously failed to compile because direct lookup
  of `Body` on `Group<WindowGroup<Text>>` selects the `View` constraint.
- `body_kind_Group_ToolbarContent` previously failed for the same reason with
  `Group<ToolbarItem<Void, Text>>`. Both direct lookups compiled on the oracle
  and recorded `isNever: true`. The corresponding generic protocol lookups
  passed on the target. The direct associated-type lookups still need compatible
  conditional `Group` witnesses or a new target result establishing that they work.
- `default_shape_type_names` fails because the target uses `EmptyView` for the
  shape bodies in place of the undocumented `_ShapeView` result, as described
  in [FirstAppInventory](FirstAppInventory.md).

All three probes remain public and unskipped.

The ShapeBodyCompiles target judge reports 136/139 PASS (3 FAIL). The direct
`compile_Path_body`, `compile_Rectangle_body` and `compile_RoundedRectangle_body`
references now compile and pass. The remaining failures are:

- `body_kind_Group_Scene` and `body_kind_Group_View` select the conditional
  `ToolbarContent` witness during direct lookup; they await compatible
  conditional `Group` witnesses.
- `default_shape_type_names` records `AnyView` for all four shape bodies.
  Matching the reflected names awaits support for the undocumented concrete
  result type described above.
