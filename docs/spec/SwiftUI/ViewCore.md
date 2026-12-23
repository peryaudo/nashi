<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ViewCore

Spec memo for the core of SwiftUI: how a view's `body` is evaluated and evaluated again, builders, identity, state,
bindings, the environment, the preferences and geometry that the probes read, and the hosting controller.
Declarations and their conformances are in [FirstAppInventory](FirstAppInventory.md),
[SignatureTypesInventory](SignatureTypesInventory.md) and [WitnessInventory](WitnessInventory.md), with the compile goldens
they cite; this memo adds behavior. What is left out is in [the gaps file](../../known-gaps/SwiftUI/ViewCore.md).

The public ViewCore goldens now record the observations below. Documented behavior remains an own-words summary of the cited pages.

## Scope

What must match is the behavior of views whose updates come to rest: composition, identity, environment, state and bindings with the
re-evaluation of `body`, and the frames under the hosting controller.

Feedback that does not come to rest, the traits of the mounted hosting controller and dynamic properties that cannot change
have the rules under "Rules beyond views at rest". Equality and hashing of colors is left to later work. What is still not
matched is listed in [the gaps file](../../known-gaps/SwiftUI/ViewCore.md).

## Sources

Read 2026-12-20, one page at a time, at most one per second. `S` stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [View] [body] | S/view, S/view/body-8kl5o |
| [VM] [VM.body] | S/viewmodifier, S/viewmodifier/body(content:) |
| [VB] [if] [either] | S/viewbuilder, S/viewbuilder/buildif(_:), S/viewbuilder/buildeither(first:) |
| [Empty] [Any] [Tuple] | S/emptyview, S/anyview, S/tupleview |
| [MC] | S/modifiedcontent, S/modifiedcontent/init(content:modifier:) |
| [Group] | S/group, S/group/init(content:) |
| [FE] [FE.id] [FE.range] | S/foreach, S/foreach/init(_:content:)-6if9a, S/foreach/init(_:content:)-ktgx |
| [State] [State.init] [State.nil] | S/state, S/state/init(wrappedvalue:), S/state/init() |
| [managing] | S/managing-user-interface-state |
| [Binding] [B.value] [B.getset] | S/binding, S/binding/wrappedvalue, S/binding/init(get:set:) |
| [B.optional] [B.unwrap] [B.hashable] | S/binding/init(_:)-6krsi, S/binding/init(_:)-5z9t9, S/binding/init(_:) |
| [DP] | S/dynamicproperty, S/dynamicproperty/update() |
| [Env] [EV] [EK] | S/environment, S/environmentvalues, S/environmentkey |
| [env] [transformEnv] [Entry] | S/view/environment(_:_:), S/view/transformenvironment(_:transform:), S/entry() |
| [PK] [PK.default] [PK.reduce] [PK.nil] | S/preferencekey, S/preferencekey/defaultvalue, S/preferencekey/reduce(value:nextvalue:), S/preferencekey/defaultvalue-23qgw |
| [pref] [onPref] | S/view/preference(key:value:), S/view/onpreferencechange(_:perform:) |
| [GR] [GP] [frame] | S/geometryreader, S/geometryproxy, S/geometryproxy/frame(in:) and -4d7dw |
| [CS] [CSP] | S/coordinatespace, S/coordinatespaceprotocol, with their members and the two structures |
| [id] | S/view/id(_:) |
| [HC] | S/uihostingcontroller, with the member pages that the entries cite |
| [W10022] | https://developer.apple.com/videos/play/wwdc2021/10022/ (transcript, "Demystify SwiftUI") |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2): they write `ContentBuilder` for `ViewBuilder`,
and make `@State` a macro from Xcode 27 [State]. The pinned form, the property wrapper and `ViewBuilder`, is the one specified.

## Documented behavior

### Views and modifiers

- D1. A custom view gives its content in `body`, made of built-in views and other custom views [View] [body].
- D2. A modifier wraps the view it is called on in another view [View]. In `body(content:)` of a `ViewModifier` the argument stands for
  the view being modified [VM.body].
- D3. `ModifiedContent` of a view and a view modifier is a view [MC].
- D4. `EmptyView` has no content [Empty].
- D5. `Group` collects views without affecting their layout; a modifier on the group applies to every member and not to the
  group as one [Group].
- D6. A condition without `else` gives optional content, present only while the condition is true [if]. A condition with two branches, and a
  `switch`, go through `buildEither` [either].
- D7. When the type of view inside an `AnyView` changes, the old hierarchy is destroyed and a new one is made [Any].

### Identity

- D8. Every view has an identity, given explicitly or by its type and place in the hierarchy. The two branches of a condition have different
  identities even where they hold the same type of view [W10022].
- D9. State storage is made with the initial value when an identity first appears, kept while the identity lasts, and
  made afresh from the initial value when the identity changes [W10022]. Each place in the hierarchy has its own [State.init].
- D10. `ForEach` identifies a view by the element's `id`, or by the key path given. An element whose `id` changes
  loses its state [FE.id]. With a `Range<Int>` the offset is the identity and only the first value of the range is read [FE.range] [W10022].
- D11. When the value given to `id(_:)` changes, the view's identity, and so its state, is reset [id].

### State, bindings and evaluation

- D12. When state changes, SwiftUI updates the parts of the hierarchy that depend on it [State] [managing]. State, bindings and
  environment values form dependencies; a change invalidates only the dependent views [W10022].
- D13. The projected value of a state is a binding to its storage [State]. `State.init()` starts at nil [State.nil].
- D14. Through a binding the new value can be read at once, while views are updated later [B.value].
- D15. `constant(_:)` gives a binding whose value does not change [Binding]. The getter and setter form calls the closures [B.getset].
- D16. `Binding` projects to an optional [B.optional] and to `AnyHashable` [B.hashable]. The failable form gives nil when
  the base holds nil; its binding unwraps by force, so reading it after the base became nil ends the process [B.unwrap].
- D17. `DynamicProperty.update()` is called before `body` is evaluated [DP]. On the target the default implementation, for a type that does not
  write its own, has an empty body: the engine refreshes the nested `State` and `Environment` fields itself. The page states no effect of the default.

### Environment

- D18. `environment(_:_:)` sets a value for the modified view and its descendants, down to where another such modifier sets the same
  value [EV] [env]. `transformEnvironment` changes the inherited value with a closure [transformEnv].
- D19. A key's `defaultValue` is read where nothing is set [EK]. A property on `EnvironmentValues` reads and writes through the
  subscript; `@Entry` makes the key and the property [EK] [Entry].
- D20. `@Environment` reads a value and cannot set it. When the value changes, the parts of the view that depend on it are updated [Env].

### Preferences and geometry, as far as the probes use them

- D21. A view without an explicit value produces the key's default. Values of siblings are combined with `reduce`, in the order of the view
  tree [PK.default] [PK.reduce]. Reducing with the default must leave the value unchanged [PK.default]. A value type that can
  be nil has nil as default [PK.nil].
- D22. `onPreferenceChange` calls its action with the new value when the value changes [onPref].
- D23. `GeometryReader` gives its content the container's size and coordinate space, and offers its parent a flexible size [GR].
  `frame(in:)` is the container's bounds converted to the given space [frame]. `.global` is the space at the root of the view
  hierarchy, `.local` that of the view [CSP].

### Hosting controller

- D24. `UIHostingController` is a `UIViewController` that manages a SwiftUI hierarchy; `rootView` can be replaced later [HC].
- D25. The default `init(coder:)` raises an exception. A subclass overrides it and calls `init(coder:rootView:)` [HC].
- D26. A subclass that overrides an appearance callback must call `super` [HC]. The class is therefore declared `open`.
- D27. `sizeThatFits(in:)` gives the size that fits the root view best for a proposal [HC].

