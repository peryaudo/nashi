<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/AppStorage

Spec memo for `AppStorage`, the property wrapper over a `UserDefaults` setting, and `defaultAppStorage(_:)` on views and scenes. The store itself
is in [Foundation/UserDefaults](../Foundation/UserDefaults.md) (below: UD), evaluation and identity in [ViewCore](ViewCore.md) and
[Updates](Updates.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/AppStorage.md).

## Scope

What must match: the value read and written for every type in the table under D3, with and without a store and `defaultAppStorage`; what a change
made through `UserDefaults` from elsewhere does; and which writes evaluate which `body` again. At most 40 public probes. Evaluation counts are
exact where a rule is found, otherwise bounded by PROMPT.md §7.6, "When no rule explains the recordings"; how single pixels are drawn is bounded
by "Single pixels in a line of an app". A unit test on the picture of a session finds each part the area draws at its place.

## Sources

Fetched 2026-12-24, one page at a time, in the JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
S stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [type] | S/appstorage |
| [init] | S/appstorage/init(wrappedvalue:_:store:) and its per-type pages (same path with a suffix) |
| [opt] | S/appstorage/init(_:store:) and its per-type pages |
| [wrapped] | S/appstorage/wrappedvalue |
| [projected] | S/appstorage/projectedvalue |
| [view] | S/view/defaultappstorage(_:) |
| [scene] | S/scene/defaultappstorage(_:) |

## Documented behavior

- D1. `AppStorage` is a frozen property wrapper that reflects a value of `UserDefaults` and invalidates the view when that setting changes [type].
- D2. It conforms to `DynamicProperty`, `Sendable` and `SendableMetatype`; the page states no condition on these [type].
- D3. The value types [init] [opt], with the iOS version of each initializer:

  | Value | With a default, `init(wrappedValue:_:store:)` | Optional, `init(_:store:)` |
  |---|---|---|
  | `Bool`, `Int`, `Double`, `String`, `URL`, `Data` | 14.0 | 14.0 |
  | `Date` | 18.0 | 18.0 |
  | `RawRepresentable` with `RawValue == Int` or `String` | 14.0 | 15.0 |

- D4. With a default, the property reads and writes the setting under `key`; the default is what it gives when no value of that type is specified
  for the key [init].
- D5. The optional forms have no default argument; the property is `nil` when there is no value to restore [opt].
- D6. A raw-representable value is stored through its raw value, an integer or a string setting [init] [opt].
- D7. `store: nil`, the default of the argument, uses the store of the environment [init] [opt].
- D8. `defaultAppStorage(_:)` sets the store that `AppStorage` uses inside the view, or inside the scene and its views; with none set, the store
  is `UserDefaults.standard` [view] [scene].
- D9. `wrappedValue` is readable and has a nonmutating setter; `projectedValue` is a `Binding<Value>` [wrapped] [projected].

## Unspecified: confirm with a probe

Probes use keys of their own, remove them at the end and use a named suite where they can, since settings persist between launches (UD). "Stored"
means what `object(forKey:)` and `persistentDomain(forName:)` of the store answer: absent, or a value and its type.

### Values

- U1. No value under the key: the property gives the default (optional: `nil`). After mounting and reading, is the key still absent, written to
  the store's persistent domain, or put into the registration domain? Does the answer change after the property was only declared, not read?
- U2. A value registered with `register(defaults:)` and none set: the property gives the registered value or its own default; optional form: the
  registered value or `nil`.
- U3. What a write stores for each type of D3: the object's type (`Bool` as a Boolean or as 1; `Int`, `Double`; `Date`; `Data`; the raw value of a
  raw-representable), and for `URL` a string, an archived `Data` or else, for a web URL and a file URL, compared with what `set(_:forKey:)` with
  a `URL` stores (UD U10). And what a value stored by `set(_:forKey:)` or `set(url:)` reads back as, per type.
