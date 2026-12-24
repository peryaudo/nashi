<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftData/Query

Spec memo for `Query` and `@Query` in a view under `modelContainer(_:)`: the results for a filter and a sort order, and when the view is
evaluated again. The store is [Store](Store.md), evaluation and environment are [ViewCore](../SwiftUI/ViewCore.md), updates from
outside a view are [Updates](../SwiftUI/Updates.md). What is left out is in [the gaps file](../../known-gaps/SwiftData/Query.md).

The public oracle observations are summarized below.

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
- `@Query` with arguments is [ContainersAndQueries](ContainersAndQueries.md); its expansion passes them to the initializer of the same labels.

## How to observe

- Mount and count as [ViewCore](../SwiftUI/ViewCore.md), "How to observe", says: hosting controller as root of a window, `ProbeRunLoop` for the turns, one counter per
  `body`. Use only views that the target has (`Color`, `Group`, `ForEach`, conditions).
- Each `body` appends to a log in a probe object what it read: an ordered list of a stable property of each model. Record the results and the count
  together, after: entering the window and layout, the change itself, further turns without a layout call, an explicit layout, and further turns again.
  A view that has come to rest shows the same count in the last two records.
- One in-memory container per case, with a configuration name of its own, autosave off unless the case is about it.
- Without a sort order, record the results as a sorted list, since no page gives their order. The three membership replacement probes record only the latest evaluated membership at each settled phase, with nil distinguishing an unevaluated view from an empty result.
- Give sort keys distinct values unless the case is about ties.
- Do not record identifiers or private type names. Record identity as a Boolean comparison.

## Oracle observations

The following answers refer to the public goldens in `SwiftData/Query` by probe name.

- Q1: `context_identity` records the container's main context for both environment and query, with autosave on. This decides D7 in favor of [preserve].
- Q2: `initial_empty` and `initial_populated` each evaluate once, with the final results already present.
- Q3: `nested_containers` records independent results and two additional outer evaluations after insert and save, with no inner evaluation.
- Q4: `environment_context_override` shows the override's pending insertion on the first evaluation and again on the next turn.
- Q5: Three oracle runs of `unordered_results` disagreed. It was discarded and replaced by `unordered_membership`, which records sorted membership before and after save. The golden for `unordered_membership` records all three inserted models (sorted labels `1`, `2`, `3`) both before save and after settling.
- Q6: `filter_only`, `key_path_forward`, `key_path_reverse`, and `descriptor_ties` show the requested filtering and ordering. `optional_forward` and `optional_reverse` place nil first and last respectively.
- Q7: `pending_identity` shows the pending model on both initial evaluations, identical to the inserted object.
- Q8: `unmounted_value` gives an empty array. `fetch_error_success` records nil errors on both initial evaluations.
- Q9: `insert_matching` evaluates once after insertion and twice more after saving, with unchanged results on the latter evaluations.
- Q10: `insert_excluded` evaluates once despite unchanged membership.
- Q11: `insert_coalescing` evaluates once for three inserts, and `insert_transaction` evaluates twice for the transaction.
- Q12: `delete_visible` removes the model before saving, with one evaluation at deletion and one at save. A query with rows left is
  evaluated twice at the save ([ContainersAndQueries](ContainersAndQueries.md#oracle-observations)).
- Q13: `property_enters`, `property_leaves`, and `property_reorders` evaluate once with altered membership or ordering before save, then twice with the same results after save.
- Q14: `property_read` and `property_equal` evaluate twice after the write and twice after save. `property_unread` evaluates once after each.
- Q15: `rollback_insert` and `rollback_delete` each show the pending change on the next turn and reverse it on rollback with one more evaluation.
- Q16: `other_model_insert` evaluates twice after insertion and save of the other model type, with unchanged results.
- Q17: `remote_insert`, `remote_property`, and `remote_excluded` show two evaluations after remote save with the updated results. `remote_delete` was discarded after three disagreeing oracle runs. `remote_delete_membership` records initial and settled membership after the other context deletes and saves, and its golden records `["original"]` initially and an empty result after settling.
- Q18: `actor_insert` shows the saved model with two additional evaluations already by the time the awaited writer completes.
- Q19: `two_queries` evaluates once per insert, with both results current on each evaluation.
- Q20: `rebuild_equal`, `rebuild_filter`, and `rebuild_order` each evaluate once after reconstruction with the new result already present.
- Q21: `rebuild_membership` evaluates once per subsequent insert, even when the rebuilt filter excludes it. Its pending matching insertion precedes the saved model with an equal sort key.
- Q22: `remount` records no evaluation while removed and one with the latest results on remount.
- Q23: `on_change_parent_state` records three initial query-view evaluations and two parent-output evaluations, then two and one more respectively after insertion.
- Q24: `without_container` records an empty result in one evaluation. `default_context_facts` records one evaluation with identical environment and query contexts, stable identities on repeated reads, empty schemas, autosave enabled on both, and nil fetch error.
- Q25: `replace_container` records two evaluations with the replacement container's data.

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

## Delivery order around an awaited writer

A view starts a task that awaits a `@ModelActor` inserting two models and saving, then sets a `@State` flag. The body sees the two results
before the flag: the logged pairs of flag and result count are false 0, false 2, true 2 (`delivery_after_actor_flag`, `_flag_detached`), with
the actor made on or off the main actor. A searchable `List` mounted by the flag first appears with two rows, followed by each row's appearance
(`delivery_after_actor_search_list`, `_search_list_detached`). A query's view hands the rows on in `onChange` before the awaited writer returns, too
([LaunchOrderApp's log](../SwiftUI/SearchableField.md#the-launch-of-a-list-that-is-loaded-written-and-then-queried)). The target delivers a save made off
the main thread by a block of the main queue, which runs before the awaiting task resumes.

## Probe coverage

The first public set observes Q1–Q25. The hosting-controller probes record the cumulative body log and count at first layout, after turns, and after layout and further turns. The action that copies a query's array into parent state also records its calls separately. The context-identity case leaves the container's default autosave setting in place without writing data. Except for that case, store-backed probes disable autosave and save explicitly where needed. The two unmounted cases ask whether the call or mount ends the process; the empty mounted container provides the bounding case.

The holdout set samples the same behaviors with different data: initial populated results, reverse ordering, filter-only results, matching insertion, visible deletion, entry into a filter after a property change, rollback of insertion, a saved insertion from another context, a rebuilt sort order, and simultaneous updates to two queries in one view. See `conformance/holdout/` for that set. The public results above are drawn from the recorded goldens.

## First review observations

- `string_key_path_order` extends Q6. Key-path queries use Swift string ordering for the recorded mixed-case, accented and embedded-number keys, in both directions. The nil optional key precedes all others forward and follows them in reverse. The corresponding default `SortDescriptor` fetch instead records natural collation (for example, `item 2` precedes `item 10` forward). Query key-path sorting therefore differs from the corresponding fetch sort descriptor.
- `saved_pending_ties` extends Q6 and Q21 with one saved and one pending equal sort key in both directions and optional and descriptor-array forms, before and after saving. Three oracle runs disagreed, so the probe was discarded. Its replacement, `saved_pending_membership`, records sorted membership in all six query forms and both direct fetch directions before and after save. The golden for `saved_pending_membership` records both models (`pending` and `saved`, sorted by label) in every query and direct fetch before save and after settling. Tie order beyond Q21 and intermediate evaluation history remain open.
- `default_context_facts` settles the default-context facts in Q24. The oracle did not record identity with the fallback container's main context or its save timing.
