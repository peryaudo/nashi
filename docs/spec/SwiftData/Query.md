<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftData/Query

Spec memo for `Query` and `@Query` in a view under `modelContainer(_:)`: the results for a filter and a sort order, and when the view is
evaluated again. The store is [Store](Store.md), evaluation and environment are [ViewCore](../SwiftUI/ViewCore.md), updates from
outside a view are [Updates](../SwiftUI/Updates.md). What is left out is in [the gaps file](../../known-gaps/SwiftData/Query.md).

No oracle run has been made for this area yet. Nothing below is an oracle answer unless a golden of another area is cited.

## Scope

- A `Query` made from a filter and a sort order, given as sort descriptors or as a key path with an order, or from neither.
- Its container given by `View.modelContainer(_:)` with an in-memory container, in a hosting controller.
- A query built again by the view's initializer with another filter or order, as [filter] shows it and as the first app does for its search text.
- One writer at a time, and views whose updates come to rest. Changes of the same models from two contexts at once, and feedback
  between a query and the state it depends on that does not come to rest, get at most the probes of the first review round.
- The set of probes closes after the second review round. A question still open then goes to the gaps file.

## Sources

Read 2026-12-20, at most one page per second. `D` stands for `https://developer.apple.com/documentation/swiftdata`, `S` for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [Q] | D/query, and the pages of all its members (the `url` of each entry in `api-docs/SwiftData.json`) |
| [value] [error] [ctx] | D/query/wrappedvalue, D/query/fetcherror, D/query/modelcontext |
| [sections] | D/query/sections |
| [macro] [macros] | D/query(), D/additionalquerymacros (index) |
| [filter] | D/filtering-and-sorting-persistent-data |
| [preserve] | D/preserving-your-apps-model-data-across-launches |
| [autosave] | D/modelcontext/autosaveenabled |
| [container] [sceneContainer] | S/view/modelcontainer(_:), S/scene/modelcontainer(_:) |
| [containerFor] | S/view/modelcontainer(for:inmemory:isautosaveenabled:isundoenabled:onsetup:)-18hhy |
| [context] [envContext] | S/view/modelcontext(_:), S/environmentvalues/modelcontext |
| [update] | S/dynamicproperty/update() |
| [W] | https://developer.apple.com/videos/play/wwdc2023/10154/ (Build an app with SwiftData), transcript |

## Documented behavior

### Results

- D1. A query fetches the models that meet its criteria and keeps them in step with the stored data [Q]. `wrappedValue` is the result of the
  latest fetch [value].
- D2. `@Query` without arguments gives every instance of the property's model type [macro].
- D3. The filter is a predicate on the model. Absent, it is nil. The order comes from an array of descriptors, empty by default, or from a key path to a
  comparable or optional comparable property, with `.forward` as the default order [Q].
- D4. When a fetch fails, `fetchError` holds the latest error and `wrappedValue` keeps the result of the last fetch that succeeded. It is nil as
  long as no fetch has failed [error] [value]. The pages do not say whether a later success makes it nil again.
- D5. `fetchError` and `modelContext` are read from the stored property (`_name`), and only inside `body`; elsewhere the value may
  be invalid [error] [ctx].

### Context

- D6. `modelContainer(_:)` puts the container and a context associated with it into the environment of the view. The queries below use that
  context [container]. The form on `Scene` does the same for all windows of the scene [sceneContainer].
- D7. The page calls this a new context [container], while [preserve] describes the environment's context and the container's `mainContext` as the same
  one, bound to the main actor. The two readings differ; Q1 decides.
- D8. `EnvironmentValues.modelContext` can be read and set, and is what queries use [envContext].
- D9. Different views of one window can have different containers, and saving in one does not affect the other [W].

### Updates

- D10. A change of the models makes the view update, in the way a change of `@State` does [W].
- D11. Models are `Observable`, and SwiftUI refreshes the view when a fetched instance changes [preserve]. Whether a change of a property that `body` does
  not read also does so is not said.