## Declarations

- `View` conformances added here: `AnyView`, `ForEach`, `GeometryReader`, `Group`, `Optional`, `TupleView`, and `Color` as the leaf that
  frames can be recorded with. Each needs a public `body` in Swift. The goldens
  `SwiftUI/WitnessInventory/body_kind_<Type>` (`body_kind_Group_View` for `Group`) record that `Body` is `Never`, so the
  witness is `var body: Never`. The pinned compiler rejects `body` as a direct member of these types; the target accepts it. That
  difference is in the gaps file.
- `buildEither` returns `AnyView` on the target, preserving different branch identities (D8). `ViewModifier.Content` uses the distinct `_ViewModifier_Content<Self>` type entered in api-docs from the documented alias and the inventory witness `compile_ViewModifier_content_type`. This distinguishes a body returning the placeholder from one explicitly returning an erased view. Its target conformance uses an implementation-only primitive `body: Never` witness; the inventory observes the conformance and type identity, without establishing the oracle Body type.
- The constraints of `State.init()`, `ForEach.init(_: Range<Int>, content:)` and the static members of `CoordinateSpaceProtocol` are not
  in the declarations on the pages. They are what the stated use needs; the compile probes confirm them.
- `frame(in: CoordinateSpace)` is deprecated only from 27.3. On the target it is disfavored, so that `.global` resolves to the protocol form.
- The overrides that [HC] lists and this area needs have entries with their own pages. `viewDidLoad()` and `viewDidLayoutSubviews()` are not on
  the page. An override that adds nothing still has to call `super`.

### Which area the entries are under

