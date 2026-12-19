<!-- SPDX-License-Identifier: Apache-2.0 -->
# First app ownership observations

The first app report is a source-reference inventory for CountriesSwiftUI and its
EnvironmentOverrides dependency. The planning notes in `docs/first-app-ownership.json`
were provisional before the public compile oracle run. The report now uses
`docs/first-app-compile-probes.json` to associate the public probes with the written
references, including the explicit receiver spelling used in a member witness.

## Oracle answers

The 167 public probes under `SwiftUI/FirstAppInventory`, `SwiftData/FirstAppInventory`,
`UIKit/FirstAppInventory` and `UserNotifications/FirstAppInventory` each have a current
oracle golden recording `compiles = true`. The mapping file names each probe, and the
report checks the golden against the source hash before using it.

- Qualified type availability is observed by the `compile_ownership_type_*` probes.
  For example `SwiftUI/FirstAppInventory/compile_ownership_type_View`,
  `SwiftData/FirstAppInventory/compile_ownership_type_ModelContainer`,
  `UIKit/FirstAppInventory/compile_ownership_type_UIScene`, and
  `UserNotifications/FirstAppInventory/compile_ownership_type_UNUserNotificationCenter`
  compile those public qualified names. The follow-up 39 witnesses add the remaining
  named SwiftUI types and initializers, `SwiftData/FirstAppInventory/compile_ownership_type_PersistentModel`,
  the `UIBackgroundFetchResult`, `UIOpenURLContext` and `UISceneSession` type witnesses,
  and the seven additional UserNotifications type and protocol witnesses. Their
  individual IDs are in the mapping file. The `compile_ownership_macro_*` probes in
  SwiftData compile the given macro applications, and UIKit's
  `compile_ownership_function_UIImageWriteToSavedPhotosAlbum` compiles a reference
  to that function.
- Member availability is observed for the receiver and written argument form in each
  `compile_ownership_member_*` probe. For instance
  `SwiftUI/FirstAppInventory/compile_ownership_member_padding_edges` compiles
  `Text.padding(.horizontal)`, the `frame_*` probes compile the indicated argument
  combinations on `Text`, and
  `UserNotifications/FirstAppInventory/compile_ownership_member_notificationSettings`
  compiles an awaited call on a `UNUserNotificationCenter`. The follow-up
  `SwiftUI/FirstAppInventory/compile_ownership_member_Path_init_rect` and
  `SwiftUI/FirstAppInventory/compile_ownership_member_Path_init_cgPath` compile
  `Path(rect)` and `Path(path)` with a `CGRect` and `CGPath`, respectively. Both
  witness the written initializer spelling `Path.init(_:)`, without identifying
  which overload the source expression selects.
- The observations establish availability of these public references on the oracle.
  They do not establish overload identity, underlying declaring extension, behavior,
  or availability on the Linux target. The public passing list supplies the separate
  Linux compile verdict. The source collector still cannot resolve every receiver;
  the report marks member witnesses on unresolved receivers as candidates.

## Not probed

The mapping deliberately distinguishes a type or function reference from a call.
For example the UIKit function witness does not itself call
`UIImageWriteToSavedPhotosAlbum(_:_:_:_:)`, and a type probe alone does not establish
an arbitrary member of that type. The report retains those rows with no entry for a
compile probe. Additional missing inventory names remain in Unresolved until their
public declarations or qualified witnesses supply ownership evidence. An app-defined
nested type such as `EnvironmentValues.Diff` is excluded from the framework inventory.

## Target observations

The filtered Linux conform judges reported `0/120 PASS` for SwiftUI, `0/20 PASS`
for SwiftData, `0/15 PASS` for UIKit, and `0/12 PASS` for UserNotifications. Their
build diagnostics reported missing target modules. These are the missing-module
known gaps for the item. Each probe remains listed in the corresponding
`docs/known-gaps/<Module>/FirstAppInventory.md`; none was in the public passing list.
