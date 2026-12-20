<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftData/FirstAppInventory

Spec memo for the symbols of `SwiftData` that [docs/first-app.md](../../first-app.md) lists for the first
app and its package dependency. It is a baseline item (PROMPT.md §7.6): `api-docs` entries, compile
probes and goldens, with nothing under `Sources/`. Behavior is not probed here.

## Sources

Fetched 2026-12-19 from developer.apple.com (the JSON form of each reference page), more than one second
apart. The page of each symbol is the `url` of its entry in `api-docs/SwiftData.json`; the pages cited
below are these.

| Tag | Page |
|---|---|
| [SD] | https://developer.apple.com/documentation/swiftdata |
| [MC] | https://developer.apple.com/documentation/swiftdata/modelconfiguration |
| [MCi] | https://developer.apple.com/documentation/swiftdata/modelconfiguration/init(_:schema:isstoredinmemoryonly:allowssave:groupcontainer:cloudkitdatabase:) |
| [DSC] | https://developer.apple.com/documentation/swiftdata/datastoreconfiguration |
| [DSCn] | https://developer.apple.com/documentation/swiftdata/datastoreconfiguration/name |
| [C1] | https://developer.apple.com/documentation/swiftdata/modelcontainer/init(for:migrationplan:configurations:)-1czix |
| [C2] | https://developer.apple.com/documentation/swiftdata/modelcontainer/init(for:configurations:)-93ifi |
| [Cc] | https://developer.apple.com/documentation/swiftdata/modelcontainer/configurations |
| [Cm] | https://developer.apple.com/documentation/swiftdata/modelcontainer/maincontext |
| [X] | https://developer.apple.com/documentation/swiftdata/modelcontext |
| [Xf] | https://developer.apple.com/documentation/swiftdata/modelcontext/fetch(_:) |
| [Xi] | https://developer.apple.com/documentation/swiftdata/modelcontext/insert(_:) |
| [Xt] | https://developer.apple.com/documentation/swiftdata/modelcontext/transaction(block:) |
| [FD] | https://developer.apple.com/documentation/swiftdata/fetchdescriptor/init(predicate:sortby:) |
| [Q] | https://developer.apple.com/documentation/swiftdata/query |
| [Qt] | https://developer.apple.com/documentation/swiftdata/query/init(filter:sort:transaction:) |
| [Qa] | https://developer.apple.com/documentation/swiftdata/query/init(filter:sort:animation:) |
| [Qm] | https://developer.apple.com/documentation/swiftdata/query() |
| [S8] | https://developer.apple.com/documentation/swiftdata/schema/init(_:version:)-8jo9o |
| [S1] | https://developer.apple.com/documentation/swiftdata/schema/init(_:version:)-1aea5 |
| [Vi] | https://developer.apple.com/documentation/swiftdata/schema/version-swift.struct/init(_:_:_:) |
| [mM] | https://developer.apple.com/documentation/swiftdata/model() |
| [mA] | https://developer.apple.com/documentation/swiftdata/attribute(_:originalname:hashmodifier:) |
| [mR] | https://developer.apple.com/documentation/swiftdata/relationship(_:deleterule:minimummodelcount:maximummodelcount:originalname:inverse:hashmodifier:) |
| [mT] | https://developer.apple.com/documentation/swiftdata/transient() |
| [mMA] | https://developer.apple.com/documentation/swiftdata/modelactor() |
| [uniq] | https://developer.apple.com/documentation/swiftdata/schema/attribute/option/unique |

## Scope and ownership

The area owns no type. By ADR-0186 a type's entries belong to the area that implements it, so each entry
is under one of three areas of the backlog, and all compile probes are this area's:

| Area | Entries |
|---|---|
| `SwiftData/Macros` | `Model`, `Attribute`, `Relationship`, `Transient`, `ModelActor()` |
| `SwiftData/Query` | the struct `Query`, its conformance and initializer, and the macro `Query()` |
| `SwiftData/Store` | everything else |

