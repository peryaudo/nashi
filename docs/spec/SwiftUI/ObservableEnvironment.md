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

## Unspecified: confirm with a probe

- U1. A non-optional `@Environment(T.self)` with no object: does the process end when the view is mounted, or only when `wrappedValue` is read?
  Probes: the property declared and never read, against the same read; the bounding case is the optional form, which gives `nil`.
- U2. `environment(nil)` as an inner modifier under an outer object of the same type: the reader gets `nil` (D1) or the outer object.
- U3. Which type is the key when the static type differs from the dynamic one: put a subclass instance typed as its superclass, and the other
  way round, and read both types optionally. The answers (superclass found, subclass found, both, neither) separate static from dynamic keys.
- U4. Two objects of one type by two modifiers on one chain, and nested on different levels: the inner one (D2 and [ViewCore](ViewCore.md)) or not.
  Two different types side by side both arrive.
- U5. Counts after a change of a read property and of an unread one, for the reader, for the view that put the object in (which does not read), and
  for an intermediate view that passes it through (D8–D10 say what changes, not how many evaluations).
- U6. Several writes to read properties in one step: one more evaluation or several.
- U7. A write of an equal value, and of a different one that compares equal (custom `==`), to a read property (D20).
- U8. A parent evaluated again for an unrelated reason that puts the same instance in: is the reader evaluated again, on the first such change
  and on the second? The same with a view storing a `Bindable` property given the same object, and with a child that declares the environment
  property but reads nothing of the object.
- U9. The parent replaces the object with another instance (also an instance that compares equal to the old one): which readers are evaluated
  again, what they read, and whether a later change of the old instance still evaluates anything.
- U10. Whether making `$object.property` (without reading it) creates a dependency: change the property afterwards and count the view that
  only passes the binding, against the child that reads it.
- U11. A write through a `Bindable` binding, from `body`-held locals and from a stored `@Bindable` property: the value on the object, and the counts of
  the view that reads it and of those that do not. A nested path `$object.inner.value` through `Binding`'s own subscript.
- U12. `@Environment` values of an observable type read outside `body` (in `onAppear` or an action): the current object; such a read creates
  no dependency (count after a later change).
- U13. Objects across presentation boundaries: what an optional read gets in the content of a sheet, a full-screen cover and a pushed
  destination of a view under `environment(_:)`.
- U14. `Scene.environment(_:)` under a `View.environment(_:)` of the same type, and alone (a probe mounts views; this may need an app recording).
- U15. `Bindable.id` of an `Identifiable` object equals the object's `id`; whether `Bindable` of a non-`Identifiable` or non-`Sendable` object
  conforms to the protocol (compile probes).
- U16. Whether a parent can pass `$bindable` to a child's `@Bindable` parameter, and `Bindable(projectedValue:)` (compile probe).

## Probes and what they leave open

The probes are under `conformance/probes/SwiftUI/ObservableEnvironment/`, their goldens under
`conformance/goldens/SwiftUI/ObservableEnvironment/`. `required_object_held_back` still needs a golden.

- U14 has a compile probe only: a probe mounts views and cannot run a scene, so which object wins under `Scene.environment(_:)`
  needs an app recording.
- U13 is probed with a sheet (inside and outside the modifier) and a pushed destination. A full-screen cover is not probed: its
  modifier is not declared on the target and is not a member of this area.
- U1: with no object, a declared and never read property already ends the process (below).

## Ended the process

- Oracle request `001798083194070-e115973c`: a probe mounted, with no object of type `Model` in the environment, a view that declares
  a non-optional `@Environment(Model.self)` property and never reads it, under a parent that then changed its own state. The process
  ended.
  Precondition: a view with a non-optional observable `@Environment` property that is evaluated has an object of that type in its
  environment, whether or not it reads the property. The probe was discarded through `tools/conform`.
- `required_object_held_back` stops one step short: the same kind of view value is built with no object but not put in the hierarchy,
  then mounted with an object it does not read. `optional_missing_object` observes the optional form with no object, and
  `required_object_read` the non-optional form with one.
