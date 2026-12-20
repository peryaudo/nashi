<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Updates

Spec memo for state changes that come from outside a view's `body`: `onAppear`, `onChange`, `onReceive`, a main-actor `Task`,
`equatable()`, `EnvironmentalModifier`, and `modifier(_:)` with a modifier that holds state.
Evaluation, identity, state, environment and preferences in general are in [ViewCore](ViewCore.md); its goldens are cited here
where they bear on a question. What is left out is in [the gaps file](../../known-gaps/SwiftUI/Updates.md).

The public oracle observations are now available. The observations used by the implementation are summarized below.

## Scope

Views of ordinary size whose updates come to rest. An action that writes state counts as coming to rest when the writes stop by
themselves after a few passes. Feedback that does not stop and degenerate input get at most the probes of the first review round; they
are named in the gaps file. The set of probes closes after the second review round.

## Sources

Read 2026-12-20, at most one page per second. `S` stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [appear] | S/view/onappear(perform:) |
| [disappear] | S/view/ondisappear(perform:) |
| [change2] | S/view/onchange(of:initial:_:)-4psgg (action with the old and the new value) |
| [change0] | S/view/onchange(of:initial:_:)-8wgw9 (action without parameters) |
| [change1] | S/view/onchange(of:perform:) (action with the new value, deprecated in iOS 17.0) |
| [receive] | S/view/onreceive(_:perform:) |
| [equatable] [EqV] | S/view/equatable(), S/equatableview |
| [EqV.init] [EqV.content] | S/equatableview/init(content:), S/equatableview/content |
| [modifier] [VM] | S/view/modifier(_:), S/viewmodifier |
| [EnvM] [resolve] [Resolved] | S/environmentalmodifier, S/environmentalmodifier/resolve(in:), S/environmentalmodifier/resolvedmodifier |
| [fundamentals] | S/view-fundamentals (index, for the names of the `task` modifiers) |

## Documented behavior

### Appearance

- D1. `onAppear` adds an action that runs before the view appears. The moment depends on the kind of view, but the action
  has finished before the first frame is shown [appear].
- D2. `onDisappear` adds an action that runs after the view has disappeared, at a moment that depends on the kind of view [disappear].
- D3. For both, a nil action has no effect [appear] [disappear].

### Change of a value

- D4. `onChange` runs its action when the watched value changes. The value is `Equatable` and may come from anywhere, for
  instance from the environment or a binding [change2] [change0].
- D5. `initial` says whether the action also runs when the view first appears; its default is false [change2] [change0].
- D6. The action that runs is the closure built together with the new value, so what it captures is as of the new value.
  One form gets the old and the new value, one gets nothing [change2] [change0]. The pages do not say what the first form
  gets as the old value when it runs because of `initial`.
- D7. The deprecated form gets the new value only and has no `initial`. Its page tells the caller to capture the value in order to have the old
  one [change1]. This suggests that the closure that runs is the one built with the old value, unlike D6; the page does not say so outright.
- D8. The system may run the action on the main actor [change2] [change0] [change1].

### Values from a publisher

- D9. `onReceive` subscribes to a publisher that never fails and runs the action with each value it emits [receive].
  The page says nothing on when the subscription begins and ends, or on which thread the action runs.

### Equatable views

- D10. `EquatableView` compares its view with the previous one and does not update the child when the two are equal
  [EqV]. `equatable()` wraps a view in it [equatable]. The type gives access to the wrapped view [EqV.content] and can be made directly [EqV.init].

### Modifiers

- D11. `modifier(_:)` joins a view and a modifier into a new view, a `ModifiedContent` [modifier]. A modifier applies to a view
  or to another modifier [VM].
- D12. An `EnvironmentalModifier` is turned into a concrete modifier in an environment before it is used [EnvM]. `resolve(in:)` gets the
  environment and returns a value of `ResolvedModifier`, itself a `ViewModifier` [resolve] [Resolved]. The type has no `body` of its own: `Body` is `Never` [EnvM].
