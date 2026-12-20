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

The points in the memo under "Not probed" remain open. `unordered_results`, `remote_delete` and `saved_pending_ties` were discarded after quarantine for disagreeing oracle runs. Their membership replacements await oracle goldens.

## Public probe results on the target

The area conformance run reported 49 passes, one failure and three quarantined probes.

- `actor_insert`: the oracle records three cumulative body evaluations and `[[], ["actor"], ["actor"]]` immediately after the awaited writer finishes. The target records one evaluation and `[[]]` at that point. After subsequent run-loop turns the target records the same three evaluations and values as the oracle, with the actor reporting successful completion on both. Delivery of the background save to the hosting view is later on the target.
- `remote_delete`: quarantined because three oracle runs disagreed. The original probe recorded the cumulative body history at intermediate run-loop and layout phases. Its replacement `remote_delete_membership` records initial and settled query membership after deleting the saved matching row from a second context and saving there. Whether these observations agree across oracle runs is still to be verified.
- `saved_pending_ties`: quarantined because three oracle runs disagreed. The original probe recorded relative order between equal keys and cumulative body histories. Its replacement `saved_pending_membership` records sorted membership of each result before and after save, for the key-path, optional key-path and descriptor-array queries in both directions and for the direct fetches. Tie order and intermediate reevaluation history remain unresolved.
- `unordered_results`: quarantined because three oracle runs disagreed. The original probe recorded the order of the unsorted query and its cumulative body history. Its replacement `unordered_membership` records sorted membership before and after saving the three inserted models. The order of an unsorted query remains unspecified.

The three original probe IDs were removed using `tools/conform --discard`. The replacements have no oracle golden or judged target comparison yet. Three agreeing simulator runs under §7.2 are still required.