- U4. A stored value of another type, per property type: converted as the typed getter would (UD U6–U11), the default, or `nil`. Inputs: `Int`
  property over `"5"`, `2.67`, `true`; `Bool` over `1`, `2`, `"YES"`; `Double` over `3` and `"1.5"`; `String` over `7` and `true`; `URL` over a
  string; `Data` over a string; `Date` over a `Double`; each once with a default and once optional.
- U5. A raw-representable over a raw value that no case has (`"zz"`, `99`), or over the wrong kind of setting: the default or `nil`; is the stored
  value left as it is?
- U6. Writing `nil` to an optional property: key absent, or something stored; the property then gives `nil` or the registered value (U2).
- U7. Writing the default to an absent key: stored or still absent. Writing the stored value again: whether `didChangeNotification` is posted.
- U8. Two properties on one key with different defaults, nothing stored: does each give its own default, or one the other's? After one writes, does
  the other give that value?
- U9. A read right after a write, in the same action: the new value through the property, its binding and the store. A read right after
  `UserDefaults.set` in the same action: the new value through the property or the old one until the view updates.
- U10. A property in a view value that is built and not mounted: what it reads (default or stored) and whether a write reaches the store. A write
  during `body` evaluation: stored or ignored.

### The store

- U11. Which store is read and written: the `store` argument against the environment's; two `defaultAppStorage` modifiers, nearer against farther,
  on one chain and across levels; a sibling outside the modified view; content of a sheet and a pushed destination under the modifier.
- U12. A `defaultAppStorage` or `store` argument that changes at run time: does the property read the new store, follow its changes, and stop
  following the old one?
  Also a new `UserDefaults` object for the same suite on each evaluation of the parent, as the argument (a `ForEach` row too) and as the
  modifier's store: how often the reader is evaluated, and whether writes through the first and the newest object are followed.
- U13. `Scene.defaultAppStorage` with a view's own modifier inside (needs an app recording; see "Not probed").

### Changes from elsewhere

- U14. After `set` through the same `UserDefaults` object, through another object for the same suite, `removeObject`, `register(defaults:)`,
  `setPersistentDomain` and `removePersistentDomain`: does the reader show the new value, and is it evaluated at once or after the next step?
  Also `register(defaults:)` through another object than the property's store, the same suite's or `standard`.
  Also a write through an object given only to the initializer of a property that never mounts, before and after it is given.
- U15. The same for a write from a background thread.
- U16. Keys containing a dot, a leading `@` or a space: does a write from elsewhere update the view as for a plain key? Compare `"a.b"`, `"@a"`,
  `"a b"` with `"ab"`, each written both through the property and through the store.
  Also an equal value written through the property on a dotted key, against a plain one.
- U17. A write of the same key in a different store, and a suite added to `standard` with `addSuite(named:)` whose value changes: do readers of
  `standard` update?

### Evaluations

Count the evaluations of each `body`, one action at a time.

- U18. Write of a new value and of an equal value, through the property, the binding and `UserDefaults.set`; per value type including a
  raw-representable with a custom `==`. A write from elsewhere that changes the stored type but not the decoded value (`1` over `true` for a
  `Bool`).
- U19. A write of another key, and of the same key in another store: any evaluation?
- U20. A view that declares the property and never reads it in `body`; one that reads it only in an action or `onAppear`; one that only makes
  `$value` and passes it on; the child that reads that binding.
- U21. Two views with the same key: which are evaluated after one writes. Several writes in one step, also ending at the old value.
- U22. A parent evaluated again with a child that declares the property: is the child evaluated, on the first such time and on later ones, with the
  same key, default and store; with another default; with another key; with another store.
- U23. A child whose key changes: the value it shows, and whether writes of the old key still evaluate it.
- U24. An absent key and a registered or written value equal to the default: evaluation or not.

### Types

- U25. Whether `AppStorage` is `Sendable` for a non-`Sendable` value, and whether its members can be used outside the main actor (compile probes).
- U26. Which of `Int` and `String` initializers a raw-representable type with another raw value gets: expected a compile error; the diagnostic.

### Open inputs that a probe can reach