- State inside a modifier is not mentioned on these pages. `ViewCore/modifier_update_inputs` records that it persists, and which changes
  evaluate the modifier's `body`; `ViewCore/optional_stateful_modifier_preference` records fresh state after removal and reinsertion.

### Tasks

- No page read here describes a `Task` that writes state; it is an ordinary state write (ViewCore, D12 and D14) made on the main actor.
  `ViewCore/task_from_body` and `ViewCore/task_child_geometry_layout` record tasks started during evaluation. Tasks started from an action, or from
  outside the view, are U17 to U19.

## Declarations

- `EquatableView` now has every member that its page lists: `init(content:)`, `content` and the conformance to `View`. Its `Body` is `Never`
  ([WitnessInventory](WitnessInventory.md)).
- `EnvironmentalModifier` was already whole.
- `onChange(of:initial:_:)` has two overloads under one name. The one whose action has no parameters is added here. A call with a closure that takes
  no parameter selects it, a closure with two selects the other, and a closure with one selects the deprecated form.
- `EquatableView` and `EnvironmentalModifier` are filed under this area. The modifiers of `View` are under `SwiftUI/View`, which is not transcribed whole
  and is not a target area; their behavior as this memo describes it stays with this area.

## How to observe

- Mount and count as [ViewCore](ViewCore.md), "How to observe", says: hosting controller as root of a window, `ProbeRunLoop` for the turns,
  one counter per `body`, frames from a `GeometryReader` around `Color.clear` with a `PreferenceKey`.
- Use only what the target has: `Color`, `Group`, `ForEach`, conditions, `GeometryReader`. The stacks, `frame`, `padding`,
  `Text`, `background` and `overlay` trap.
- Keep one ordered log in a probe object. Each `body`, `resolve(in:)`, `==`, action and preference delivery appends a short name, and the value it got.
  The log answers questions of order; counts alone do not.
- Record after each of: construction, entering the window, explicit layout, and further turns. For a step that changes
  something, record straight after the write, after layout and after further turns. A step without explicit layout shows whether the update comes by itself.
- `onReceive` gets a `PassthroughSubject` or `CurrentValueSubject` that the probe object holds. Count subscriptions and cancellations with
  `handleEvents(receiveSubscription:receiveCancel:)`.
- Wait for a `Task` by turning the run loop until it sets a flag, with a bound on the turns. Record the flag.
- Display the state by the key or the number of the collected frames, so that a wrong state also gives a wrong frame record.

## Questions for the oracle

Questions and their original inputs are retained below. Observed answers used by the implementation follow.

### `onAppear` and `onDisappear`

- U1. When the action runs: on entering the window, inside `layoutIfNeeded()`, or in a later turn. And its place in the log relative to the first
  `body`, the first preference delivery and the controller's `viewDidAppear`.
- U2. The order for a parent, a child and two siblings that each have the action: outside in, inside out, or view order. And of two `onAppear` on one view.
- U3. An action that writes state: the number of `body` evaluations by the time layout returns, and whether the first delivered
  frames show the old or the new state.
- U4. The action on a `Group` of two and on a `ForEach` of three: once, or once for each member. On an `EmptyView`, and on a false `if`: whether it runs.
- U5. Whether it runs again after: an unrelated update (expected not), taking the view out by an `if` and putting it back,
  a changed `id(_:)`, and a new element in a `ForEach` (for the new one only, or for all).
- U6. `onDisappear` when an `if` takes the view out: whether it runs during the layout or later, and its order with the `onAppear` of the
  view that replaces it. Whether a nil action changes anything in the log or the frames.

### `onChange`

- U7. With `initial: false`, whether the action stays silent at first appearance. With `initial: true`, what the two-value form gets as old value
  (the same value twice is one open answer), and its order with an `onAppear` on the same view, in both orders of writing.
- U8. After one change: the number of calls, the values, and the place of the action relative to the owner's `body`, the child's `body` and the
  preference delivery.