- D12. SwiftUI calls `update()` before it evaluates `body` [update], so a query has its result when `body` reads it.
- D13. A view that builds its query in its initializer from its inputs gets a new query when the inputs change, and its result changes accordingly [filter].
- D14. The container's `mainContext` saves by itself after changes and at some moments in the life of windows and views [autosave]. The moments are
  not documented, so a probe that depends on saved or unsaved data says which: it turns autosave off, or saves.

## Declarations

- The struct has every member of its page as an entry, and `membersTranscribed` is true. Eight initializers date from iOS 17.0: descriptors, key path, or
  optional key path, each with `transaction` or `animation`, and a `FetchDescriptor` with either. All are declared. `animation` has no default, `transaction` is nil
  by default, so a call that gives neither selects the form with `transaction`.
- `sections` and the sixteen initializers with `sectionBy` date from iOS 27.0, later than the pinned iOS 26.2. They have entries, no probe and no declaration.
- `Query` is `Sendable`, which its isolation to the main actor gives without being written.
- `update()` is declared as the witness of `DynamicProperty`'s requirement, with that requirement's lack of isolation. The page of `Query` does not list it. It is
  public because the language asks that of a public type's witness of a public protocol.
- Two pairs of initializers share a name and differ only in whether the key path's value is optional. A probe checks that `Query(sort: \Model.name)` with a
  `String` selects without ambiguity.
- `@Query` is declared without arguments only; see the gaps file for the macros with arguments. A query with a filter or an order is assigned to the stored
  property in the view's initializer: `_items = Query(filter:sort:)`.

## How to observe

- Mount and count as [ViewCore](../SwiftUI/ViewCore.md), "How to observe", says: hosting controller as root of a window, `ProbeRunLoop` for the turns, one counter per
  `body`. Use only views that the target has (`Color`, `Group`, `ForEach`, conditions).
- Each `body` appends to a log in a probe object what it read: an ordered list of a stable property of each model. Record the results and the count
  together, after: entering the window and layout, the change itself, further turns without a layout call, an explicit layout, and further turns again.
  A view that has come to rest shows the same count in the last two records.
- One in-memory container per case, with a configuration name of its own, autosave off unless the case is about it.
- Without a sort order, record the results as a sorted list, since no page gives their order. Q5 alone records the order itself.
- Give sort keys distinct values unless the case is about ties.
- Do not record identifiers or private type names. Record identity as a Boolean comparison.

## Unspecified: confirm with a probe

Each names the open answers that the records have to tell apart.

### Mounting and the context

- Q1. Under `modelContainer(container)`: whether the environment's `modelContext`, and `_items.modelContext` read in `body`, are each `=== container.mainContext`;
  whether the `container` of each is the one given; and `autosaveEnabled` of the context. Open answers: the main context, or another one.
- Q2. The evaluations of `body` by the end of the first layout, with no stored model and with three: one with the results already there, or one with an
  empty result and another with the models.
- Q3. A container put on the root and another one below it: which models each query gives. An insert and a save in one: the evaluations of both views.
- Q4. `environment(\.modelContext, other)` below `modelContainer(_:)`, where `other` is a second context of the same container that holds an
  unsaved insert: whether the query shows it.

### Results

- Q5. No filter and no order: whether the results are in the order of insertion, for saved and for unsaved models, or unstable over runs.
- Q6. A filter alone; a key path, forward and reverse; two descriptors with ties in the first; an optional key path with nil values: whether nil comes first or
  last in each direction. Compare with `ModelContext.fetch` of the same filter and order.
- Q7. Whether the results include unsaved inserts at mounting, and are the same objects (`===`) as the ones inserted.
- Q8. `wrappedValue` of a query that is in no view: empty, or the process ends. `fetchError` in `body` of a mounted query that has fetched: nil.

### Updates from the same context

For each: the results and the count straight after the change, after turns without layout, and after layout.

- Q9. Insert of a matching model, not saved. Open answers: shown after the next turn, shown only after a save, and evaluated once or twice.
  Then `save()`: whether that evaluates `body` again without a change of the results.
- Q10. Insert of a model that the filter leaves out: whether `body` is evaluated at all.
- Q11. Three inserts in one turn: one evaluation or three. The same inside `transaction(block:)`.
- Q12. Deletion of a shown model, before and after the save: when it leaves the results.
- Q13. A changed property by which a model enters the filter, leaves it, or moves in the order: results and count, before and after a save.
- Q14. A changed property of a shown model that is in neither filter nor order: with `body` reading it and with `body` reading only the number of results. The second
  tells whether the query itself or only the observed property evaluates the view (D11). Also a write of an equal value.
