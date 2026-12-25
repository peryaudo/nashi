<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/AppStorage

The behavior this area covers is in [the memo](../../spec/SwiftUI/AppStorage.md). The following members beside it are not covered and have no
declaration on the target:

- The `AppStorage` initializers for `PersistentIdentifier` and `PersistentIdentifier?`.
- The `AppStorage` initializers for `TabViewCustomization`, `TableColumnCustomization` and `ToolbarLabelStyle`.
- `SceneStorage`.

## Not verified against the oracle

- The cases under "Not probed" of the memo: `Scene.defaultAppStorage(_:)`, changes by another process and the diagnostic for another raw value type.
- A review finding that names a holdout probe is open, not verified against the oracle: What an `AppStorage` property that is not mounted reads after it or another property has written its key, and the key is then removed by writing `nil` through an optional property while a value is registered for it.
- Open: an unmounted property with a value registered for its key, after a write through it or through another property and then `nil` through an
  optional property. What the non-optional and optional forms, new and already read, and the store's `object(forKey:)` give after each step is not
  recorded. The memo's U10 and U6 lead to the registered value with no stored object.
- Open: a key that starts with `"@"` and has no dot, changed with `set` on the property's own store, in a view then evaluated for a `@State`
  change. The value `body` shows is not recorded; the target shows the value it last read.
- Open: a dotted key changed through an object of the suite never given to a property, in a view then evaluated for a `@State` change, and the
  earlier value then written back through the property's store. Neither the value shown nor the evaluations are recorded. The target shows the
  value it last read; no recording covers the write back.
- Open: a dotted key read by two views of one suite, each with its own `store` object, written through one view's property and through its store
  object. Which views are evaluated and what they show is not recorded. The target evaluates a view for a changed value of its key or a post of
  its own store object.