- U9. Which closure runs. The view captures a second value that changes in the same step as the watched one, then alone. The two-value and the
  no-parameter form should see the second value as of the new one (D6). For the deprecated form compare: the captured value may be the old or the new (D7).
- U10. Two writes before one layout, 1 to 2 to 3: one call with (1, 3), or two. And 1 to 2 to 1: none, or some. And a write of an equal value: none.
- U11. An action that writes another state, and one that clamps the watched value once (writes 10 when it sees more than 10): evaluations, calls
  and values when layout returns and after further turns. Both come to rest.
- U12. The watched value from a `@Binding`, from `@Environment`, and from a plain input of a child. A type whose `==` ignores one
  field: whether the action runs when only that field changes, and which old value comes with the next real change.
- U13. Two `onChange` on one view for one value, and one on the parent with one on the child: their order.

### `onReceive`

- U14. When the subscription is made, relative to the first `body` and to `onAppear`. Whether a `CurrentValueSubject`'s value at that moment is
  delivered, and whether a value sent before mounting by a `PassthroughSubject` is lost.
- U15. Whether the action runs inside `send`, or later. The evaluations and frames after one value that it stores into a state, and after three
  values in one turn (three calls and one evaluation is one open answer). An equal value: the action runs, and whether `body` does.
- U16. The subscriptions and cancellations over: an unrelated update with the same stored subject; a publisher rebuilt in each `body`
  (`subject.map { ... }`); another subject put in its place; removal by an `if`. Which closure runs after an update changed a captured value.
  After another subject took the place of the first, whether a value sent by the first still arrives.

### A `Task` on the main actor

- U17. A `Task` started in `onAppear` that writes state: whether it runs after the first layout has returned; evaluations and frames, without
  any explicit layout afterwards.
- U18. A `Task` started by the probe, outside any view, that writes through a stored closure or binding: the same record. Two writes with no suspension
  between them, and two with `Task.yield()` between: one evaluation or two, with the values seen.
- U19. A write after an `await` of a value from a detached task, and a write after the view was taken out: whether it is harmless.

### `equatable()` and `EquatableView`

- U20. A child whose `==` ignores one stored field, under a parent that updates: evaluations for a change of the ignored field, of the compared
  field, and of neither, with and without `equatable()`. `ViewCore/equatable_child_ignored_input` records for the plain child one evaluation at the first
  ignored change and none later. Whether the wrapped child skips the first one as well tells the modifier's effect apart from the plain one.
- U21. How often `==` is called at mounting and at each update, and with the values in which order (old on the left or on the right).
- U22. After a skipped update, which value the child shows when its own `@State` then changes: the last one compared equal, or the one it was last
  evaluated with. And whether the next comparison is against the skipped value or against the evaluated one; a type whose `==` allows a
  difference of 1, updated 0, 1, 2, tells the two apart.
- U23. A change of the child's own state or of an environment value that it reads: evaluated in spite of equality.
- U24. A child holding only trivially copyable fields, and one holding a `String`: whether U20 differs.
- U25. `EquatableView(content:)` beside `equatable()`: the same counts. Reading and replacing `content` on a value that is not mounted.

### `EnvironmentalModifier`

- U26. How often `resolve(in:)` runs at mounting and at each of: an unrelated parent update, a changed stored input of the modifier, a changed environment
  value that it reads, and a changed value that it does not read. Whether it runs again only for values it read.
- U27. The environment it sees: the value set by an `environment(_:_:)` inside of it, and by one outside of it.
- U28. The evaluations of the resolved modifier's `body` in the steps of U26, also where `resolve(in:)` returns an equal value.
- U29. State in the resolved modifier: whether it persists over an environment change that gives a new resolved value.
- U30. A resolved modifier that sets another environment value for the content: whether the content reads it.

### A modifier that holds state

- U31. A modifier with `@State`, `onAppear` and `onReceive` in its own `body`, as the first app writes them: evaluations of modifier and content, and the frames,
  after a value arrives. Whether the content is evaluated although only the modifier's state changed
  (`ViewCore/modifier_stored_content` records that a leaf content is not).