This area transcribes only a part of the members of 14 types: `Binding`, `CoordinateSpaceProtocol`, `EmptyView`, `Environment`, `EnvironmentValues`,
`ForEach`, `GeometryProxy`, `GeometryReader`, `Group`, `ModifiedContent`, `UIHostingController`, `View`, `ViewBuilder` and `ViewModifier`. Their entries in
`api-docs/SwiftUI.json` (the type, its conformances and its members) are under `SwiftUI/<Type>`, the area that owns the type, which is not a target area. Each
keeps its compile probe, and the type entries keep `membersTranscribed` false. The behavior of those members that this memo describes stays with this
area. The [known gaps](../../known-gaps/SwiftUI/ViewCore.md#members-of-this-areas-types-without-an-entry) name the members without an entry.

## How to observe

- Put the hosting controller in a window as root, as the probes of `UIKit/UIViewController` do, and wait with
  `ProbeRunLoop`. Counts of `body` come from a counter that `body` increments. They are recorded after each step, and once more after further
  turns, so that a late evaluation shows.
- State is changed from outside by a binding or closure that the view stores into a probe object during `body`.
- Frames are collected by a `GeometryReader` around `Color.clear` with `preference(key:value:)`, read by `onPreferenceChange` at
  the root. The stacks, `frame`, `padding`, `Text` and `background` belong to later areas and trap; do not use them.
- `r.snapshot` records private class names as `"<private>"`. Record the number and frames of the views that the hosting view holds.

## Oracle observations

### Answers used by the implementation

- V1, V7: `first_evaluation` records no evaluations at construction, loading or attachment, and one after layout. `state_nonequatable_equal` records a changed assignment being evaluated at layout and not during the assignment.
- V3, V5: `projected_state_dependency` records a child reevaluation when it reads a parent state through a binding, while the parent count remains unchanged.
- V8: `child_closure_reference` records an updated closure child, and no additional evaluation of the child holding the same reference.
- V4: `state_nonequatable_equal` records that equal stored fields do not trigger another evaluation in its non-Equatable struct.
- V9: `dynamic_property_update` records an update before each body evaluation, once at first layout and once after the state change. `dynamic_property_mutation` records the stored value incremented from 10 to 11 before each of three evaluations, including after both state changes. Each update begins with the input property value.
- S1, S3: `range_frames` records three equal-height vertical children with 8 points between them. `empty_spacing` records two equal-height children with the same spacing despite empty siblings.
- S2, S11: `first_evaluation` records the single flexible content frame inside the safe area. `two_colors` records a white hosting surface with no child UIKit views. `hosting_detached_geometry` records no delivered frames.
- D9: `same_view_value_two_positions` records independent mounted environment and state for two structural positions of the exact same input value. Writing either mounted state invalidates only the corresponding body.
- S5: `identified_reorder` records state retained on moving an identifier, and fresh state on reintroducing a removed identifier.
- S9: `hosting_root_replacement` records the old state plus the changed input after replacing the root with the same type.
- S6: `duplicate_identifiers` records one evaluation for two equal identifiers and a preference for the second position.
- S10: `group_modifier` and `single_identity_modifier` record no evaluation of a modifier whose body returns its content. `group_wrapping_modifier` records one modifier and one wrapper evaluation, with the original group occupying one implicit vertical layout slot and the additional marker occupying another. This custom wrapping modifier is evaluated once for the group, contrary to the per-member expectation from D5.
- B1: `unmounted_state` records the initial value both after an assignment and through its projection, and nil for optional initialization.
- B2: `state_initial_change` records another child evaluation when the initial value passed by the parent changes, but the mounted value remains 8.
- B3, B5: `binding_closures` records one getter at construction, one additional getter on read, and one setter on write. `binding_member_write` records that forming a member binding adds no getter, and writing it adds one getter and one setter.
- B6: `binding_optional_nil` records that writing nil leaves the base value unchanged and calls its setter once. `binding_optional_value` records the new non-nil value.
- B7: `binding_array_elements` and `binding_array_empty` record the underlying indices, traversal, element write, and distance.
- E3: `environment_unmounted` records the custom key default.
- E5: `environment_standard_values` records light, left-to-right, large and accessibility disabled for new and mounted values. The mounted locale was explicitly set.
- E6, E7: `environment_default_reads` records a fresh default lookup on each unset read and no lookup on set. `environment_description` records nonempty descriptions before and after a custom value is set.
- P1, P3, P4: `preference_default`, `preference_nested`, and `preference_empty` record initial delivery during layout, including the default and an explicit value on empty content. The outer preference wins.
- P2: `preference_reduce_order` records reductions from [1] and [2], then [1, 2] and [3].
- P5, P6: `geometry_offset_resize` records global coordinates relative to the window, a local origin of zero, and one closure evaluation per size.
- H1, H2: `hosting_size_proposals` records that size queries do not load the view and return the finite proposal for Color and EmptyView. `hosting_unbounded_proposal` records (10, 10) for the greatest finite proposal.
- H2: the `hosting_size_color_*` and `hosting_size_empty_*` probes record each dimension independently. Negative finite dimensions become zero, positive infinity and NaN become 10, the greatest finite magnitude becomes 10, and finite nonnegative dimensions remain as proposed. The controller stays unloaded.
- H3: `hosting_background` records an opaque white hosting view.
- H4: `hosting_hidden_state` records one evaluation on initial layout, no additional evaluation when hiding the window, and one evaluation with the updated value during layout while the window is still hidden. Becoming visible again does not add an evaluation.

- V4: `state_enum_case_change` records another body evaluation for a different enum case with the same payload, and no evaluation for a repeated assignment of the same case and payload.
- V5: `geometry_deferred_state` records one owner and one closure evaluation initially, then one of each per changed state. `foreach_deferred_binding` records two content closure calls per element initially and one subsequently for each state change, together with one owner body evaluation per step.
- V9: `dynamic_property_nested_fields` records two custom updates at initial mount and one per later evaluation. Both update and body see the mounted state and inherited environment; the state survives an environment change.
- S10: `modifier_update_inputs` records no modifier body evaluation when just the wrapped content changes, one when the modifier's own state or stored input changes, and persistence of modifier state.
- B3: `binding_plain_object_mounted` records one getter during binding construction and one during the initial mounted body, although that body reads the binding twice. The changed and equal writes each call the setter without a new getter or body evaluation.
- E3: `environment_optional_default` records a non-nil default for an unset key, explicit nil for an overriding key, then the assigned non-nil override and a return to nil. The default sibling evaluates again on the first transition only.
- P1: `preference_optional_initial_nil` records an initial callback with nil, followed by the non-nil value and another nil callback.
- P7: `geometry_unknown_named_space` records the same frame for an unknown name as for global coordinates.
- H2: the negative-infinity sizing probes for Color, EmptyView and GeometryReader record zero for negative infinity independently per dimension. The tuple, group, collection and custom root sizing probes record a minimum height equal to their inter-child spacing and an unbounded height combining 10 points per flexible child and 8 points per gap. Three-child finite proposals return 50 for 50 and 120.333333 for 120. The fractional follow-up observations below distinguish the distribution and pixel alignment. All these queries leave the controller unloaded.

- E3: `environment_optional_repeated_transitions` and `environment_optional_initial_override` record the default sibling evaluated once on the first changed parent input, independently of whether the initial scoped override is nil or non-nil. Later changes, including repeated nil-to-value transitions, do not evaluate the unchanged default reader. `environment_nonoptional_scoped_transitions` records no extra default-reader evaluation.
- V9: `dynamic_property_nested_state_only` and `dynamic_property_two_nested_states` record one update on initial mounting and each subsequent changed state, with independent nested storage; each body sees the input counter increased by one. `dynamic_property_nested_environment_only` records two initial updates, each starting with the same counter and mounted environment, and the body sees the counter increased by one. Later evaluations update once.
- V4: `state_custom_reflection_hidden_field` records another body evaluation when the hidden stored field changes, no evaluation on an equal assignment, and another evaluation when the visible field changes.
- S7: `erased_same_unqualified_name` records fresh state when switching between different types with the same short name and when returning to the original type.
- H2: `hosting_size_foreach_fractional` and `hosting_size_nested_group_fractional` record upward pixel alignment of width and height, with count-dependent differences for the proposal of 151/3 points. The results agree with allocating remaining height in order among remaining children in CGFloat precision, adding spacing in layout order, and aligning the total upward by dividing by the pixel size. The custom root's body evaluates once across five size queries, and the view stays unloaded.

- H2: `hosting_size_mounted_changes` records body counts unchanged by finite and unbounded measurement of the mounted view, including after a state write and root replacement. The measured child counts follow the mounted values. In this window the results include the hosting view's safe-area insets (96 points vertically), added to the fitted content dimensions.
- S4: `optional_stateful_modifier_preference` records fresh modifier state when reinserted, repeated initial delivery from each of its two outputs, and the outer preference reducing the two values. Removing the optional content delivers the outer default.
- V8: `projected_binding_parent_unrelated` records no new evaluation of direct and member binding children on an unrelated parent change. Changing the state evaluates its readers only; the next parent change delivers a new binding snapshot and all projected binding children evaluate. Constant binding children evaluate on the first unrelated parent update and remain cached on the next.
- P1: `preference_action_state_write` and `preference_action_state_write_layout` record inner and outer values [1, 7] and two body evaluations before the initial layout call returns, with or without an explicit layout call inside the action. `preference_optional_nonnil_default` records delivery of 13 for the absent preference, followed by explicit nil.
- V9: `dynamic_property_nested_custom` records one update of the inner and outer custom dynamic properties in that order per evaluation, their stored mutations starting afresh from input and nested state persisting.
- V5, E1: `state_and_environment_stop_reading` records continued evaluation after changing previously read state and environment values even while the body's conditional reads are disabled.
- E3: `environment_optional_default_only` records one additional default-reader evaluation on the first unrelated parent change even without a scoped override sibling.
- S5: `foreach_dynamic_range` records the original element identities and frames when the range-only initializer receives a growing and then a shrinking range, while its content closure evaluates again for the original elements.
- `state_background_queue_write` records successful completion of a background State assignment and updated values and frames on layout.

- V4, V8, E2: `state_custom_equality_ignored_field`, `environment_custom_equality_ignored_field` and `equatable_child_ignored_input` record a body evaluation on the first change of a field ignored by custom equality, while a later ignored-field change does not evaluate the body. State stores the later ignored-field value even when it does not invalidate. The environment reader sees its previous value at the first ignored-field change and the new value when the included field changes. A non-Equatable child containing an Equatable payload evaluates its body on both ignored-field changes in `child_input_custom_equality_ignored_field`.
- V9: `dynamic_property_immutable_fields` records mounting and independent writes through both an immutable nested DynamicProperty and an immutable State field, with the same inherited environment in direct and nested Environment fields and the usual update callbacks.
- E3, P6: `geometry_deferred_environment_width` records evaluation following an inherited environment change before the geometry closure reads the value, and another geometry evaluation at wider bounds that reads the current value. Further changes of the environment update the reader.
- E1: `environment_never_read` records an evaluation for each of four changed values in both the direct and nested views declaring the unused environment property. The intermediate view remains at one evaluation, and the actual reader sees the new values.
- S10: `modifier_stored_content` records four modifier evaluations across three state changes, while the wrapper storing the content placeholder and its leaf each remain at one evaluation. `container_stored_environment_content` records container counts of 1, 2, 3, 3 and 4, and reader counts of 1, 1, 2, 2 and 3, across an unrelated parent change, an environment change, another unrelated change and a return to the original environment value. The container refreshes at the first unrelated change even though the assigned value is unchanged.
- V8: `child_closure_stable_inputs` records one evaluation each for the children holding a reused closure and a noncapturing literal, and one more evaluation per changed capture for the child holding a closure that captures the changing state value.
- V5, V7, V9: `task_from_body`, `task_from_geometry`, `task_from_foreach` and `task_from_dynamic_property` each record successful completion of the task, with State and Binding reads both seeing 2 initially, 7 after the State write and 19 after the Binding write. Each owner evaluates once before the task and once after both writes, delivering the frame keyed by 19 instead of 2. The geometry closure and custom update each evaluate twice in total, and the ForEach element closure evaluates three times, including its two initial calls. No further evaluations occur during the sampled later turns.
- S10: `container_equal_environment_children` records one initial body evaluation for both containers and both children. Across three unrelated parent updates, the container storing the environment reader evaluates once more at the first update, while the container storing a child without an environment property remains at one. Both children remain at one evaluation throughout, and their frames are unchanged.
- E1: `environment_closure_value` records two initial evaluations of the reader of an assigned callback. A sibling state write leaves the count at two, each of two unrelated parent updates raises it by one while still showing 17, and each changed capture raises it by one while showing 23 and 31. `environment_fresh_reference_default` records two initial evaluations of the reader of a computed default that constructs a reference, and no further evaluation on two sibling writes and two unrelated parent updates.
- V8: `child_optional_closure_inputs` records one evaluation of the children holding a reused optional callback and nil. The selected callback child remains stable across unrelated parent updates and evaluates when the selection becomes nil, a callback capturing 23, then one capturing 31, and finally the original callback again.
- B3, V8: `child_stored_binding_inputs` records one evaluation of the child with a stored closure-based binding and one evaluation per parent update for the child whose binding is constructed anew. Both show 17 across the recorded updates.
- S10: `container_stored_collection_transform` records one initial evaluation of each container storing ForEach and transformEnvironment content, and one further evaluation on the first unrelated parent change only. The reader remains at one evaluation with value 16, and the frames are unchanged.
- V8, S10: `modifier_custom_equality_payload` records one more modifier evaluation for each of two changes to an ignored stored field and for a change to the compared field. The modified leaf remains at one evaluation.
- V7, P6: `task_child_geometry_layout` records a task launched from a child inside GeometryReader. The state assignment changes neither the recorded body counts nor frames before explicit window layout. The layout then evaluates the child once more, showing 19 instead of 2 and adding another marker over the same geometry rectangle. The owner, GeometryReader closure and two outer siblings each remain at one evaluation, and the siblings retain their separate vertical slots. Later turns add no evaluations.
- V8: `child_enum_callback_payloads` records no new evaluations for direct callback and tagged callback cases on unrelated parent updates. The child with a newly constructed indirect case evaluates once on the first unrelated update, then remains stable on subsequent unrelated updates. Changing the tag evaluates both tagged and indirect children, changing the callback evaluates all three, and changing the indirect child's case evaluates that child alone. The displayed tag, callback result and case follow each change.
- V8: `child_array_custom_equality` records one additional evaluation on the first unrelated parent update for both children receiving rebuilt arrays, while the child receiving the same stored array stays at one. Switching to stored arrays and a further unrelated update produce no evaluations. Changing the field ignored by the array elements' equality twice leaves that child at two evaluations and its previously displayed value of 5, while the synthesized-equality control displays both changes. Changing the compared field then evaluates both and displays the current ignored field of 13. Array inputs thus use their element equality after the first comparison, unlike the direct payload in `child_input_custom_equality_ignored_field`.
- V8: `child_metatype_inputs` records one evaluation for each of the children receiving a concrete class metatype and an `Any.Type` across two unrelated updates. Changing the represented class evaluates each once, another unrelated update evaluates neither, and returning to the original class evaluates both once more.
- V4: `state_array_custom_equality` records one additional evaluation after the first equal rebuilt array assignment, none for a second equal rebuild or two changes to ignored element fields, and one when the compared field changes. The immediate State read follows the ignored-field writes while the body retains 5 until the compared field changes and it displays 13.
- E2: `environment_array_custom_equality` records no reader evaluation for either equal rebuilt array or either ignored-field change. The reader and its immediate mounted environment reads retain the original ignored field of 5 through those requests. A change of the compared field evaluates the reader once and displays the newly offered ignored field of 13. The Environment comparison therefore uses array equality from the first update, unlike the State and stored child input comparisons.
- V4, E2: `state_metatype_values` and `environment_metatype_values` record no additional evaluation for equal assignments of either a concrete class metatype or an `Any.Type`. Both evaluate once on a change to the other represented class and once when returning to the first class.
- V8: `child_dictionary_set_custom_equality` records a further evaluation of each child on the first equal rebuild, no evaluation on the next equal rebuild or either ignored-field change, and one evaluation when the compared field changes. Both children retain the ignored field of 5 until the compared field changes, then display 13.
- V5, S10: `geometry_deferred_container` and `foreach_deferred_container` record one additional evaluation of the owner and stored-content wrapper for each of two State changes. The GeometryReader closure evaluates once initially and once per change, and each ForEach element closure evaluates twice initially and once per change. Both deliver the current State value and the same frames at each step. `geometry_deferred_modifier` and `foreach_deferred_modifier` record the same owner and deferred-closure counts, with the modifier and its wrapper each remaining at one evaluation throughout.
- V8: `child_reference_custom_equality` records one further evaluation of the child with a rebuilt Equatable reference and of the child with an Equatable payload containing a rebuilt String on the first unrelated update. The child with a reused reference stays at one. Later equal rebuilds and two changes to the ignored field leave both rebuilt children at two evaluations with the previous ignored value of 5. A change to the compared field evaluates both once and displays the current ignored value of 13. This differs from the direct integer-only payload in `child_input_custom_equality_ignored_field`.
- V5: `builder_direct_state`, `builder_direct_binding`, `builder_geometry_state` and `builder_geometry_binding` record one further evaluation of the owner, container, stored builder and leaf after each of two changes to the State read inside the builder. The GeometryReader variant also evaluates its geometry closure once per change. A subsequent unrelated owner change evaluates the owner, container and builder again, including the geometry closure for its variants, while the unchanged leaf remains at three evaluations. In contrast, `projected_state_dependency` records no owner evaluation when a mounted child binding reads the State.
- E4, V5: `environment_transform_deferred_state` records two initial transform calls and one reader evaluation, then one owner, transform and reader evaluation per State change. A sibling update evaluates only the sibling, and an unrelated owner update evaluates the owner and transform without evaluating the unchanged reader. `environment_transform_callback_value` records two initial transform calls and two reader evaluations. The sibling update changes neither count, while the unrelated owner update and each changed State value add one owner, transform and reader evaluation.
- V8: `child_bool_string_payload` records one initial evaluation of each child, including the child receiving the same stored Bool-and-short-String value. Both children evaluate once more on the first unrelated parent update and remain at two on the next two unrelated updates. Changes to either stored field in the rebuilt payload then evaluate its child once each, while the stored child stays at two. The initial extra evaluation also occurs for the reused value, unlike the reused reference in `child_reference_custom_equality`.
- P6: `geometry_content_two`, `geometry_content_three` and `geometry_content_group` record all the content views in the full reader rectangle, overlaid with no internal spacing.
- H2: `hosting_size_wrapped_group` records zero-proposal heights of 8 and 16 for a wrapped pair and beside another flexible child, and unbounded heights of 28 and 46. In `wrapped_group_member_frames`, the wrapped pair and a sibling each receive the same flexible height per leaf, with two 8-point gaps. In `group_wrapping_modifier`, a wrapper containing the content placeholder and another view allocates two equal slots; the pair inside the placeholder then divides its own slot.
- V7, P1: `body_repeated_state_writes` records one body, one attempted write and delivery of the original value across the sampled turns. `preference_repeated_state_writes` records 51 body evaluations and deliveries during the first layout before its 50-write limit stops further feedback. `preference_feedback_three_hundred` records all 301 evaluations and deliveries in the first layout, with no changes during the subsequent turns. `preference_feedback_five_thousand` records 5001 evaluations and deliveries and 5000 writes, the last delivery 5001, all before `layoutIfNeeded()` returns and unchanged over five later turns. No recording shows a limit. The target's own safety budget is under F2.
- E5: `environment_default_locale_and_traits` records an empty, non-current locale for a standalone EnvironmentValues, current locale in the hosting view, and a mounted dark scheme and an opaque black hosting background when the window's interface style is overridden. Forcing right-to-left semantics on the hosting view leaves the mounted layout direction left-to-right. The rules are M1 to M3 below.
- V8: `child_reordered_padded_payloads` records the fields of four Equatable structures of a Bool and a String, two of them with a UInt16 between. With the Bool first there is
  an alignment gap between fields (String at offset 8, UInt16 at 2); with the String first (Bool at 16, or UInt16 at 16 and Bool at 18) the only padding is
  after the last field, where the size (17, 19) is below the stride (24). Children whose input has the inner gap evaluate once more at the first unrelated
  parent update, whether the value is reused or rebuilt, and not at the next two. Children whose input has only trailing padding stay at one evaluation
  through all three. A changed Bool and a changed String then evaluate each rebuilt child once each, and no reused child.
- V4: `state_reordered_padded_payloads` records the same split for State. The first equal assignment evaluates the body once more for the two structures with
  the inner gap and not for the two with trailing padding only, whether the assigned value is the reused initial value or a rebuilt one. Two further equal
  assignments evaluate nothing. Each actual change evaluates once. The State reads its assigned value at once in every step, and the evaluation
  comes at layout, not in the assignment. So the extra refresh belongs to State writes as much as to stored child inputs.

### Rules beyond views at rest

Feedback, where an update writes the state that causes the next update:

- F1. A `body` that writes its state with the value it reads is evaluated once; one write is attempted and nothing follows
  (`body_repeated_state_writes`).
- F2. A preference action that changes the state behind its preference causes the next evaluation and delivery within the same
  layout. 50, 300 and 5000 successive writes all finish before `layoutIfNeeded()` returns, and later turns add nothing
  (`preference_repeated_state_writes`, `preference_feedback_three_hundred`, `preference_feedback_five_thousand`). No recording
  shows a limit, nor what the oracle does with a loop that never rests. As a safety measure of its own, not an oracle limit, the
  target gives up the turn after 65536 passes of one render and schedules the rest on a later run-loop turn.

Traits of the mounted hosting controller (`environment_default_locale_and_traits`):

- M1. A bare `EnvironmentValues` has an empty locale; a mounted view reads the current one.
- M2. A window whose interface style is overridden to dark gives the mounted view the dark scheme and the hosting view a black
  background.
- M3. `semanticContentAttribute = .forceRightToLeft` on the hosting view, set before mounting, leaves the layout direction
  left-to-right. What that value does to any other view is not recorded; the target ends the process there. No cited page or
  golden gives the raw values of `UISemanticContentAttribute`, so the type does not conform to `RawRepresentable` yet.

Dynamic properties that cannot change, after mounting:

- U1. A child holding a constant binding is evaluated at the first unrelated parent update and not at the next. A child holding
  a projected binding of mounted state is not evaluated by either (`projected_binding_parent_unrelated`).
- U2. A reader of an optional-valued key that nothing sets is evaluated once more at the first parent update and then no more,
  whatever a sibling's override does (`environment_optional_default_only`, `environment_optional_default`,
  `environment_optional_repeated_transitions`, `environment_optional_initial_override`). A reader of a non-optional key is not
  (`environment_nonoptional_scoped_transitions`).