`SwiftData/Store` later transcribed its types whole and put the entries of `SchemaMigrationPlan`,
`DataStoreConfiguration` and `Schema.Relationship.DeleteRule` under areas of their own; see
[its memo](Store.md#scope).

None of the three is listed in `conformance/TARGET_AREAS.txt` by this item. Every type entry has
`membersTranscribed` false: only the members the first app uses are entered, and the owning area
transcribes the rest. A coverage figure computed now says nothing about the whole module.

An entry of kind `macro` uses the compiler declaration name, with the full argument list recorded
in its declaration. The entries `ModelActor()` and `Query()` distinguish the macros from the protocol
`ModelActor` and the struct `Query` respectively.

### Spellings of the report and their entries

A spelling not in this table has an entry of the same name.

| Report | Entry |
|---|---|
| `ModelActor` (written `@ModelActor`) | `ModelActor()`; the protocol is the owner of the two actor members |
| `Query` (type and `@Query`) | the struct `Query`; the app also writes `@Query var query: [T]`, which is `Query()` |
| `Attribute(.unique)` | `Schema.Attribute.Option.unique` |
| `ModelContext.transaction()` | `ModelContext.transaction(block:)`, called with a trailing closure |
| `FetchDescriptor.init(predicate:)` | `FetchDescriptor.init(predicate:sortBy:)`, the second argument defaulted |
| `Query.init(filter:sort:)` | `Query.init(filter:sort:order:transaction:)` with a nonoptional comparable key-path value and defaulted order and transaction; the first-app compile mapping points to `compile_Query_init_sort_key_path`. |
| `ModelConfiguration.init(_:schema:isStoredInMemoryOnly:)` | `ModelConfiguration.init(_:schema:isStoredInMemoryOnly:allowsSave:groupContainer:cloudKitDatabase:)`, three arguments defaulted |
| `ModelContainer.init(for:configurations:)` | two entries: `ModelContainer.init(for:migrationPlan:configurations:)` with the plan defaulted, and `ModelContainer.init(for:configurations:)` |

### Entries the report does not list

The declarations above cannot be written without the types and default values they name, so these have
entries too: `Schema.Attribute`, `Schema.Attribute.Option`, `Schema.Relationship`,
`Schema.Relationship.Option`, `Schema.Relationship.DeleteRule` with `nullify`, `SchemaMigrationPlan`,
`DataStoreConfiguration` with `name`, `ModelConfiguration.GroupContainer` and
`ModelConfiguration.CloudKitDatabase` with `automatic` each, and the conformances
`ModelConfiguration:Hashable` (an element of a `Set` in [Cc]),
`ModelConfiguration:DataStoreConfiguration` and `Query:DynamicProperty`.

Not entered, for the owning areas: the other conformances the type pages list, the requirements of
`PersistentModel`, `SchemaMigrationPlan` and `DataStoreConfiguration` beyond those named here, and the
members the macro expansions need (`BackingData`, `Schema.PropertyMetadata`, `modelExecutor` and others).

The `ModelConfiguration:Hashable` conformance also requires `hash(into:)` and `==(_:_:)`.
Their inventory entries cite the Swift protocol requirements at
https://developer.apple.com/documentation/swift/hashable/hash(into:) and
https://developer.apple.com/documentation/swift/equatable/==(_:_:).
The public golden `compile_conformances_ModelConfiguration` establishes the conformance to
`Hashable`, which inherits `Equatable`. `SwiftData/Store` implements these two witnesses.

## What the declarations say

- Availability of all entries is iOS, iPadOS, Mac Catalyst and tvOS 17.0, macOS 14.0, visionOS 1.0 and
  watchOS 10.0, except what rests on `DataStoreConfiguration`: the protocol, its `name`, the conformance
  and witness of `ModelConfiguration`, and [C2] are iOS, iPadOS, Mac Catalyst and tvOS 18.0, macOS 15.0,
  visionOS 2.0, watchOS 11.0. None is deprecated.
- The two container initializers are failable only by throwing. Both fit the app's call
  `ModelContainer(for: schema, configurations: [configuration])`: [C1] takes `[ModelConfiguration]` and
  an optional migration plan type that defaults to nil; [C2] takes `[any DataStoreConfiguration]`.
- `Schema.init(_:version:)` has an array form [S8] and a variadic form [S1]. The app passes an array, so
  only [S8] is entered; [S1] dates from iOS 26.0. The version defaults to 1.0.0.
- `ModelContainer.configurations` can be read and set [Cc]. `mainContext` is read-only and isolated to
  the main actor [Cm].
- `ModelActor.modelContainer` is `nonisolated`; `ModelActor.modelContext` is isolated to the actor.
- `Query` is a struct isolated to the main actor with two generic parameters, `Element` (a
  `PersistentModel`) and `Result`. The initializer exists where `Result` is `[Element]`. Of the two forms
  with a filter and a list of descriptors, only [Qt] gives its last parameter a default; [Qa] requires an
  `Animation`, so the descriptor-array witness with no animation is [Qt]. The app's
  call passes a key path and uses the separately documented overload below.
- The pages of `Query` and of its macro name SwiftUI as a related module of SwiftData [Q] [Qm], which the
  other pages read here do not. The existing goldens import both modules.
- The macro signatures: `Attribute` takes variadic `Schema.Attribute.Option` values, an original name and
  a hash modifier [mA]; `Relationship` takes variadic options, a delete rule (default `.nullify`), a
  minimum and a maximum model count (both default 0), an original name, an inverse as `AnyKeyPath?` and a
  hash modifier [mR]; the other three take nothing. `Query()` is an accessor macro that also makes a peer
  with a leading underscore [Qm]; the app assigns that peer in an initializer.

### `ModelConfiguration.name`

[MC] lists no member `name`, and the address where it would be answers 404. What is documented is the
requirement `DataStoreConfiguration.name`, a read-only `String` [DSCn], and that `ModelConfiguration`
conforms to that protocol [MC]. The entry is therefore the witness: `requirementOf` names the protocol,
and the URL and the availability are those of the requirement. The golden
`SwiftData/FirstAppInventory/compile_ownership_member_ModelConfiguration_name` records that the pinned
SDK accepts `configuration.name` as a `String`.

## Documented behavior, for the areas that will test it

- Container: with an empty array of configurations the framework makes one `ModelConfiguration` from the
  app's entitlements and the type's defaults [C1] [Cc].
- `Schema.Version`: no component may be negative [Vi].
- `fetch(_:)` gives an empty array when nothing matches [Xf]; a descriptor without a predicate matches all
  models of its type [FD].
- `insert(_:)` gives the model a temporary identifier, which the first save replaces with a permanent one;
  `rollback()` before that save drops the model [Xi]. Inserting the root of a graph of related models
  inserts the graph [X].
- `transaction(block:)` runs the closure, then writes the pending inserts, changes and deletes [Xt].
- A `.unique` attribute has no equal values among the models of one type [uniq].
- `@Model` adds conformance to `PersistentModel` and `Observable` [mM]. `@Transient` keeps a property out
  of the store and needs a default value unless the property is optional [mT]. `@ModelActor` generates what
  the protocol `ModelActor` requires [mMA].
- The model counts of a relationship are enforced for an optional property only when it is not nil [mR].

## Compile probes

Each only type-checks its references and records `compiles`; none opens a store, and a closure that uses
a container or a context is never called. The 27 original probes `compile_ownership_*` have oracle goldens, and the
entries name one of them where it already states the whole type. The other entries name the new compile probes below. Each of the 21 original additional probes also had an oracle golden recording `compiles: true` before the declaration-witness revisions below.
The probes use explicit type annotations on API references to check signatures.

| Probe | Must reference |
|---|---|
| `compile_macro_Attribute_arguments` | on a `@Model` class, one `String` property with `@Attribute(.unique, originalName: "old", hashModifier: "1")` |
| `compile_macro_Relationship_arguments` | on a `@Model` class, one to-many property with every label of the macro, in order, the rule `.nullify` and an `inverse` key path to a second `@Model` class |
| `compile_macro_Query` | a `View` struct with `@Query var items: [Model]` and an initializer that assigns `_items` from a parameter of type `Query<Model, [Model]>`, as the app writes it |
| `compile_Query_init_transaction` | the initializer with all three labels, typed `Predicate<Model>?`, `[SortDescriptor<Model>]`, `Transaction?`, giving `Query<Model, [Model]>`; and the call with `filter` and `sort` alone |
| `compile_type_ModelActor` | `(any ModelActor).self`, and a generic function that passes a value constrained to `ModelActor` to one constrained to `Actor` |
| `compile_Schema_init_types` | the initializer with `[any PersistentModel.Type]` and `Schema.Version`, giving `Schema`; and the call without `version` |
| `compile_Schema_Version_init` | `Schema.Version.init(_:_:_:)` as `(Int, Int, Int) -> Schema.Version` |
| `compile_Schema_Attribute_Option_unique` | `Schema.Attribute.Option.unique` as `Schema.Attribute.Option` |
| `compile_types_named_in_declarations` | the metatypes of `Schema.Attribute`, `Schema.Attribute.Option`, `Schema.Relationship`, `Schema.Relationship.Option`, `Schema.Relationship.DeleteRule`, `ModelConfiguration.GroupContainer`, `ModelConfiguration.CloudKitDatabase`, and of `any SchemaMigrationPlan` and `any DataStoreConfiguration` |
| `compile_default_argument_values` | `.nullify` and the two `.automatic`, each given to a name of its type |
| `compile_DataStoreConfiguration_name` | in a generic function over `C: DataStoreConfiguration`, `name` as `String` |
| `compile_conformances_ModelConfiguration` | `ModelConfiguration` passed independently to generic parameters constrained to `Hashable` and to `DataStoreConfiguration` |
| `compile_conformances_FirstApp` | `ModelConfiguration` passed to generic parameters constrained to `Hashable` and to `DataStoreConfiguration`, and `Query<Model, [Model]>` to one constrained to `SwiftUI.DynamicProperty` |
| `compile_ModelConfiguration_init_arguments` | the initializer with all six labels, typed `String?`, `Schema?`, `Bool`, `Bool`, `GroupContainer`, `CloudKitDatabase` |
| `compile_ModelContainer_init_migrationPlan` | in a throwing closure, the initializer with a plan typed `(any SchemaMigrationPlan.Type)?` and configurations typed `[ModelConfiguration]` |
| `compile_ModelContainer_init_dataStoreConfigurations` | in a throwing closure, the initializer with configurations typed `[any DataStoreConfiguration]` |
| `compile_ModelContainer_configurations` | reading and assigning `configurations` as `Set<ModelConfiguration>` |
| `compile_ModelContainer_mainContext` | in a `@MainActor` closure, `mainContext` as `ModelContext` |
| `compile_ModelContext_fetch` | in a generic function over `Model: PersistentModel`, the call returning `[Model]` |
| `compile_ModelContext_insert` | in a generic function over `Model: PersistentModel`, the call returning `Void` |
| `compile_ModelContext_transaction` | in a throwing closure, one call with the label `block` and a throwing closure, and one with a trailing closure |
| `compile_FetchDescriptor_init_arguments` | the initializer with `Predicate<Model>?` and `[SortDescriptor<Model>]`; and the calls without arguments and with `predicate` alone |

## Unspecified: confirm with a probe

- U1. The pinned SDK accepts each reference as typed above. All 49 public compile witnesses have
  oracle goldens recording `compiles: true`, including the revised witnesses and the independent
  `compile_conformances_ModelConfiguration` witness.

## Not probed

- Whether `Query` and `@Query` are visible to a file that imports SwiftData without SwiftUI: a file with
  `import SwiftData` alone that names `Query<Model, [Model]>.self`, and one that applies `@Query`,
  recording for each whether it compiles.
- Which container initializer the app's call selects. Both give a `ModelContainer`, so a type annotation
  cannot tell them apart.
- Whether `ModelConfiguration.name` can be used at a deployment target below iOS 18.0: the same reference
  built for iOS 17.0.
- The value of `ModelConfiguration.name` when the initializer is given nil. The app reads the name to
  tell its stub container from the real one: recording `name` for nil, an empty string and "stub".
- All behavior listed above, for `SwiftData/Store`, `SwiftData/Query` and `SwiftData/Macros`.

## Declaration implementation

The store declarations use the signatures in the inventory. This area left their executable
bodies trapping through `nashiUnimplemented`; `SwiftData/Store` implements those its
[gaps file](../../known-gaps/SwiftData/Store.md) does not name. Macro declarations reference the future
`NashiSwiftDataMacros` plugin, whose expansions belong to `SwiftData/Macros`.
The `Query` type, macro, initializer and conformance belong to `SwiftData/QueryDeclarations`,
which depends on the SwiftUI declarations of `Transaction` and `DynamicProperty`.

The filtered target run after the declaration-witness revisions and oracle refresh reported 37 PASS and 12 FAIL. The remaining compile
witnesses and the prerequisites they need are listed in
[Known gaps](../../known-gaps/SwiftData/FirstAppInventory.md).

### First-app declaration goal dependencies

The revised declaration goal defers Query to `SwiftData/QueryDeclarations` and app source
type-checking to `SwiftData/Macros` and `nashi/BuildFirstApp`. The target compiler diagnosed the
missing `NashiSwiftDataMacros` plugin in the inventory witnesses that expand macros. The revised FetchDescriptor type and initializer, ModelContext fetch and insert, Schema initializer,
and ModelActor member witnesses use generic parameters constrained to `PersistentModel` or
`ModelActor`. The ModelActor context reference uses an isolated actor parameter; its container
reference uses an ordinary actor parameter. These functions are type-checked without being invoked.
The two ModelConfiguration conformance entries point to the independent compile witness, which
imports SwiftData and ProbeKit. The original combined witness retains its Query check. The refreshed oracle
goldens and the filtered target run confirm that all eleven revised and new witnesses pass. The remaining
seven macro witnesses require the compiler plugin and the five Query witnesses wait for `SwiftData/QueryDeclarations`.

The first-app report maps the syntactic attribute argument `.unique` to the documented member
`Schema.Attribute.Option.unique`. The target witness `compile_Schema_Attribute_Option_unique` passes
independently of the `Attribute` macro expansion. The regenerated report shows 25 of the 27 SwiftData
rows declared, with only `Query` and `Query.init(filter:sort:)` deferred.

## Macro implementation

The target compiler loads the Nashi host libraries `NashiSwiftDataMacros` and
`NashiSwiftUIMacros` from the framework build's external plugin path. The model
expansion explicitly adopts `Observable` and `PersistentModel` (which inherits
`Observable`, `Hashable` and `Identifiable`) and uses the official Swift
Observation toolchain macro to track ordinary stored mutable properties. The private
`shouldNotifyObservers` member is the notification hook that this toolchain
macro requires. Stored mutable properties with `willSet` or `didSet` use
the Nashi-owned `NashiTrackedStoredProperty` accessor and peer macro instead,
which stores the value and notifies observers without running the property
observers. This matches the simulator observation below. Computed properties
and properties with the transient annotation are excluded. The helper macro
declaration lives in the Nashi-owned `NashiSwiftDataSupport` module. The
attribute and relationship annotations have a peer role with no declarations
of their own. Their persistence metadata and enforcement belong
to `SwiftData/Store`, as do the identity, equality and hash witnesses, the
backing data and the model actor's context and executor. The documented
[`PersistentModel.id`](https://developer.apple.com/documentation/swiftdata/persistentmodel/id)
returns a [`PersistentIdentifier`](https://developer.apple.com/documentation/swiftdata/persistentidentifier),
whose Hashable requirement allows it to serve as an `Identifiable.ID`. The store
supplies identity; [its memo](Store.md#identity-of-a-model) records the observed values. The
actor expansion provides the container initializer and the `ModelActor`
conformance. `ModelContainer` is
marked `@unchecked Sendable` to support the documented nonisolated container
requirement [mMA]. Its existing declaration holds no store state. The store
implementation must preserve safe sharing. The direct oracle witness below
confirms the conformance.

The declared macro roles and protocol requirements are from [mM], [mA], [mR],
[mT], [mMA] and the inventory's `PersistentModel` and `ModelActor` pages. The
compile goldens for the seven macro witnesses establish acceptance of the
annotations. They contain no values from the expanded models or actors. The
filtered target run after the identity and property observer witnesses reported
51 PASS and 5 FAIL, including passes for all seven original macro witnesses and
all seven additional witnesses. The five remaining Query witnesses are in the
gaps file.

### Additional macro witnesses

- `compile_constraints_Model` records `true` for the `PersistentModel`,
  `Observable`, `Hashable` and `Identifiable` constraints on a mutable model
  with stored and transient properties. It records `false` for `Sendable`.
  The expansion therefore leaves mutable models without a `Sendable` conformance.
- `compile_constraints_ModelContainer_Sendable` records `sendable: true` for
  `ModelContainer`. `compile_ModelActor_shared_container` records `compiles: true`
  for an ordinary Swift 6 function that initializes a model actor from its
  container parameter and subsequently reads the container's configurations.
  The function is compiled without opening a store.
- `model_observation_notifications` records `changed: 1`, `equal: 1` and
  `transient: 0` after separate tracked reads on fresh unsaved models. In the
  observed String property cases, both a changed assignment and an equal
  assignment notify once, while changing a transient property does not notify.
  The callback count is read immediately after the setter returns. See
  [Observation tracking](https://developer.apple.com/documentation/observation/withobservationtracking(_:onchange:)).

### First-app target integration

The target test `testFirstAppMacrosExpandAndCompileOnTarget` passed with three
models declared in an extension of a caseless enum, relationships between the
nested types with optional to-many inverses, a dictionary with optional values,
an optional URL, and a final model actor. It also checks that a model's inferred
`ID` is `PersistentIdentifier`. When this area was done it also checked that reading `id` trapped;
`SwiftData/Store` implements `id`, and [its memo](Store.md#identity-of-a-model) gives what the test
can check of it instead. The stored property
with both observers notified once and neither property observer ran, while the
computed getter forms remained usable. The previous target test expected the
observer effects to run. The simulator contradicted that expectation, as
recorded below. The revised target integration test passed.

### Identity and stored property observers

- `compile_Model_implicit_ID` records `PersistentIdentifier` for both the
  associated `Identifiable.ID` type and the unconstrained `model.id` member
  type of its model without a custom identifier. It records `true` for a
  reference in a closure constrained to return `PersistentIdentifier`.
- `compile_Model_explicit_ID` records `String` for both the associated
  identifier type and the unconstrained member type of its model with a
  stored String identifier. The contextual `PersistentIdentifier` reference
  still records `true`. The closures are only type checked. The persistent
  identity getter is implemented by `SwiftData/Store`.
- `model_observation_property_observers` records `callbacks: 1`,
  `willSetCount: 0`, `didSetCount: 0`, `proposedValue: -1`,
  `previousValue: -1` and `value: 9` after assigning a stored Int property
  initially equal to 4. The simulator notifies tracking while leaving the
  user's observer bodies unexecuted for this assignment. The Nashi accessor
  macro follows this behavior, and the peer holds the value without the
  original observer bodies.

### Not probed (macros)

- The identity, equality and hashing of distinct unsaved model instances and
  of one instance before and after insertion and saving.
- The actor's initializer, executor and context on a container configured for
  memory only. Record whether the context's container is the same instance and
  whether repeated actor context reads yield the same object.

## Query declaration integration

`SwiftData` is built after `SwiftUI`, so its extension of `View` supplies
`modelContainer(_:)` without making the SwiftUI module import SwiftData.
The signature is the one in `api-docs/SwiftData.json` and the public witness
`SwiftUI/FirstAppInventory/compile_ownership_member_modelContainer`.
The modifier traps until the Query area implements container injection.

`Query` declares the main-actor property wrapper and its DynamicProperty
conformance. Its initializer takes the optional predicate, descriptors and
transaction with the documented defaults [Qt]. The initializer and getter
trap until the Query area implements fetching and view updates.
The `Query()` plugin generates a peer with the leading underscore and an
accessor that reads the peer's wrapped value, as required by the declaration
and the backing-peer assignment in `compile_macro_Query`.
The declaration review adds the missing signatures to the inventories. Apple's
[`Query.wrappedValue`](https://developer.apple.com/documentation/swiftdata/query/wrappedvalue)
page gives a main-actor, preconcurrency, read-only property returning the generic
`Result`. The new `compile_Query_wrappedValue` witness specializes `Result` to
`[Model]` and reads the property inside an uncalled main-actor closure. The
property's read-only status and isolation come from the documentation.

The related SwiftUI signatures and compile witnesses are recorded in
[SwiftUI/FirstAppInventory](../SwiftUI/FirstAppInventory.md). All five new
compile witnesses have oracle goldens recording `compiles: true`. They do
not execute the initializer, getter, or modifiers. The context property
and scene and view modifiers are declared in extensions in SwiftData, with
trapping accessors and bodies.

The completed target declaration run reported 57/57 PASS for this inventory,
including the macro and both initializer witnesses.

### First-app key-path initializer

Review of the pinned app's `CountriesListView.swift` establishes the written
call `Query(filter: #Predicate<DBModel.Country> { ... }, sort: \DBModel.Country.name)`.
The existing array-of-descriptors witnesses do not establish this overload.
The Apple reference for the
[nonoptional key-path initializer](https://developer.apple.com/documentation/swiftdata/query/init(filter:sort:order:transaction:)-2bx9a)
gives a main-actor, preconcurrency generic initializer constrained to a comparable
key-path value and an array result of the model type. The predicate defaults to
nil, the order to `.forward`, and the transaction to nil. The inventory records
this overload, and `compile_Query_init_sort_key_path` checks the written app call
with a String model property and a `#Predicate` expression, as well as the
signature with all four arguments supplied. Both references are type-checked
without being invoked. The first-app compile mapping now links this witness
and overload to the app's initializer reference, alongside the retained
sort-descriptor witness. The new oracle golden records `compiles: true`.
The initializer is declared with the documented generic constraint and
defaults and traps through `nashiUnimplemented` until the Query area implements
fetching. The witness does not execute the initializer.

The target inventory run with the key-path overload reported 58/58 PASS.

The View and Scene container modifiers and EnvironmentValues context property
are inventoried under `SwiftData/Query`, where their extension declarations
are compiled. Their Apple reference pages are under SwiftUI and their compile
witnesses remain in `SwiftUI/FirstAppInventory`. The Text receiver witness
references the documented View extension, whose declaration also has an
independent EmptyView witness.