These are the entries of "Not probed" and of the gaps file that a view reaches. Each is asked with a default and optional where the input has both.
An evaluation "for another reason" below is one caused by a `@State` change of the same view.

- U29. A dotted key changed through another store object that was given to a property, or changed in another store: is the reader evaluated, and
  what does it show? Also two views of one suite, each with its own `store` object, on one dotted key, written through one view's property and
  through its store object: which views are evaluated and what each shows.
- U30. A key with no dot after `register(defaults:)`, `setPersistentDomain` or `removePersistentDomain` through an object never given to a
  property: evaluated or not, and the value shown at an evaluation for another reason. Also a write through the object of a suite added to
  `standard` with `addSuite(named:)`, for a reader of `standard`.
- U31. A `Date` whose time interval is NaN written over itself, through the property and through the store: an evaluation or none.
- U32. A write inside `withAnimation` that changes a size or an opacity of the dependent content: does `body` show intermediate values over time,
  or the end value at once? Compare with the same change of a `@State`, for a write through the property and through the store.
- U33. A property that is not mounted, with a value registered for its key: after a write through it, or through another property, and then `nil`
  written through an optional property, what each form (new, and already read before the write) and the store's `object(forKey:)` give at each
  step: the registered value, the value last written, or the default.
- U34. A key that starts with `"@"` and has no dot, changed with `set` on the property's own store, and a dotted key changed through an object
  never given to a property, each followed by an evaluation for another reason: the new value or the one read before. Then the earlier value
  written back through the property's store: how many evaluations, and what shows.

## Domain of the rules

The inputs the rules above range over. It is the list to hold a probe set against: a rule seen on one member of a line is not shown for the
others. It states no answer.

- Forms: the 18 initializers of D3, which are nine value types (`Bool`, `Int`, `Double`, `String`, `URL`, `Data`, `Date`, raw value `Int`, raw
  value `String`), each with a default and optional. A raw-representable may be an enumeration or a structure, with its own `==` or not.
- State of the key when read: absent; registered only; stored with the property's type; stored with each other type; both registered and stored.
- Writes through the property and through `$value`: a new value, the stored value again, the default over an absent key, `nil` (optional forms).
- Writes from elsewhere: `set`, `set(url:)`, `removeObject`, `register(defaults:)`, `setPersistentDomain`, `removePersistentDomain`; through the
  property's store object, another object of the suite that a property was or was not given, another store; on the main or a background thread;
  inside an action or between actions.
- Store: none given (`standard`), the argument, the modifier, both, nested modifiers; inside a sheet or destination; changed while mounted, to
  another suite or to a new object of the same suite.
- Keys: plain, with a space, a dot, a leading `"@"`, a later `"@"`, both `"@"` and a dot.
- Readers: in `body`, through a binding in a child, only in an action, not at all, several on one key; a parent evaluated again; a changed key.
- Sequences: a change that nothing evaluated for, then another evaluation, then a write back of the earlier value.

The entries of "Not probed" that a view can reach belong to this domain too.

## Compile probes named by the API entries

`api-docs/SwiftUI.json` names `compile_value_initializers`, `compile_optional_initializers`, `compile_members`,
`compile_conformances_AppStorage` and `compile_default_store` under `conformance/probes/SwiftUI/AppStorage/`.
The two `defaultAppStorage` entries are filed under the areas `SwiftUI/View` and `SwiftUI/Scene`; their compile probe stays in this area.

## Answered by the oracle

Probe names are those of `conformance/probes/SwiftUI/AppStorage/`.

### Values

- U1. An absent key gives the default, or `nil`, and mounting and reading store nothing in any domain (`default_absent_key`,
  `optional_absent_key`).
- U2. A registered value is what both forms give over their default, for every type, a `URL` registered as a path string included
  (`registered_fallback_values`, `registered_other_types`). A stored value hides a registered one even when it is of another type: what shows is
  what the typed getter makes of the stored value, and the registered value shows once the key is removed (`stored_over_registered`).