- U3. `let` fields of type `State`, `Environment` and a custom `DynamicProperty` mount and update as `var` fields do
  (`dynamic_property_immutable_fields`).

### Answers for the ordinary cases

Each line states what the golden `SwiftUI/ViewCore/<probe>` records. "Evaluation" is one call of `body`, counted after layout and again after further turns;
no late evaluation was recorded in these probes.

- V3: `sibling_dependency`: a state change in one of two siblings evaluates that sibling once and the other not at all.
- V4: `state_equal`: assigning an equal `Int` gives no evaluation, at first and after a real change. A different value gives one.
- V5: `state_unread`: assigning a state that `body` never reads gives no evaluation.
- V6: `state_coalescing` and `two_states_one_turn`: three assignments to one state, or one to each of two states, before layout give one evaluation,
  which sees the last values.
- V8: `child_inputs`: under an evaluated parent, the child whose stored input changed is evaluated once, the child with equal input not.
- S1, S5: `tuple_frames` and `identified_elements`: two flexible children, from a tuple or from a `ForEach`, share the height inside the safe area equally,
  in order, with 8 points between them and the full width.
- S4: `branch_identity`, `switch_identity` and `optional_identity`: leaving a branch and coming back gives the initial state. The two branches
  of an `if` do not share state, though they hold the same type of view. The arriving view is evaluated once; taking optional
  content away evaluates only the owner.