- U32. The same modifier value applied to two views, and twice to one view: separate state in each place, and the order of their actions.
- U33. A modifier that passes its state to the content through `environment(_:_:)`, and one that hands out `$state` as a binding: the evaluations of
  the content's readers.
- U34. A modifier with an `@Environment` field under a changing value: evaluations.

## Not probed

- `onReceive` with a publisher that sends from a background queue. The inputs that would settle it: a subject sent to from a `DispatchQueue`; record whether the
  action's thread is the main one, whether the process goes on, and the value shown after further turns.
- A publisher that completes: whether a later change of the publisher in `body` subscribes again.
- `onAppear` and `onDisappear` when the hosting controller is covered, its window is hidden, or it is taken out of the window.

## Probe coverage

The public observations below use the mounted hosting controller, ordered events, body counts,
geometry preferences and structural snapshots. The compile probes check the new signatures for
`EquatableView` and the zero-argument overload of `onChange`; the existing inventory compile
probes cover the other declared signatures. The content replacement probe observes an unmounted
`EquatableView` value.

| Questions | Public observations |
|---|---|
| U1–U6 | `appear_mount_order`, `appear_nested_order`, `appear_two_actions`, `appear_writes_state`, `appear_group_and_empty`, `appear_foreach_members`, `appear_dynamic_collection`, `appear_identity`, `disappear_replacement`, `appearance_nil_actions`, `disappear_multiple_members`, `appearance_empty_group_transitions` |
| U7–U13 | `change_initial_false`, `change_initial_order`, `change_captures`, `change_coalescing`, `change_clamps`, `change_writes_other`, `change_external_inputs`, `change_custom_equality`, `change_order`, `change_parent_child_order` |
| U14–U16 | `receive_current_value`, `receive_passthrough_mount`, `receive_state_assignments`, `receive_stored_publisher`, `receive_rebuilt_publisher`, `receive_changed_publisher`, `receive_from_update_actions` |
| U17–U19 | `task_started_by_appearance`, `task_external_writes`, `task_external_yield`, `task_detached_result`, `task_write_after_removal` |
| U20–U25 | `equatable_wrapped_inputs`, `equatable_plain_inputs`, `equatable_direct_wrapper`, `equatable_comparison_baseline`, `equatable_environment_update`, `equatable_value_fields`, `equatable_string_fields`, `equatable_content_replacement`, `equatable_wrapped_unchanged_stateful`, `equatable_wrapped_unchanged_stateless`, `equatable_plain_unchanged_stateful`, `equatable_plain_unchanged_stateless` |
| U26–U30 | `environmental_resolution_inputs`, `environmental_modifier_scope`, `environmental_equal_result` |
| U31–U34 | `modifier_receive_state`, `modifier_state_separate_instances`, `modifier_state_environment`, `modifier_state_binding` |

The holdout set in this area exercises appearance and conditional replacement, capturing a second
value in change closures, bounded change feedback and coalescing, publisher delivery batches,
external task writes, equality-filtered updates, environmental resolution and stateful modifiers.
These are alternate inputs to the respective public observations above. Public oracle answers are available.

## Observed answers

- U1, U3: `appear_mount_order` and `appear_writes_state` show preferences before appearance,
  controller appearance after layout, and a state write producing another evaluation before layout returns.
- U2: `appear_two_actions` records inner then outer actions. `appear_nested_order` records parent,
  second sibling, first sibling.
- U4: `appear_group_and_empty` records one group action and no empty action.
- U6: `disappear_replacement` records the replacement preference, new appearance, then old disappearance.
- U7: `change_initial_order` records identical old and new values for initial calls.
- U8, U13: `change_order` and `change_parent_child_order` record preference delivery before the change
  actions, with inner or child action before outer or parent.
- U9: `change_captures` records new captures for the two-value and zero-argument forms and previous
  captures for the deprecated form. `change_custom_equality` records the ignored field from the last equal update as the old value on the next unequal change.
