<!-- SPDX-License-Identifier: Apache-2.0 -->
# First app ownership observations

The first app report is a source-reference inventory for CountriesSwiftUI and its
EnvironmentOverrides dependency. The planning notes in `docs/first-app-ownership.json`
were provisional before the public compile oracle run. The report now uses
`docs/first-app-compile-probes.json` to associate the public probes with the written
references, including the explicit receiver spelling used in a member witness.

## Oracle answers

The 184 public ownership probes under `FirstAppInventory` in SwiftUI, SwiftData, UIKit,
UserNotifications, Dispatch, Foundation and Combine, plus two target-area Foundation
witnesses (186 total), each have a current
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
- The further 17 witnesses compile the @Entry application to `EnvironmentValues`,
  `#Preview` with a `Text` and a preview with fixed-layout traits, `withAnimation`
  and `Animation.easeInOut(duration:)`, the typed `Text.font` and `Text.fontWeight`
  calls, the `Rectangle.fill` and `Rectangle.stroke` calls, and the view's
  `modelContainer(_:)` call with a `SwiftData.ModelContainer`. The Dispatch witnesses
  compile `DispatchQueue`, `DispatchTime`, `DispatchQueue.main` and `DispatchTime.now()`.
  `Foundation/FirstAppInventory/compile_ownership_constant_NSUserCancelledError`
  compiles an `Int` reference to that constant. Both the Foundation and Combine
  `compile_ownership_type_ObservableObject` goldens record `compiles = true`.
  The follow-up `Foundation/CombineAliases/compile_ownership_type_ObservableObject`
  and `Foundation/NSError/compile_ownership_constant_NSUserCancelledError` also
  record `compiles = true` for those same qualified public references.
  [FOO] and U1 of `docs/spec/Foundation/CombineAliases.md` establish that these
  spellings refer to the same underlying Combine protocol, based on the documentation
  and the `Foundation/CombineAliases/observable_object_same_type_as_combine` and
  `observable_object_type_name` oracle records. The report therefore counts an
  unqualified reference once under Combine, retaining the Foundation alias evidence.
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

The filtered Linux conform judges reported `0/130 PASS` for SwiftUI, `0/20 PASS`
for SwiftData, `0/15 PASS` for UIKit, and `0/12 PASS` for UserNotifications. Their
build diagnostics reported missing target modules. These are the missing-module
known gaps for the item. Each probe remains listed in the corresponding
`docs/known-gaps/<Module>/FirstAppInventory.md`; none was in the public passing list.

The latest filtered judges additionally reported Dispatch `4/4 PASS`, Combine
`1/1 PASS` and Foundation `1/2 PASS`. Their JSON documents have empty `target_areas`,
so these runs established Linux host compile verdicts. The report overlays those
current public results on the recorded passing list and leaves target declaration
status unknown for a host pass without source or target-compile evidence. Existing
public target witnesses `Combine/FoundationIntegration/compile_dispatch_with_combine_and_dispatch`
(qualified module import and `DispatchQueue.main`) and `Combine/FoundationIntegration/dispatch_now`
(`DispatchTime.now()` and the queue time) are listed in `PASSING.txt` and have current
oracle goldens. They establish the corresponding Dispatch declarations on the target,
independently of the four new host compile passes. `NSUserCancelledError` has a host compile pass and the new target-listed
`Foundation/NSError/compile_ownership_constant_NSUserCancelledError` records a Linux
build error, so the report distinguishes the mixed compile verdict from the absent
target declaration. The original Foundation host failure is `Foundation/FirstAppInventory/compile_ownership_type_ObservableObject`
on the host-only build. The target source already declares the alias and the
`Foundation/CombineAliases/compile_typealias_ObservableObject` target probe is in
`PASSING.txt`. The new qualified witness in `Foundation/CombineAliases` reports
`1/1 PASS` on the target, while the original host-only witness remains a failing
public probe (see `docs/known-gaps/Foundation/FirstAppInventory.md`). The new
`Foundation/NSError` target judge reports `0/1 PASS` with a build error. The constant
is absent from the target API inventory; neither compile golden records its numeric
value (see `docs/known-gaps/Foundation/NSError.md`).