- Q15. `rollback()` after an unsaved insert that was shown, and after an unsaved deletion.
- Q16. Insert and save of a model of another type in the same context: whether the view is evaluated.

### Updates from another context, one writer at a time

- Q17. Another context of the container inserts a matching model and saves, the view's context having no changes: whether the query shows it, after a turn or only after
  a later change. The same for a changed property, a deletion, and an insert that the filter leaves out.
- Q18. The same insert by a `@ModelActor` awaited from a `Task`, as the first app writes: whether results and view follow without a layout call.

### Queries and views

- Q19. Two queries in one view, of two filters on one type, and an insert that matches both: one evaluation or two, and whether any evaluation sees one
  result changed and the other not. Then an insert that matches only one.
- Q20. A parent state goes into the child's initializer, which builds the query with another filter: evaluations of the child, and whether its first evaluation
  after the change has the new result. The same with another order, and with an unrelated parent update that builds an equal query: whether the child is evaluated.
- Q21. After Q20, an insert that matches only the new filter, then one that matches only the old one.
- Q22. The view is taken out by an `if`, a matching model is inserted, and the view is put back: the result of its first evaluation, and no evaluation
  while it was out.
- Q23. `onChange(of:initial:_:)` on the query's array, with an action that writes the array to a parent's state, as the first app writes: the calls and evaluations
  until rest, after mounting and after an insert. It comes to rest since the written state is not an input of the query.
- Q24. A view with `@Query` in a hosting controller without a container: whether it gives an empty result, or the process ends. Record of an end only
  that it happened, with the mounting under an empty container as the bounding case.
- Q25. The container replaced by another one through a parent state: the results of the next evaluation.

### Compile probes

The entries of this area name them; each refers to the symbols in a closure that is not called.

| Probe | Contents |
|---|---|
| `compile_Query_init_descriptor` | `init(_:transaction:)` with and without the transaction, and `init(_:animation:)` |
| `compile_Query_init_animation` | the three forms of filter and order with `animation`: descriptors, key path, optional key path |
| `compile_Query_init_sort_optional_key_path` | the form with `transaction` and a key path to an optional property; and one to a nonoptional property beside it |
| `compile_Query_modelContext` | `modelContext` as `ModelContext`, on the main actor |
| `compile_Query_fetchError` | `fetchError` as `(any Error)?`, on the main actor |
| `compile_conformances_Query` | `Query<Model, [Model]>` passed to parameters constrained to `Sendable` and `SendableMetatype` |
| `compile_Query_update` | `update()` called on a variable of the type |

The remaining entries keep their probes in `SwiftData/FirstAppInventory` and `SwiftUI/FirstAppInventory`.

## Not probed

- A fetch that fails, for D4: no way is known to make a query's fetch fail with an in-memory store without ending the process. The input that would settle
  it is a mounted query whose fetch throws, then one that succeeds.
- The moments of autosave beyond what Q9 shows: an insert with autosave on and records of `hasChanges` after turns, after a layout and after the window is hidden.
- `Scene.modelContainer(_:)` at run time: a launched `WindowGroup` whose root view has a query. `SwiftUI/AppScene` covers launching.

## Probe coverage

The first public set observes Q1–Q25. The hosting-controller probes record the cumulative body log and count at first layout, after turns, and after layout and further turns. The action that copies a query's array into parent state also records its calls separately. The context-identity case leaves the container's default autosave setting in place without writing data. Except for that case, store-backed probes disable autosave and save explicitly where needed. The two unmounted cases ask whether the call or mount ends the process; the empty mounted container provides the bounding case.

The holdout set samples the same behaviors with different data: initial populated results, reverse ordering, filter-only results, matching insertion, visible deletion, entry into a filter after a property change, rollback of insertion, a saved insertion from another context, a rebuilt sort order, and simultaneous updates to two queries in one view. See `conformance/holdout/` for that set. No oracle results have been recorded yet.