- U14, U15: `receive_current_value` records subscription after leaf evaluation, initial delivery after
  appearance, and later delivery inside the send.
- U16: `receive_stored_publisher` records a retained subscription and refreshed action capture, and
  cancellation after removal preferences. `receive_rebuilt_publisher` records cancellation and
  resubscription on an update. The target keeps an identity-bearing box for a type-erased publisher so copies of a stored publisher retain subscription identity.
- U20–U24: `equatable_wrapped_inputs` records evaluation on the first ignored input change without a comparison, then comparisons with the previous input on the left. An unequal update records two comparisons; an equal update records one and leaves the child unchanged. `equatable_value_fields` and `equatable_string_fields` record changed frames on the initial ignored-field update. `equatable_comparison_baseline` records an equal comparison against the previously evaluated
  input, followed by a child state write evaluating that previously evaluated input.
- U26, U29: `environmental_resolution_inputs` records resolution when the modifier input or environment
  changes, a second resolution after initial preference delivery, and preservation of resolved modifier state across a changed resolution. `environmental_equal_result` records a changed resolution input with no resolved body evaluation when the result stays equal.

- U17: `task_started_by_appearance` records task-driven evaluation and frames without another explicit layout.
  The oracle's task finishes before controller appearance, a timing difference on the target recorded in the gaps file.
- U31–U34: `modifier_receive_state` records leaf evaluation before modifier evaluation on initial layout,
  and the modified marker updates without reevaluating the leaf after publisher delivery. The target has the
  initial ordering difference recorded in the gaps file. `modifier_state_separate_instances` records separate
  state and five equally sized frame slots for the nested modifiers; `modifier_state_environment` and
  `modifier_state_binding` record updates through the modifier's environment and binding.

## First review additions

- U5: the existing `appear_foreach_members` golden records root updates without changes to the
  constant-range membership. `appear_dynamic_collection` uses an array with explicit IDs and
  records member and collection appearance/disappearance, body counts, and frames after appending,
  inserting, and removing an ID.
- U20: the four `equatable_*_unchanged_*` public probes change only a parent state value, twice.
  They observe equality calls and body evaluations for wrapped and plain children, each with
  and without child state, while all child inputs remain constant.

The oracle records one collection appearance when mounted, then a member appearance for
each appended or inserted ID and a member disappearance for the removed ID, following the
updated preference delivery (`appear_dynamic_collection`). Existing member bodies remain
unevaluated during these membership changes.

All four unchanged-child probes (`equatable_plain_unchanged_stateful`,
`equatable_plain_unchanged_stateless`, `equatable_wrapped_unchanged_stateful`,
`equatable_wrapped_unchanged_stateless`) record neither a child body evaluation nor a
call to equality on the first unrelated parent update. The second unrelated parent
update records one call to equality and no child body evaluation. This also applies
to children holding State. The target compares the stored fields on the first
input comparison, using the initial inputs of mounted dynamic properties rather
than their storage identities.

## Second review additions

- U6: `disappear_multiple_members` removes two nonadjacent IDs in one update and then removes
  the collection containing the three remaining members. The ordered action log distinguishes
  sibling disappearance order and the collection action's position relative to member actions.
- U4–U6: `appearance_empty_group_transitions` retains the appearance modifier while its conditional
  content goes from empty to visible to empty to visible. It records both actions, evaluation
  counts and frame keys at each step.
- U14–U16: `receive_from_update_actions` sends a value in `onAppear` and subsequent values in
  `onChange`. The ordered log brackets each send and records delivery and evaluation; frame
  preferences distinguish the displayed state before and after layout.

The oracle records the disappearance of two removed siblings in reverse member
order, after preference delivery (`disappear_multiple_members`). Removal of the
whole collection records the surviving member actions in an order different
from reverse member order, followed by the collection action. The target
retains the mounted member order and retires children in reverse order before
their parent. The exact traversal order of a removed collection remains open.

