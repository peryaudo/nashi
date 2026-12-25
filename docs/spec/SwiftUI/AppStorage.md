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
- U13. `Scene.defaultAppStorage` with a view's own modifier inside (needs an app recording; see "Not probed").

### Changes from elsewhere

- U14. After `set` through the same `UserDefaults` object, through another object for the same suite, `removeObject`, `register(defaults:)`,
  `setPersistentDomain` and `removePersistentDomain`: does the reader show the new value, and is it evaluated at once or after the next step?
- U15. The same for a write from a background thread.
- U16. Keys containing a dot, a leading `@` or a space: does a write from elsewhere update the view as for a plain key? Compare `"a.b"`, `"@a"`,
  `"a b"` with `"ab"`, each written both through the property and through the store.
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

## Compile probes named by the API entries

`api-docs/SwiftUI.json` names `compile_value_initializers`, `compile_optional_initializers`, `compile_members`,
`compile_conformances_AppStorage` and `compile_default_store` under `conformance/probes/SwiftUI/AppStorage/`.

## Answered by the oracle

- U25, first half: `AppStorage<Value>` is not `Sendable` when `Value` is a non-`Sendable` class. The compiler rejected a probe that required it
  ("does not conform to the 'Sendable' protocol"), against D2, so the conformance holds where `Value: Sendable`.

## Not probed

- `Scene.defaultAppStorage(_:)` (D8, U13): a probe cannot run a scene. An app recording that reads a key in the window, with the scene modified and
  with and without an inner modifier on the view, would settle it.
- A change made by another process or an app extension sharing an app group: needs two processes on one store.
- U26: a probe cannot record a diagnostic, and one that does not compile stops the oracle run of the whole area. The declarations have only the
  `Int` and `String` initializers, after D3.