- S7: `erased_identity`: an `AnyView` holding the same type keeps the state and takes the new input; after another type was shown, the state is fresh.
- S8: `explicit_identity`: assigning the equal selection evaluates nothing. A changed `id(_:)` value gives fresh state and one evaluation of the child.
- B3: `binding_in_body`: with a getter that reads a state, the body that makes the binding and hands it to a child which reads it runs the getter
  twice per pass: once when the binding is made, once for the child's read. One write runs the setter once and the getter not at all, and the next layout
  evaluates both bodies once.
- B4: `binding_constant_write`: writes through a constant binding, or through its projection, are dropped without ending the process.
- D16: `binding_unwrap` and `binding_unwrap_boundary`: the failable projection is nil for a base holding nil. Otherwise it reads the value and writes
  through to the base; an empty string counts as a value.
- E1: `environment_dependency`: when the value changes, the view that reads the key is evaluated once; a view that reads another key and one that
  reads none are not. An equal assignment evaluates nothing.
- E2: `environment_nonequatable_equal`: the same holds for a non-`Equatable` structure with one stored integer. A changed field evaluates the reader once,
  an equal one not.
- E4: `environment_nesting`: of two `environment` modifiers for one key the inner one wins. `transformEnvironment` inside an `environment` modifier
  changes the value that modifier set. Placed outside of it, it has no effect on the view, since the inner modifier sets the value again.
- E4: `environment_values_copy`: `EnvironmentValues` has value semantics; setting a key in a copy changes neither the original nor another key.
- P2: `preference_siblings`: a sibling without a value leaves no trace in the combined value, which is delivered once, in view order, during layout.
- D23: `coordinate_spaces`: `isGlobal` and `isLocal` are true for their own case only; named spaces are equal when their names are, and the two
  protocol structures convert to `.global` and `.local`.
- H5: `hosting_child_state`: in a hosting controller that is the child of another controller, the first layout evaluates once and a state
  change once more, with the new value.

### Evaluation of `body`

- V1. When `body` is first evaluated: in `init(rootView:)`, on loading the view, on entering the window, or at layout. Record the count after each.
- V2. The number of evaluations for the first appearance of a root with one child.
- V3. After one state change: evaluations of the view that reads it, its parent, and a child whose stored values are unchanged.
- V4. Whether setting a state to an equal value evaluates again, for an `Equatable` type and for one that is not,
  including a non-Equatable enum whose case changes with an unchanged payload.
  For an Equatable value whose custom equality ignores a stored field, record the immediate value read after
  the write and the subsequent body value and counts.
  Compare mounted array state with custom element equality across equal rebuilt assignments, changes of the ignored field and a change
  of the compared field. Record the immediate state reads and subsequent body values (`state_array_custom_equality`).
  Compare concrete class metatype and `Any.Type` state across repeated equal assignments and changes of the represented class
  (`state_metatype_values`).
  Compare equal assignments of reused and rebuilt Bool/String values with reordered fields and different alignment gaps, recording immediate values,
  first and subsequent body counts and changed-field controls (`state_reordered_padded_payloads`).
- V5. Whether changing a state that `body` does not read evaluates it, also where only `$state` is passed to a child.
  Compare state read in a deferred `GeometryReader` closure and a projected binding read in a `ForEach` closure,
  counting the owner and each closure separately after changes.
  Repeat these reads with the deferred view stored in a custom container and with a modifier wrapping its content alongside a sibling.
  Count the owner, wrapper, modifier and deferred closures separately after two changes
  (`geometry_deferred_container`, `geometry_deferred_modifier`, `foreach_deferred_container`, `foreach_deferred_modifier`).
  Compare containers storing escaping ViewBuilder closures, invoked directly in their bodies or inside GeometryReader content.
  Read the owner's state only in the stored builder, directly or via its projected binding, and count owner, container, builder and leaf evaluations
  after state changes and an unrelated owner update (`builder_direct_state`, `builder_direct_binding`, `builder_geometry_state`, `builder_geometry_binding`).
  Also compare a deferred environment read conditional on GeometryReader width (E1).
  Compare changes to state and environment values after the latest body evaluation stops reading them,
  then resumes reading them. Also compare a mounted State write from a background queue followed by run-loop turns.
- V6. Whether several changes in one turn give one evaluation, also for two states.
  For repeated writes from a body that reads its own state, compare the number of writes, evaluations and
  delivered preferences when layout returns and after bounded run-loop turns. Cap writes at fifty.
- V7. Whether the evaluation happens inside the assignment, at `layoutIfNeeded()`, or in a later turn (D14).
  Start a single main-actor `Task` during each of body, GeometryReader content, ForEach content and DynamicProperty.update evaluation.
  In each task read the mounted state and its projected binding, write through state and read both, then write through the binding
  and read both again. Record completion, body and deferred evaluation counts, displayed values and frames after the task and later turns
  (`task_from_body`, `task_from_geometry`, `task_from_foreach`, `task_from_dynamic_property`).
  Start a task in a child beneath GeometryReader, change its state and explicitly lay out the window while the task runs.
  Include siblings outside GeometryReader and record counts, values and frames before the write, after the write, after layout,
  and after the task finishes (`task_child_geometry_layout`).
