<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ObservableEnvironment

Spec memo for passing an `Observable` object through the environment and binding to its properties: `environment(_:)` with an object,
`Environment.init(_:)` with an observable type (optional and not), and `Bindable`. Evaluation and identity are in [ViewCore](ViewCore.md) and
[Updates](Updates.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/ObservableEnvironment.md).

## Scope

What must match: the values the views read, which view's `body` is evaluated again after a change of a read and of an unread property (the counts),
writes through a binding made with `Bindable`, and what an optional read gives when no object is there. At most 40 public probes.

## Sources

Fetched 2026-12-23, one page at a time, in the JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
S stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [env] | S/environment |
| [env.init] | S/environment/init(_:) (the observable forms are its "other declarations") |
| [view.env] | S/view/environment(_:) |
| [scene.env] | S/scene/environment(_:) |
| [B] | S/bindable |
| [B.init] | S/bindable/init(_:), S/bindable/init(wrappedvalue:), S/bindable/init(projectedvalue:) |
| [B.sub] | S/bindable/subscript(dynamicmember:), S/bindable/wrappedvalue, S/bindable/projectedvalue |
| [model] | S/managing-model-data-in-your-app |
| [migrate] | S/migrating-from-the-observable-object-protocol-to-the-observable-macro |
| [macro] | https://github.com/swiftlang/swift/blob/swift-6.2.3-RELEASE/lib/Macros/Sources/ObservationMacros/ObservableMacro.swift |

## Documented behavior

### Putting an object in

- D1. `View.environment(_:)` places an `Observable` object in the environment for the object's type; it takes an optional, and `nil` clears the
  object of that type [view.env].
- D2. It affects the view it is applied to and its descendants, nothing outside [view.env]. One environment holds one object per type [view.env].
- D3. `Scene.environment(_:)` does the same for a scene and the views under it [scene.env].

### Reading it

- D4. `@Environment(T.self)` reads the object of type `T`; the type must conform to `Observable` [env] [env.init].
- D5. With a non-optional property, a view that asks for a type that is not in the environment makes SwiftUI raise an exception [env]. With the
  property declared `T?`, it gets `nil` [env] [env.init]. For the target, the first case ends the process (a crash of Apple's code; only the
  precondition is recorded here).
- D6. When a value in the environment changes, SwiftUI updates the parts of the view that depend on it [env].
- D7. The key-path form (`environment(_:_:)` with a custom key that holds an object) keeps working as for any value [env].

### Dependencies on properties

- D8. A view depends on an observable object's property when its `body` reads it. A `body` that reads none has no dependency [model] [migrate].
- D9. A change of a property that was read updates the view; a change of one that was not read does not [model] [migrate].
- D10. This holds for computed properties built on observable ones, for collections as a whole, and for properties reached through another object
  [model]. A view that only passes the object on gets no dependency [model].
- D11. A content closure stored for later, as that of `List`, forms its own dependencies, not those of the view that wrote it [model].
- D12. A view that stores a reference to an object is updated when the reference changes, because the reference is part of the view's value [model].
- D13. `import SwiftUI` alone is enough to declare a class `@Observable` [migrate], so the target's SwiftUI re-exports Observation.

### `Bindable`

- D14. `Bindable` wraps a mutable property or variable holding an `Observable` object, in a view's stored property, a global, a property outside
  SwiftUI, or a local variable, including one declared inside `body` [B].
- D15. `$object.property` is a `Binding` to the property, for controls such as `TextField` and `Toggle`; writing it changes the object [B].
- D16. An object taken from the environment is bound the same way, by re-declaring it as a `@Bindable` local in `body` [B], or inline as
  `Bindable(object).property`, which gives the binding [B.init].
- D17. `init(_:)` and `init(wrappedValue:)` are equivalent [B.init]; `init(projectedValue:)` creates a bindable from another one [B.init]. These
  initializers require `Value: Observable` [B.init].
- D18. The dynamic member subscript takes a `ReferenceWritableKeyPath<Value, Subject>` and returns a `Binding<Subject>`; `wrappedValue` is the
  object, settable, and `projectedValue` is the bindable itself [B.sub].
- D19. The type lists conformances to `Identifiable`, `Sendable`, `SendableMetatype`, `Copyable` and `Escapable` [B]. The conditions of the first
  two are not stated.

### From the official macro source

- D20. In the macro of that release, a setter of an `Equatable` property (or a property of class type) notifies observers only if the new value
  differs (`!=`, or a different instance for a class that is not `Equatable`); a property of another type notifies on every write [macro].
  Which release's macro the simulator's build uses is not stated by the page; the oracle settles what is observable.

## Answered by the oracle

Probe names are those under `conformance/probes/SwiftUI/ObservableEnvironment/`. "Evaluated" counts evaluations of a `body`.

- U1. A non-optional `@Environment(T.self)` with no object ends the process even when the property is never read (below). With an object it
  reads it and follows its changes (`required_object_read`); a view value that is built but not mounted needs none
  (`required_object_held_back`).
