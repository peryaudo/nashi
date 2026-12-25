<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftData/ContainersAndQueries

Spec memo for the `@Query` macros with arguments, the container and context modifiers of views and scenes, and a schema made from a
versioned schema. Queries are [Query](Query.md), the store is [Store](Store.md).

## Sources

Read 2026-12-23 under `https://developer.apple.com/documentation/`; the `url` of each entry of area `SwiftData/ContainersAndQueries`
in `api-docs/SwiftData.json` gives the declaration's page.

| Tag | Page |
|---|---|
| [macros] | swiftdata/additionalquerymacros |
| [containerFor] | swiftui/view/modelcontainer(for:inmemory:isautosaveenabled:isundoenabled:onsetup:)-18hhy |
| [versioned] | swiftdata/schema/init(versionedschema:) |

## Documented behavior

- The ten macros without `sectionBy` take the arguments of the `Query` initializers of the same labels [macros].
- `modelContainer(for:)` makes its container once; other types or another `inMemory` given later are ignored. The environment gets a
  context of that container, and `onSetup` is called when making the container has succeeded or failed [containerFor]. The default keeps
  the store on disk, with autosave on and undo off.

## Decisions

- The context that `modelContainer(for:)` puts into the environment is the container's `mainContext`, as `modelContainer(_:)` does
  (public probe `SwiftData/Query/context_identity`). The page of the form with types says "a new context".
- A container is made when the modifier's view or scene is first evaluated, so the content's first evaluation already has its context.
  `onSetup` runs afterwards, in a task of the main actor.
- `Schema(versionedSchema:)` is the schema of the schema's `models` with its `versionIdentifier`.
- A query's `animation`, or its non-nil `transaction`, is the transaction in which its view is told of a change of results, so that what
  the change alters is drawn in it, as a write inside `withTransaction` is. Other news of the same turn that brings no transaction (another
  query of the view, an observed model) is drawn with it. What a model actor's save tells the queries reaches the main thread together
  (unit test `testHostedQueryDrawsItsChangesWithItsAnimation`).

## App observations

`Tests/SwiftDataContainersApp` is recorded on the oracle in its `recorded-launch.json`, and the target's launch log had the same lines.

- A scene's `modelContainer(_:)` with a ready container gives the root view that container's `mainContext`, with autosave on; what the app
  inserted into it before the first scene is in the queries' first recorded results.
- With `modelContainer(for:inMemory:onSetup:)` outside it on the same scene, the inner one decides the window's context, and the outer one
  still makes a container of its own and calls `onSetup` with it.
- The earlier recording of the app (commit `5a7768c49e`), whose scene had the form with types alone, gave the root view that container's
  `mainContext`, with autosave on, and showed what `onSetup` had inserted.

- A container on a child view, made with types and `isAutosaveEnabled: false`, is another container than the scene's: its view has that
  `mainContext`, its queries show its own store, and `onSetup` ran once. An insert through that context is followed by that view's query
  and not by the scene's.
- `modelContainer(_:)` with a ready container of a versioned schema gives the schema's version and entity names, and its query follows an
  insert into that `mainContext`.
- `modelContext(_:)` puts exactly the given context into the environment.
- The `@Query` forms with filter, sort, order, animation and a `nil` transaction follow a local insert, delete and change, and the insert,
  rename and delete a model actor saves. The actor's insert is already in the results when the awaited call returns.

## Probes

The public set is in `conformance/probes/SwiftData/ContainersAndQueries`.

| Probes | Question |
|---|---|
| `compile_*` | the signatures of the area's entries |
| `macro_sort_forms_*`, `macro_descriptor_*` | results of the `@Query` forms initially, after insert, delete and save, and after another context saves |
| `animation_query_*` | results and `body` counts of an animated query beside a plain one |
| `container_types_*` | the environment's context, `autosaveEnabled`, the order and count of `onSetup`, other types given later, and a store that cannot be opened |
| `versioned_schema_*` | version, entity names, insert and fetch |
| `several_types_*` | entity names, configuration count, insert and fetch |

The holdout set samples the same behaviors with other data; see `conformance/holdout/`.

The probes that use the default store on disk (`container_types_damaged_store`, `versioned_schema_default_store`,
`several_types_without_configuration`) move its files aside first and put them back, so that no other probe of the process sees them. The
damaged file is the input that `SwiftData/StoreOnDisk/damaged_file` observed to throw.

## Oracle observations

The answers refer to the public goldens of the area; the app's are above.

- The environment of `modelContainer(for:)` holds the new container's `mainContext`, with autosave on unless `isAutosaveEnabled` is false,
  and `onSetup` receives that container (`container_types_single_context`, `_pair_context`, `_autosave_disabled`).
- `onSetup` is called once, after the content's first `body` and `onAppear` (`container_types_setup_order`). Other types given later keep
  the first container (`container_types_changed_later`).
- For a store that cannot be opened, `onSetup` gets `loadIssueModelContainer`, and the environment is not that container's: its schema has
  no entity (`container_types_damaged_store`).
- An animated query gives the results and the `body` counts of a plain one after an insert, a delete and a save of another context
  (`animation_query_*`).
- At the save after a local delete of a fetched row, a query with rows left is evaluated twice more (`animation_query_delete`), and one
  left empty once more (`SwiftData/Query/delete_visible`). Other saves that delete have no recorded counts
  ([gaps](../../known-gaps/SwiftData/ContainersAndQueries.md)).

## Not probed

- `onSetup` for a view that never appears, and its moment relative to a scene's activation.
- What is on screen during the animation of a query's change, and which animation draws when two queries of a view bring different ones
  (the target takes the first told). An app that reads a view's presentation while it moves would settle both.
- `isUndoEnabled: true`.
- `body` counts at a save that deletes, other than the recorded local deletes of a fetched row. The target evaluates twice more if a row
  the query had fetched is not among the deleted ones, and once more otherwise. The inputs that would settle it are in the
  [gaps file](../../known-gaps/SwiftData/ContainersAndQueries.md).
- `Scene.modelContainer` and `Scene.modelContext(_:)` at run time: a probe launches no app. Compile probes cover their signatures, and the
  app recording covers the form with types.