- V8. A child with a stored value that changed and one with equal values, under a re-evaluated parent: which are evaluated. Also a child that
  holds a closure, and one that holds a reference.
  Compare a stored callback passed unchanged, a captureless closure literal, and a closure capturing the changed parent value
  (`child_closure_stable_inputs`).
  Test optional callbacks passed unchanged or nil, transitioning between nil and non-nil and changing a capture
  (`child_optional_closure_inputs`). Compare a stored getter/setter binding passed unchanged with a binding reconstructed during each parent evaluation
  (`child_stored_binding_inputs`).
  Compare reused callbacks inside direct enum cases, cases with additional associated fields and indirect cases, across unrelated parent updates,
  changes of an associated field and callback, and a case transition (`child_enum_callback_payloads`).
  Compare arrays of elements with custom equality and arrays with synthesized element equality, first reconstructed from equal elements,
  then passed from stored arrays, and subsequently changing the ignored field twice and the compared field once (`child_array_custom_equality`).
  Compare stored dictionary and set inputs with custom element equality across repeated equal rebuilds, ignored-field changes and a compared-field change.
  Record their displayed elements in sorted order (`child_dictionary_set_custom_equality`).
  Compare an Equatable class payload rebuilt on each parent evaluation, the same stored instance passed on unchanged, and a custom Equatable struct
  with a String field across equal rebuilds, two ignored-field changes and a compared-field change (`child_reference_custom_equality`).
  Compare reused and rebuilt Equatable inputs with a Bool field followed by a short String across unrelated parent changes and independent changes
  of the Bool and String (`child_bool_string_payload`).
  Compare equivalent field orders with internal and trailing alignment gaps, including layouts containing an additional UInt16 field. Record size,
  stride, alignment, field offsets and separate body counts for reused and rebuilt values (`child_reordered_padded_payloads`).
  Compare concrete class metatype and `Any.Type` inputs across unrelated parent updates and changes of the represented class
  (`child_metatype_inputs`).
  Compare children reading and only storing the same projected binding, a member projection, and a constant binding,
  after an unrelated parent state change and after a change to the underlying state.
  Compare an Equatable stored input with custom equality that ignores one field, and an Equatable child view
  whose own equality ignores a changed input. Change the ignored field and the compared field independently.
- V9. Whether `update()` of a custom `DynamicProperty` runs once for each evaluation, and its order with `body`.
  With nested `@State` and `@Environment`, record the values seen in `update()` and `body` after a nested state write
  and an inherited environment change, and whether the state persists.
  With a custom DynamicProperty nested in another custom DynamicProperty, record each inner and outer update's stored
  values and mutations, then the values seen by the body.
  Compare a custom DynamicProperty stored in a let field and direct immutable fields of types State and Environment.
  Read all values after a nested or direct state write and an inherited environment change.

### Structure and identity

- S1. Where the children of a root with several views go (`TupleView`, `Group`, `ForEach` with no container): their global frames. A
  vertical stack, with or without spacing, and an overlay give different frames.
  Compare the global frames of two and three direct children of a GeometryReader closure and three children in a Group in that closure.
- S2. The global frame of a single flexible root, with the safe area of the device's window and in a controller given a size without a window.
- S3. Whether `EmptyView`, a false `if` and an empty `ForEach` take any space or spacing among siblings.
- S4. State after switching a branch away and back (D9), for `if`/`else`, for `switch` with three cases, and for an optional.
  Include optional content modified by a stateful ViewModifier with a preference observer inside the optional and another outside it.
- S5. `ForEach` after insertion, removal, reordering and a changed `id`: the state, the frame and the evaluations of each element.
  Despite the constant-range precondition in D10, observe what happens when a Range<Int> grows and shrinks.
- S6. `ForEach` with two elements of one `id`: the number of views, and which state each shows.
- S7. `AnyView` with the same wrapped type and with another type: is the state kept.
- S8. `id(_:)` with an equal and with a changed value: state and evaluations.
- S9. Whether assigning `rootView` a value of the same type keeps the state, and what it evaluates.
- S10. A modifier on a `Group` of two: the number of evaluations of the modifier's `body` (two if it applies to each member, D5).
  Compare subsequent evaluations when only its content changes, only its stored input changes, or neither changes
  under an updated parent, and whether state inside the modifier persists across those steps. Compare removal and
  reinsertion of an optional containing the modifier (S4), including the modifier's delivered preference values.
  Compare mounted member frames when a modifier wraps a Group of two colors in a custom view, alone and beside another child.
  Compare a wrapper holding the modifier's content across changes of the modifier's own state (`modifier_stored_content`).
  Compare a container holding an environment-modified reader across unrelated parent changes and actual environment changes
  (`container_stored_environment_content`). Record the wrapper, modifier, container and child body counts and frames after each step.
  With the same environment override throughout, compare containers storing readers and plain children without environment properties
  across the first and subsequent unrelated parent updates (`container_equal_environment_children`).
  Compare containers storing a collection with equal data, a fixed identity key path and captureless content, and a view modified by a captureless
  environment transform across unrelated parent updates (`container_stored_collection_transform`). Compare stored modifier inputs with custom
  equality by changing the ignored field twice before the compared field (`modifier_custom_equality_payload`).
- S11. The number, frames and background of the UIKit views under the hosting view for `EmptyView`, `Color.red` and two colors.

### State and bindings

- B1. Reading and writing a `@State` value of a view that was never mounted: which value is read after the write.
- B2. The initial value after the parent passes a different one to a child that is already there (D9 says it is ignored).
- B3. How often the getter and the setter closures of a `Binding` run for one read and one write, in and out of `body`.
  For a mounted binding backed by an ordinary object, compare a changed write and an equal write to discover
  whether the binding itself invalidates the dependent view.
- B4. Writing through `Binding.constant`: the value read afterwards.
- B5. Writing to a member through `dynamicMember`: the number of sets on the base, and the evaluations.
- B6. Writing nil, and a value, through the optional projection of a binding to a value; writing an `AnyHashable` of another type through the hashable
  one. Either may be ignored or end the process; put each in a probe of its own.
- B7. Indices, elements and element writes of a `Binding` to an array.

### Environment

- E1. Evaluations after an environment value changes, for a view that reads it, one that does not, and one that reads another key.
  Compare readers with an unused declaration of the changed key, directly under the updated parent and below an intermediate view
  with unchanged inputs. Change the value repeatedly, with an actual reader as control (`environment_never_read`).
  In a GeometryReader closure that reads an environment value only above a width threshold, change the value
  below that threshold, resize above it, change the value again and record owner and closure counts and shown values (V5).
- E2. Whether setting an equal value evaluates the readers, for a type that is `Equatable` and one that is not.
  Rebuild arrays with custom element equality on every parent evaluation, first equal, then with ignored-field changes and a compared-field change.
  Read the mounted environment immediately after requesting each update and record subsequent body values and counts (`environment_array_custom_equality`).
  Compare repeated equal concrete class metatype and `Any.Type` overrides and changes of the represented class (`environment_metatype_values`).
  For a closure-valued key, compare reader counts after a sibling change, repeated parent evaluations passing the same stored callback, and changed
  captures (`environment_closure_value`). For a computed default returning a fresh class instance, compare reader counts after sibling changes
  and unrelated parent evaluations without overriding the key (`environment_fresh_reference_default`).
  Construct an environment value with custom equality from two independent state fields, and compare changes
  to the ignored field and compared field without relying on equality of the source state itself.