- U3. A value is stored as itself, a raw-representable as its raw value and a `URL` as `set(_:forKey:)` of a `URL` stores it: archived data for
  a web URL, a path string for a file URL (`written_value_forms`, `url_written_form`). Reading follows `url(forKey:)`, so a stored string is a file
  path and data that is no archived URL gives the default or `nil` (`url_read_back`).
- U4. A present value is read as the typed getter reads it: `Int` over `"5"`, `2.67` and `true` is 5, 2 and 1, `Bool` over `1`, `2` and `"YES"`
  is true, `Double` over `3` and `"1.5"` is 3.0 and 1.5, `String` over `7` and `true` is `"7"` and `"1"`. `Int` over data is 0, not the default.
  `URL` over a number, `Data` over a string and `Date` over a number give the default or `nil`. The optional forms agree (`mismatched_numbers`,
  `mismatched_numbers_optional`, `mismatched_objects`, `externally_stored_values`). A string that is no number (`"41xy"`) is 0 for `Int` and its
  leading number for `Double`; data, a date, an array or a dictionary is 0, `false` or 0.0. `String`, `Data`, `Date` and `URL` over an array or a
  dictionary give the default or `nil` (`numbers_from_other_objects`, `objects_from_other_objects`).
- U5. A raw value that no case has gives the default or `nil`. A number under a `String` raw value is read as its string and the string `"3"` under
  an `Int` raw value as 3 (`unknown_raw_values`). The raw value is read with the typed getter, so data, an array or a date under an `Int` raw
  value is the case 0 if the type has one, not the default (`raw_cases_from_other_objects`). A structure with a failable `init(rawValue:)`
  behaves as an enumeration does (`structure_raw_values`).
- U6. Writing `nil` removes the key; a registered value then shows (`nil_write_removes`, `optional_forms_storing`).
- U7. Every write is stored and posts `didChangeNotification`, also the default over an absent key and an equal value
  (`default_and_repeat_writes`).
- U8. Each property on a key gives its own default while nothing is stored (`two_defaults_one_key`).
- U9. A write through the property or binding is read back at once. After `set` or `removeObject` on the store in the same action the property
  still gives the value it had (`read_after_write`).
- U10. A property that is not mounted reads and writes its `store` argument, or else `UserDefaults.standard` (`unmounted_property`). A write
  during `body` is stored, read back at once and evaluates the view again (`write_during_body`).

### The store

- U11. The `store` argument wins over the environment, and the nearest `defaultAppStorage` wins; sheets and pushed destinations take the
  environment of where they are declared (`store_selection`, `store_in_presentations`).
- U12. Another argument or environment store is read and followed, and the old one no longer (`argument_store_changes`,
  `environment_store_changes`).
  A new object for the same suite counts as another store: a view handed one on every evaluation of its parent is evaluated twice each time and
  then rests, a `ForEach` row included (the same two probes). A `ForEach` calls its content twice for each element at first
  (ViewCore V5) and the views of the first call are the mounted ones: a write through the row's first object is followed.

### Changes from elsewhere

How a change is heard depends on the key:

| Key | Heard |
|---|---|
| no dot, no leading `"@"` (a later `"@"` or a space included) | a set or removal through any object of the suite; and the changes posted by an object ever given to a property |
| with a dot (also with a leading `"@"`) | only the changes posted by a store object |
| leading `"@"`, no dot | none |

- U14. A view follows `set`, `removeObject`, `register(defaults:)`, `setPersistentDomain` and `removePersistentDomain` through its own store
  object, evaluated after the action and not inside it (`outside_changes`, `background_removal_and_registration`). A key with no dot also follows
  `set` and `removeObject` through an object never given to a property, but not `setPersistentDomain` through one
  (`unheard_change_written_back`, `keys_with_later_at_signs`). A dotted key does not follow a write through an object never given to a property,
  or given only to one that never mounts, nor `register(defaults:)` through another object or `standard` (`outside_changes`). A view follows
  writes through any other object of its suite that was ever given to a property of a view, one since replaced included
  (`argument_store_changes`, `environment_store_changes`; their key has no dot).
