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
- A container is made when the modifier's view or scene is first evaluated, and `onSetup` runs then, before the content is evaluated.
  After a failure the environment is left as it was.
- `Schema(versionedSchema:)` is the schema of the schema's `models` with its `versionIdentifier`.
- An `animation` or a `transaction` changes nothing: the target draws no animation (`withAnimation` only runs its body).

## Observed on the target, to be compared

`Tests/SwiftDataContainersApp` is recorded on the oracle by `Tests/app-recordings/SwiftData_ContainersAndQueries.json`. It covers a
scene's `modelContainer(for:inMemory:onSetup:)`, nested containers on views with types and with a ready container, `modelContext(_:)`,
a versioned schema, the `@Query` forms with filter, sort, order and animation, and changes saved by a model actor.

## Not probed

- The moment of `onSetup` relative to the first evaluation of the content and to the scene's activation, and whether it runs for a view
  that never appears. Input: an app that logs `onSetup`, the content's `body` and `onAppear`.
- `onSetup` after a failure, and the environment then. Input: two types that cannot open one store, with `onSetup` logging the error and
  a child logging its context's container.
- `modelContainer(for:)` given other types on a later evaluation.
- A query with an `animation`: the number of evaluations after an insert, and after a save from another context.
- `Scene.modelContainer(_:)` with a ready container, and `Scene.modelContext(_:)`, in a launched app.