- E3. `@Environment` read on a view that is not mounted: the default or something else.
  For an optional-valued custom key with a non-nil default, compare a sibling reading the default and one
  receiving explicit nil, then a new value and nil again.
  Also measure an isolated optional default reader after unrelated parent evaluations with no scoped override anywhere.
- E4. Which of two nested modifiers for one key the view sees (D18 says the inner), and what `transformEnvironment` inside and outside of them gets.
  Read the owner's state only within a transform, change it twice, and compare evaluations and displayed values after unrelated sibling and owner changes
  (`environment_transform_deferred_state`). Also assign a newly built callback inside the transform and compare the same update sources
  (`environment_transform_callback_value`).
- E5. The defaults of a new `EnvironmentValues()` for `colorScheme`, `layoutDirection`, `locale`, `sizeCategory` and `accessibilityEnabled`, and the same
  values in a mounted view.
  Compare bare and mounted locale values with Locale.current and test identifier emptiness. Compare default
  mounted traits with a mount in a dark window whose hosting view has forced right-to-left semantics.
- E6. How often `defaultValue` is read when it is a computed property.
- E7. `description` of an empty value and after a custom key is set. Record the text whole; if it names private types, record only whether it is empty.

### Preferences and geometry

- P1. Whether `onPreferenceChange` is called at the first appearance, also when the value equals the default, and whether before or after `layoutIfNeeded()` returns.
  In particular, observe an optional preference whose initial value and default are nil, followed by a value
  and a return to nil.
  For a non-nil optional default, compare an absent preference, explicit nil, an explicit value and absence again.
  Observe delivery when an optional subtree containing its own preference observer is removed and inserted again (S4).
  For nested observers, record each observer's sequence of values when the inner action writes state that changes
  the preference, with and without calling layoutIfNeeded() during the action. The logs are separate for each subscriber.
  For an action that raises the state behind its preference on each delivery, record delivery and body counts
  when layout returns and after bounded run-loop turns. Compare the fifty-write cap with a separate three-hundred-write
  cap (`preference_feedback_three_hundred`). All 301 passes complete before layout returns, establishing a lower bound on synchronous passes.
  `preference_feedback_five_thousand` raises the cap to 5000 writes and records body, delivery and
  write counts and the last delivered value after attach, after layout and after each of five later turns. All 5001 passes
  complete before layout returns (F2).
- P2. The order and number of `reduce` calls for three siblings, and whether a sibling without a value takes part.
- P3. Two `preference` modifiers for one key on one view: which value reaches the parent.
- P4. Whether `EmptyView().preference(...)` gives a value.
- P5. The origin of `.global` when the hosting view is at (20, 30) in the window: the window's or the hosting view's.
- P6. How often the content closure of a `GeometryReader` runs at first appearance and after a size change; the sizes it sees.
- P7. Geometry conversion to a named coordinate space with no view giving that name, compared to global and
  local frames for a hosting view placed away from the window origin.

### Hosting controller

- H1. Whether `init(rootView:)` loads the view, and whether `sizeThatFits(in:)` does.
- H2. `sizeThatFits(in:)` of `Color.red` and of `EmptyView` for the proposals (100, 50), (0, 0) and greatest finite magnitude.
  Record finite, zero, fully unbounded and height-unbounded proposals for roots with several children (`TupleView`,
  `Group`, `ForEach`, and a custom view) and a `GeometryReader` to distinguish implicit vertical spacing and flexible
  size behavior. Record negative infinity in both dimensions and in the height alone for color, empty and geometry roots.
  In a mounted controller, measure finite and unbounded proposals after changing the number of children through state
  and after replacing rootView with a value that adds children. Record body counts before and after each measurement.
  Measure a Group of two colors modified by a wrapping ViewModifier, both alone and beside a third child, for zero,
  finite and unbounded proposals. A separate mounted probe wraps the colors in geometry readers to record member frames (S10).
- H3. The background color and opacity of the hosting view.
- H4. Evaluations when the window is hidden or the view removed, and a state is changed meanwhile.
- H5. A state change while the hosting controller is a child of another controller.

## Not probed

These points have no probe. Those on colors belong to `SwiftUI/Color`.

- A preference feedback loop of more than 5001 evaluations, or one without a bound (F2). Past 65536 passes the
  target's layout returns and the loop goes on in later turns.
- The raw values of `UISemanticContentAttribute`, and `init(rawValue:)` outside them (M3). Open, not verified against the oracle: record
  `rawValue` of the five cases, and the case or nil that `init(rawValue:)` gives for -1, 0 to 5, `Int.min` and `Int.max`.
- `.forceRightToLeft` on a view other than the hosting view, and on the hosting view after mounting (M3).

- Direct State and Environment custom Equatable payloads with reference-valued fields, and their first equal assignment followed by ignored-field changes.
  Record writes, body values and counts across repeated changes to distinguish when semantic comparison begins. Stored child inputs and arrays have separate probes above.

- A non-Equatable CustomReflectable value whose custom mirror omits a field when used as an environment value or a view input. The State case has a public probe.

- Child view and modifier inputs and Equatable State values with weak class-reference fields: record body values and counts after updates with the same
  live referent, a different live referent, and a referent that has become nil.

- Unspecified: confirm with a probe. A custom `DynamicProperty` that does not write `update()` and holds a `State` and an `Environment` field: whether
  `body` reads the mounted state and the inherited value, and the evaluation counts after each changes, beside the same type with an empty `update()`.
- `Binding.init(_:)` in its failable form after the base became nil: the page says that the process ends (D16).
- `init(coder:)` of the hosting controller (D25): the page says that it raises.
- Equatable values with an inner alignment gap and no String: integers only, or a class reference, as child input, State and environment value. Compare
  the first equal update with later ones. The recorded cases all hold a short String, so they do not tell whether the gap alone causes the first refresh.
- The same for an environment value that holds a Bool followed by a String: whether the first equal assignment evaluates the reader.
- Color value semantics and resolution are assigned to SwiftUI/Color, which owns Color.red, Color's Equatable conformance,
  and Color.init(_: UIColor) in api-docs. That area must compare Color.red with both Color(UIColor.red) and
  Color(UIColor.systemRed), and document and probe a public color resolution API for light and dark appearance.
  ViewCore uses Color as a leaf for hierarchy and geometry observations.

## Probe coverage

The public probes include the new declaration references from `api-docs/SwiftUI.json`, mounted evaluation counts,
conditional and explicit identity, identified collection updates, group modifiers, custom environment overrides and dependencies,
binding projections and writes, preference reduction and delivery, and hosting geometry and lifecycle observations.
The holdout samples public behaviors with other inputs: initial and subsequent state evaluation, equal assignments,
explicit and optional identity, sibling geometry, binding closure calls and collection writes, environment dependency,
preference reduction, hosting size proposals, constant bindings and unmounted state.
The sample also covers conditional and switch identity, identified collection reordering, modifier inputs and state,
retention of state on root replacement, state initialization and enum case changes, stored-field comparisons,
conditional dependencies, nested dynamic properties, reused view values, deferred geometry and collection content,
binding member and optional projections, nested environment transformations, finite preference feedback,
and fractional fitting proposals. These are variations on the corresponding public behaviors with different inputs.

The original standard environment probe sets the mounted locale explicitly to `en_US_POSIX`. The default locale
and traits probe records only equality with Locale.current and identifier emptiness for the locale, avoiding a
host-dependent identifier. The environment description probe records emptiness because the description may include private names.
The probes record initial and late counts and use bounded run-loop turns for mounted changes. Their public goldens record the signatures and observed behavior.

## Ended the process