- U14a. A property gives the value it last heard of: after a change it did not hear, an evaluation for another reason still gives the earlier
  value, and writing that value back evaluates nothing (`unheard_change_written_back`).
- U15. A write from a background thread reaches the view later, not before the writer returns (`background_thread_write`).
- U16. A key with a space, or with an `"@"` after the first character, behaves as a plain one. A key that starts with `"@"` and has no dot never
  evaluates its view, not even after the property's own write. A view with a dotted key, one that also starts with `"@"` included, is evaluated
  after every change its store object posts, also of other keys and also a write of an equal value (`punctuated_keys`, `equal_write_dotted_key`,
  `keys_with_later_at_signs`).
- U17. Another key and another store evaluate nothing (`evaluations_unrelated_keys`). `addSuite(named:)`, `removeSuite(named:)` and a write
  through the added suite's object evaluate no reader of a dotted key on `standard` (`added_suite_changes`).

### Evaluations

- U18. A change of the stored reading evaluates the readers once, an equal value none, whether written through the property, the binding or the
  store. The comparison is of what is stored, not of a raw-representable's `==`, and `1` over `true` is equal for a `Bool`
  (`evaluations_by_writer`, `evaluations_of_equal_values`, `evaluations_custom_equality`).
- U20. Only a view that reads the value in `body`, itself or through the binding, is evaluated (`evaluations_without_body_read`).
- U21. All readers of a key are evaluated; several writes in one action give one evaluation, also when they end at the old value
  (`evaluations_shared_and_batched`).
- U22. A child that declares the property is evaluated on every evaluation of its parent; with another key or store it is evaluated twice, with
  another default once (`evaluations_parent_update`).
- U23. A child with a new key shows its value, after two evaluations, and writes of the old key no longer evaluate it (`child_key_change`).
- U24. A key that becomes present evaluates the readers even with a value equal to the default, registered or written
  (`evaluations_value_equals_default`, `default_and_repeat_writes`).
- U27. A stored value that changes between two that are no case of a raw-representable, or to or from absence, evaluates the readers, though they
  show the default throughout. A `Double` NaN set again over a NaN evaluates nothing (`unrecognized_and_unordered_changes`).
- U28. A write through a binding is stored as one through the property is (`binding_writes_and_defaults`, `writes_inside_an_animation`).

### Types

- U25. `AppStorage<Value>` is not `Sendable` when `Value` is a non-`Sendable` class: the compiler rejected a probe that required it, against D2.
  Its members can be used outside the main actor (`compile_members`).

## Not probed

- `Scene.defaultAppStorage(_:)` (D8, U13): a probe cannot run a scene. An app recording that reads a key in the window, with the scene modified and
  with and without an inner modifier on the view, would settle it.
- A property of a `Scene` given another key or store: the target follows the new one without a second evaluation of the scene, which would
  evaluate the app's body again and build another store without end. A probe cannot run a scene.
- A change made by another process or an app extension sharing an app group: needs two processes on one store.
- U26: a probe cannot record a diagnostic, and one that does not compile stops the oracle run of the whole area. The declarations have only the
  `Int` and `String` initializers, after D3.
- A dotted key when another store object that was given to a property, or another store, changes: the target evaluates only for a changed value of
  its key or a post of its own store object.
- A key with no dot when `register(defaults:)`, `setPersistentDomain` or `removePersistentDomain` goes through an object never given to a
  property: only `setPersistentDomain` is recorded as unheard, and the target hears none of them. A write through the object of an added suite to
  such a key on `standard`: the target does not hear it.
- A `Date` NaN written twice: the target counts it as equal.
- A write inside `withAnimation`: whether the dependent content animates.
- A property that is not mounted, after it or another property wrote its key and the key was then removed by writing `nil` through an optional
  property over a registered value: the target reads the store each time, so it gives the registered value. Reading both forms of an unmounted
  property after each of those steps would settle it.
- A key that starts with `"@"` and has no dot, or a dotted key after a write through an object never given to a property, when the view is
  evaluated for another reason: the target shows the value it last read. A view with a `@State` beside the property would settle both.