`appearance_empty_group_transitions` records no initial appearance when the
group has no visible content, appearance on the first insertion, disappearance
when it becomes empty, and a fresh appearance on reinsertion. Each action follows
the corresponding frame preference.

`receive_from_update_actions` records both appearance and change actions
returning from their sends before publisher delivery. Delivery then writes
state and another evaluation and preference occur before layout returns.
This differs from the immediate delivery of sends outside layout observed in
`receive_state_assignments`. The target queues publisher deliveries that arrive
during rendering and processes them after the current layout's actions, before
the next render pass.

## Remaining answers from the recorded goldens

Each line states what the named golden records; `a, b` is the order in the log.

- U5: a changed `id(_:)` evaluates the leaf again and runs the appearance action for the new identity; an unrelated
  update does not run it. The frame preference, whose value is unchanged, is not delivered again (`appear_identity`).
- U6: nil actions add nothing to the log, and the view is replaced and put back as without them (`appearance_nil_actions`).
- U7: with `initial: false` the action is silent at first appearance, and one change gives one call with old and new value (`change_initial_false`).
- U10: writes 2 then 3 from 1 before one layout give one evaluation and one call (1, 3). Writes 4 then 3 from 3 evaluate the
  owner once, but neither the leaf nor the action. A write of the equal value evaluates nothing (`change_coalescing`).
- U11: an action that clamps 15 to 10 gives two whole passes within one layout, each of owner, leaf, preference, action: calls
  (1, 15), then (15, 10) (`change_clamps`). An action that writes another state evaluates the owner twice, and the leaf and the
  preference once, with the final value (`change_writes_other`). Further turns add nothing in either.
- U12: a change through a `@Binding`, an environment value and a plain input each runs its action once, after the preference. When
  the last two change together, the inner modifier's action is first (`change_external_inputs`).
- U14: a value that a `PassthroughSubject` sent before mounting is lost. The subscription follows the leaf's evaluation and
  precedes the first preference delivery and the appearance action (`receive_passthrough_mount`).
- U15: outside layout the action runs inside `send`. Three values in one turn give three calls and one evaluation with the last. An
  equal value runs the action and evaluates nothing (`receive_state_assignments`).
- U16: another publisher in the same place cancels the first subscription, then makes the new one. A value that the first sends later
  does not arrive; one of the second does, with the new capture. After removal nothing arrives (`receive_changed_publisher`).
- U18: without an explicit layout, two writes in a row in a task give one evaluation with the last value
  (`task_external_writes`); with `Task.yield()` between them, one for each value (`task_external_yield`).
- U19: a write after an awaited detached result gives one evaluation (`task_detached_result`). A write to the state of a removed view
  evaluates nothing, and the view has its initial state when it is put back (`task_write_after_removal`).
- U20, U21: the plain child is evaluated and left out at the same steps as the wrapped one. An unequal update compares once for the plain
  child and twice for the wrapped one (`equatable_plain_inputs`, `equatable_wrapped_inputs`).
- U23: the child's own state write evaluates it without a comparison and without the parent (`equatable_environment_update`,
  `equatable_wrapped_inputs`). The first environment change evaluates it, also without a comparison (`equatable_environment_update`).
- U25: `EquatableView(content:)` gives the same record as `equatable()` in every step (`equatable_direct_wrapper`,
  `equatable_wrapped_inputs`). `content` can be replaced on an unmounted value (`equatable_content_replacement`).
- U26, U28: an update that changes neither the modifier's input nor the environment does not resolve. A changed environment value that
  `resolve(in:)` does not read resolves again all the same; the result is unchanged, and neither the resolved `body` nor the content is
  evaluated. A state write in the resolved modifier evaluates its `body` without resolving, and without evaluating the content
  (`environmental_resolution_inputs`).
- U27: `resolve(in:)` sees the value set outside of the modifier, not the one set inside of it (`environmental_modifier_scope`).
- U30: the content reads the environment value that the resolved modifier sets (`environmental_modifier_scope`).