- Oracle request `001797757977740-99d565f4`, B6: assigning `AnyHashable("other")` to the
  `wrappedValue` of a `Binding<AnyHashable>` projected from an initialized, mutable
  `Binding<Int>` holding `7` ended the process.
  A projected binding must receive a value whose underlying value can be cast to the
  original binding's value type. The rejected probe was discarded through `tools/conform`.
  `binding_hashable_before_mismatch` observes the projection immediately before the assignment,
  and `binding_hashable_same_type_write` uses the same string input with a string base.
  The earlier `binding_hashable_value` observes an integer input with the integer base.

## Follow-up public probe coverage

- S10. The initial oracle golden for `group_modifier` has no modifier body evaluations.
  `single_identity_modifier` uses the same modifier on one view, while `group_wrapping_modifier`
  returns a custom wrapper containing the original content and a marker. The latter collects
  all wrapper marker frames, including repeated markers, alongside body counts.
- H2. The new sizing probes separate negative, infinite, NaN and partially unbounded proposals
  by root type and proposal so that a process termination cannot hide outcomes of the other calls.
  The result is recorded as a pair of numbers or non-finite number strings.
- V9. `dynamic_property_mutation` increments a stored field during `update()` and reads it in
  `body`, recording the count and field after initial mounting and two state changes.
- D9. `same_view_value_two_positions` passes the very same stateful view value into two places
  with distinct environment position keys. Independent writes through the mounted closures
  distinguish separate state storage from shared storage, with counts and frames after each step.
- E3. The public golden for `environment_optional_default` records default-reader counts of 1, 2 and 2
  across the initial nil override, a non-nil override and the return to nil. The new repeated-transition
  and initially non-nil probes compare the first and subsequent nil-to-value transitions, and the
  non-optional scoped probe controls for changes of a sibling's override without optional storage.
- V9. The single nested State and Environment probes and the two-State probe record each update's
  input values and mutation of a stored counter, the values read by body, and counts after each write.
- V4. `state_custom_reflection_hidden_field` changes a field excluded from a non-Equatable value's
  custom mirror, repeats the assignment, then changes the visible field as a control. It records the
  stored values after writes as well as body values, counts and frames.
- S7. `erased_same_unqualified_name` switches an AnyView between two different enclosing types' Child
  views with identical state types and initial values. Writes on both sides and a return to the
  original type distinguish preservation from reinitialization of the state storage.
- H2. Fractional proposals at eighths of a point and a third of a point are measured for different
  counts of ForEach children and nested Group children. The results use ordinary value comparison
  at ProbeKit's six-decimal recording precision to distinguish intermediate rounding of sizes.
  The nested Group custom root also records body counts and whether the controller loads while measuring.

The target prepares dynamic properties on a copy of the input view using writable field key paths from the official Swift standard library reflection SPI ([ReflectionMirror.swift](https://github.com/swiftlang/swift/blob/main/stdlib/public/core/ReflectionMirror.swift)). Each node owns its mounted state location. This preserves value semantics when a view input is reused.


The target uses the raw Swift reflection operations from the official Swift standard library ([ReflectionMirror.swift](https://github.com/swiftlang/swift/blob/main/stdlib/public/core/ReflectionMirror.swift), [OutputStream.swift](https://github.com/swiftlang/swift/blob/main/stdlib/public/core/OutputStream.swift)) to compare enum case identities and stored fields independently of CustomReflectable. It compares metatype values by type identity. The structural comparator uses the Swift standard library's `_isPOD` predicate to distinguish reference-backed Equatable values, including classes, reference-containing structs, Array, Dictionary and Set. These values use their stored representation on the first stored input comparison and declared equality on later comparisons. State uses the first stored comparison for writes, as observed for Array. Environment uses declared equality for these values from the first comparison, as observed for Array. Dynamic properties are prepared recursively on copied view values with a storage slot identified by the complete field path. AnyView uses metatype identity to distinguish the erased content. Optional environment and preference storage distinguish missing entries from explicit nil. Mounted binding reads share a snapshot during each body evaluation, while writes delegate to the supplied setter and do not independently invalidate bodies.

The controller and hosting view use one tree engine for measuring and rendering. The measurement traversal does not discard already mounted GeometryReader content, and a rendered pass completes its child tree and records preference values before dispatching queued callbacks. State or layout requests from those callbacks trigger a subsequent complete render after the queued deliveries. Red remains a semantic flexible leaf; resolving its pixels or public equality/hash operations involving semantic red awaits the Color area.

The target retains Environment storage by mounted slot, so a cached deferred closure sees current environment values. GeometryReader, ForEach and transformEnvironment retain a weak identity of the view evaluation that created their content or transform closure. State reads during deferred evaluation invalidate both the closure node and that creator, including when the deferred view passes through a container or modifier. A direct mounted State read or a read through a projected binding captured by a stored builder also records the State's mounted owner. A mounted child binding scopes its getter to the reader without adding the State's owner as a dependency. Swift reflection field offsets are used on a copy of the view to prepare immutable as well as mutable dynamic property fields. GeometryReader content is overlaid, and a layout slot retains its inner minimum and ideal vertical size for fitting proposals.

Environment storage checks inherited assignments at each visit, including when a declaring view is below a cached intermediate body. When assignments differ, the key-path comparison uses a shared default lookup for the old and new values so a computed default is not mistaken for an assignment. The engine refreshes the installed environment reader once for a function value or a default reference whose identity changes at lookup. An environment assignment stores its key path and value as fields and retains the assigned environment while its input and inherited assignments stay unchanged. Transform modifiers store the key path and supplied transform separately, and ForEach stores the identification key path. The first input refresh applies to stored ForEach content and to environment-modified or transformed content declaring an environment property, as observed above. A modifier's content placeholder retains the identity of its mounted modifier across evaluations, and modifier inputs use the same comparison as view inputs. Stored functions and enum fields with function payloads use their Swift value representations before reflection can reabstract the function. The first input comparison of such non-Equatable enums compares their stored representation, and later comparisons can descend into the associated payload if the representation differs. This accounts for the initial extra evaluation of the indirect callback case and its subsequent stability. A closure-based binding has a retained location identity shared by copies, projections and mounting. Evaluation and layout contexts are scoped to the executing thread and restored on return. Root measurement and rendering establish their own owner and layout mode, so tasks cannot inherit a geometry overlay or evaluation read cache.

The transform node evaluates the installation and initial transform on copies of the inherited environment, and caches its output until its input revision, inherited assignments or dependencies change. Representation comparison traverses the Swift field offsets of aggregates and compares the stored fields without reading their inter-field padding. Raw reflection may return an existential container whose dynamic type differs from the metadata opened from the container itself. The comparator opens the concrete metatype before reflecting its fields, compares class references and metatypes by identity, and treats incomplete field enumeration as a change. For an enum or optional whose stored bytes match, its payload must also be comparable. This prevents an opaque nonempty value in the payload from being mistaken for an empty value. These target-side safety requirements are covered by the mounted environment comparison unit test. For the first view input comparison, a nontrivial Equatable aggregate with an alignment gap refreshes once, matching the observed Bool-and-String input; later comparisons use its declared equality. Padding after the last field is no such gap.

State writes use the same first-comparison alignment-gap rule: `state_reordered_padded_payloads` records one refresh on the first equal assignment of a value with an
inner gap, reused or rebuilt, and none for trailing padding. Subsequent equal assignments in this probe do not refresh the body.

The representation comparator loads stored values through Swift's runtime reflection child operation, which accounts for weak and unowned storage
([ReflectionMirror.cpp](https://github.com/swiftlang/swift/blob/main/stdlib/public/runtime/ReflectionMirror.cpp),
[WeakReference.h](https://github.com/swiftlang/swift/blob/main/stdlib/public/runtime/WeakReference.h)). Function representations are compared as bytes before
reflection can reabstract the function. The oracle probes do not establish the evaluation counts for weak-reference fields.