- U2. An inner `environment(nil)` clears the outer object: the reader gets `nil` (`nil_clears_inner`).
- U3. The key is the static type: a subclass instance passed as its superclass is found as the superclass only, and one passed as itself as
  the subclass only (`key_superclass_static`, `key_subclass_static`). The key-path form does not put an object under its type
  (`keypath_object`).
- U4. The nearer modifier wins, on one chain and across levels; two types side by side both arrive (`chain_and_nested_same_type`,
  `two_types_side_by_side`). An object reaches descendants and no sibling (`object_reaches_descendants`, `optional_missing_object`,
  `optional_object_arrives`).
- U5. A change of a read property evaluates the reader alone, once; neither the view that put the object in nor one between is evaluated. A
  change of an unread property evaluates nothing (`counts_read_property`, `counts_unread_property`). Computed properties and arrays count as
  their reads do (`counts_computed_and_collection`, `counts_nested_object`), and a stored content closure or a `GeometryReader` closure
  depends for its own view (`counts_stored_closure`). A property that the latest evaluation did not read again is dropped: writing it
  evaluates nothing (`counts_read_property`).
- U6. Several writes in one step give one more evaluation, also when a property ends at its old value (`counts_multiple_writes`).
- U7. Writing an equal `Equatable` value or the same instance evaluates nothing, also with a custom `==`; a type that is not `Equatable`
  notifies on every write (`counts_equal_write`, `counts_custom_equal_write`). This agrees with D20.
- U8. A parent evaluated again evaluates a child with an object property once more, on the first such time only: optional or not, whether
  the child reads the object or not, and, for the optional form, also with no object in the environment (`parent_reevaluation_same_instance`). A stored `@Bindable` property given the same object
  is not evaluated again (`parent_reevaluation_bindable_property`).
- U9. Another instance evaluates the readers again with the new one. A later change of the old one still evaluates an earlier reader once
  (`replace_instance`, `reference_property_change`), also when `environment(nil)` took its place (`optional_object_arrives`). After two
  replacements in a row the first instance still does, and the second no longer (`replace_instance`). An instance that compares equal to the old one evaluates the reader once but the reader
  keeps the old instance (`replace_equal_instance`).
- U10. Making `$object.property` is a dependency of the view that makes it (`projection_dependency`). Passing the object on is not
  (`bindable_child_parameter`).
- U11. A write through a binding changes the object and evaluates the views that read or projected the property, not the others
  (`bindable_property_write`, `bindable_body_local_write`, `bindable_nested_path`, `bindable_inline_init`). A binding made before
  `wrappedValue` is reassigned keeps writing to the first object (`bindable_reassign_wrapped`).
- U12. A read in an action gives the current object, and a read in `onAppear` creates no dependency (`read_in_action`, `read_in_onAppear`).
- U13. Sheet content under the modifier and a pushed destination get the object and follow it; content of a sheet attached outside the
  modifier gets `nil` (`sheet_content`, `pushed_destination`, `sheet_outside_modifier`). A sheet or destination content closure depends
  on what it reads itself: each write runs it again, not the view that wrote it, and the first run evaluates a child with an object property
  once more (U8). Opening the sheet does not evaluate the view that passes `$shown` (`sheet_content`, `pushed_destination`).
- U15. `Bindable.id` is the object's `id`, also after the object changes it or `wrappedValue` is reassigned (`bindable_id`). `Bindable` is
  `Identifiable` or `Sendable` only if the object is (`compile_conformances_Bindable`).
- U16. A parent passes a `Bindable`'s object to a child, and `Bindable(projectedValue:)` compiles on the simulator (`compile_Bindable`).

## Awaiting a golden

The earlier goldens of these probes give the answers above; what was added to them has no recorded value yet.

- U9: `replace_instance` also replaces one instance by another under one reader of `name`, then writes the new one before the old one.
- U5: `counts_read_property` also has a view that stops reading `name` because its own state changed, with `name` then written twice.

## Not probed

Each takes the behavior that assumes the least.

- U14. `Scene.environment(_:)`: the target applies it to the scene and its window content, and a view's modifier inside wins, as the nearer
  one does (U4). A probe cannot run a scene; an app recording that reads the object in the window, with and without an inner modifier, would
  settle it.
- A full-screen cover: its modifier is not declared on the target.
- A write of the new instance and then of the replaced one: the target drops the old dependency at the evaluation the first write brings
  about. `replace_instance` with those two writes in that order would settle it.
- A view that stops reading its object altogether because its own state changed: the target cannot tell this from a removed object and
  evaluates it once more on a write. A view with `flag ? model.a : ""`, its `flag` in `@State`, would settle it.

## Ended the process

- Oracle request `001798083194070-e115973c`: a probe mounted, with no object of type `Model` in the environment, a view that declares
  a non-optional `@Environment(Model.self)` property and never reads it, under a parent that then changed its own state. The process
  ended.
  Precondition: a view with a non-optional observable `@Environment` property that is evaluated has an object of that type in its
  environment, whether or not it reads the property. The probe was discarded through `tools/conform`.
- `required_object_held_back` stops one step short: the same kind of view value is built with no object but not put in the hierarchy,
  then mounted with an object it does not read. `optional_missing_object` observes the optional form with no object, and
  `required_object_read` the non-optional form with one.
