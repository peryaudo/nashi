<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/Query

The area covers `Query` with a filter and a sort order in a view under `modelContainer(_:)` ([memo](../../spec/SwiftData/Query.md)). What it leaves out:

## Declared, and trapping

- **Animation:** the initializers with `animation`, and a `transaction` other than nil. The effect of either on the update of the view is
  not covered.
- **Dynamic descriptors:** `Query.init(_:animation:)` traps. The transaction form uses the store fetch descriptor, but the update behavior for limit, offset, prefetching and pending-changes options is outside the probe coverage. A query built again with another filter or order is covered.
- `Scene.modelContainer(_:)` traps.

## Not declared

- **Sections:** `Query.sections`, the sixteen initializers with `sectionBy` and the type `SectionedResults`. They date from iOS 27.0, later than the pinned
  release; the members of `Query` have entries, as the later members of the store do.
- **The macros `@Query` with arguments** ([index](https://developer.apple.com/documentation/swiftdata/additionalquerymacros)). Ten are not sectioned:
  `Query(filter:sort:transaction:)`, `Query(filter:sort:order:transaction:)` in two forms, the same three with `animation`, `Query(_:transaction:)`, `Query(_:animation:)`,
  `Query(transaction:)` and `Query(animation:)`; sixteen more take `sectionBy`. They have no entries. `@Query(sort: \Model.name) var items: [Model]` does not
  compile on the target; the same query assigned in the view's initializer, `_items = Query(sort: \Model.name)`, is the form that the area covers.
- `View.modelContainer(for:inMemory:isAutosaveEnabled:isUndoEnabled:onSetup:)` for one model type and for an array of them, `View.modelContext(_:)`, and the
  equivalents of both on `Scene`. `environment(\.modelContext, context)` sets the same value.

## Undocumented

- `Query.update()`: the page of `Query` does not list it. The declaration is the witness of `DynamicProperty`'s documented requirement.
- The order of results without a sort order, and the moments at which `mainContext` saves by itself.

## Probes beyond the bound of the item

Changes of the same models from two contexts at once, and feedback between a query and the state it depends on that does not come to rest. They get at
most the probes of the first review round, which may fail on the target with their goldens unchanged and are named here. None exists yet.

## Open points

The points in the memo under "Not probed" remain open. The original `unordered_results`, `remote_delete` and `saved_pending_ties` probes were discarded after quarantine for three disagreeing oracle runs. Their membership replacements have goldens and no quarantine entries. Order without sort descriptors, the relative order of equal sort keys beyond the recorded Q21 case, and the intermediate evaluation histories of the discarded probes remain unresolved.

## Public probe results on the target

The latest area conformance run reported 53 of 57 passes, `actor_insert` among them. The four that fail are the delivery order probes below.

## Delivery order probes

`delivery_after_actor_flag`, `delivery_after_actor_flag_detached`, `delivery_after_actor_search_list` and
`delivery_after_actor_search_list_detached` do not build: the target declares neither `View.task` nor `@Query` with a sort argument. The order
they record on the oracle is not verified on the target by a probe; the unit test `test_swiftui_launch_order` holds the order of delivery before an
awaited writer returns.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:675: Number of body evaluations and intermediate states when one ModelActor call saves more than once, or a save reaches several @Query properties in one view tree, before the awaited call returns.
