<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/KVC

This memo covers key-value coding as the root class `NSObject` supplies it by default. The
topics are reading and writing a property by its name (`value(forKey:)`,
`setValue(_:forKey:)`), the dotted key paths (`value(forKeyPath:)`, `setValue(_:forKeyPath:)`),
the hooks for keys no property answers (`value(forUndefinedKey:)`,
`setValue(_:forUndefinedKey:)`, `setNilValueForKey(_:)`), the batch members
(`dictionaryWithValues(forKeys:)`, `setValuesForKeys(_:)`), the collection operators of key
paths (`@count`, `@sum`, `@avg`, `@max`, `@min`, the union operators), validation, the mutable
collection proxies, and the constants (`NSKeyValueOperator`,
`NSExceptionName.undefinedKeyException`, `NSKeyValueValidationError`).

Everything under "Documented behavior" is my own summary of the cited source. Nothing is
quoted. "Unspecified" marks what the sources leave open. Each item there names the inputs that
tell the possible answers apart and what a probe records (R59). When the oracle disagrees with a
documented statement, the oracle decides (PROMPT.md §3).

## Sources

Fetched 2026-12-12, one page at a time, more than one second apart. I read the reference pages
as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). `api-docs/Foundation.json` gives each
symbol's exact URL under `url`.

| Tag | Source |
|---|---|
| [KVC] | https://developer.apple.com/documentation/objectivec/nskeyvaluecoding (overview, topic lists) |
| [vK] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/value(forkey:) |
| [vKP] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/value(forkeypath:) |
| [dict] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/dictionarywithvalues(forkeys:) |
| [vU] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/value(forundefinedkey:) |
| [sK] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/setvalue(_:forkey:) |
| [sKP] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/setvalue(_:forkeypath:) |
| [sKs] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/setvaluesforkeys(_:) |
| [sNil] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/setnilvalueforkey(_:) |
| [sU] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/setvalue(_:forundefinedkey:) |
| [aiv] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/accessinstancevariablesdirectly |
| [val] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/validatevalue(_:forkey:) and `validatevalue(_:forkeypath:)` |
| [mut] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/mutablearrayvalue(forkey:), and the pages `mutablearrayvalue(forkeypath:)`, `mutablesetvalue(forkey:)`, `mutablesetvalue(forkeypath:)`, `mutableorderedsetvalue(forkey:)`, `mutableorderedsetvalue(forkeypath:)` |
| [legacy] | https://developer.apple.com/documentation/objectivec/nsobject-swift.class/takevalue(_:forkey:) (one of the ten pages under "Deprecated Methods" of [KVC]) |
| [exc] | https://developer.apple.com/documentation/objectivec/key-value-coding-exception-names and https://developer.apple.com/documentation/foundation/nsexceptionname/undefinedkeyexception |
| [info] | https://developer.apple.com/documentation/objectivec/nsundefinedkeyexception-userinfo-keys, with `nstargetobjectuserinfokey` and `nsunknownuserinfokey` |
| [op] | https://developer.apple.com/documentation/foundation/nskeyvalueoperator, its `init(rawvalue:)` and its eleven type-property pages |
| [verr] | https://developer.apple.com/documentation/foundation/nskeyvaluevalidationerror-swift.var |
| [G-basic] | Key-Value Coding Programming Guide, "Accessing Object Properties": https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/KeyValueCoding/BasicPrinciples.html |
| [G-search] | the Guide, "Accessor Search Patterns": https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/KeyValueCoding/SearchImplementation.html |
| [G-ops] | the Guide, "Using Collection Operators": https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/KeyValueCoding/CollectionOperators.html |
| [G-types] | the Guide, "Representing Non-Object Values": https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/KeyValueCoding/DataTypes.html |

The member pages of [KVC] give no introduction versions. The `api-docs` entries reuse the
versions of the other root-class members (`NSObject.copy()`, Foundation/NSObject). The two
ordered-set members and the constants take the versions their own pages give.

## Scope

### The declarations

41 entries of `api-docs/Foundation.json` have `"area": "Foundation/KVC"`:

- 18 members of `NSObject` [KVC]: `value(forKey:)`, `value(forKeyPath:)`,
  `dictionaryWithValues(forKeys:)`, `value(forUndefinedKey:)`, `setValue(_:forKey:)`,
  `setValue(_:forKeyPath:)`, `setValuesForKeys(_:)`, `setNilValueForKey(_:)`,
  `setValue(_:forUndefinedKey:)`, the class property `accessInstanceVariablesDirectly`,
  `validateValue(_:forKey:)`, `validateValue(_:forKeyPath:)`, and the six proxy members
  `mutableArrayValue(forKey:)`, `mutableArrayValue(forKeyPath:)`, `mutableSetValue(forKey:)`,
  `mutableSetValue(forKeyPath:)`, `mutableOrderedSetValue(forKey:)` and
  `mutableOrderedSetValue(forKeyPath:)`.
- `NSExceptionName.undefinedKeyException` [exc] and the global `NSKeyValueValidationError`
  [verr].
- `NSKeyValueOperator` [op] with `init(rawValue:)`, `rawValue`, `==`, `hash(into:)`, its five
  conformances (`Equatable`, `Hashable`, `RawRepresentable`, `Sendable`, `SendableMetatype`)
  and the eleven operators `averageKeyValueOperator`, `countKeyValueOperator`,
  `distinctUnionOfArraysKeyValueOperator`, `distinctUnionOfObjectsKeyValueOperator`,
  `distinctUnionOfSetsKeyValueOperator`, `maximumKeyValueOperator`, `minimumKeyValueOperator`,
  `sumKeyValueOperator`, `unionOfArraysKeyValueOperator`, `unionOfObjectsKeyValueOperator`,
  `unionOfSetsKeyValueOperator`.

The item's goal names the getters, setters, key paths, undefined-key hooks, collection
operators and batch members. Its probes and implementation should cover those first.
Validation and the proxies are declared so the class has the whole protocol, but they can be
implemented later. Their open points are listed below (V, M).

### What Nashi declares

- `Sources/Foundation/Root/include/Foundation/NSKeyValueCoding.h` declares the category
  `NSObject (NSKeyValueCoding)` with every member except the two ordered-set proxies. It also
  declares the string-backed type `NSKeyValueOperator` as `swift_newtype(enum)`, so Swift sees
  a struct with `init(rawValue:)` and no unlabeled `init(_:)`, matching [op].
- `Sources/Foundation/Root/KeyValueCoding.m` holds the category's bodies. All of them are
  `NASHI_UNIMPLEMENTED("<Type.member>")`.
- `Sources/Foundation/Root/KeyValueCoding.swift` declares the ordered-set proxies as `@objc`
  members of an `NSObject` extension, because `NSMutableOrderedSet` is a Swift class here. It
  also declares the twelve constants and `NSKeyValueValidationError` as computed properties
  whose bodies are `nashiUnimplemented`. Their raw values are oracle questions (C1–C3), so no
  value is written down before a golden gives it.
- NSArray, NSSet and NSDictionary already declare their own `valueForKey:` and
  `setValue:forKey:` (their areas). Those now override the category's members. Code in those
  classes that passes a key on to the root class reaches this area's members.

### Not in this area

- The overrides of `value(forKey:)` / `setValue(_:forKey:)` on NSArray, NSSet, NSDictionary and
  NSMutableDictionary: Foundation/NSArray, Foundation/NSSet, Foundation/NSDictionary. The
  overrides on `NSOrderedSet` (documented under `foundation/nsorderedset/value(forkey:)` and
  `setvalue(_:forkey:)`) are not declared yet. They belong to Foundation/NSOrderedSet.
- Key-value observing (`NSKeyValueObserving`, `observe(_:options:changeHandler:)`): a separate
  area.
- The ten members under "Deprecated Methods" of [KVC] (`takeValue(_:forKey:)`,
  `storedValue(forKey:)`, ...): [legacy] marks them deprecated in the version that introduced
  them on iOS, with no text. They are not declared.
- The userInfo keys `NSTargetObjectUserInfoKey` and `NSUnknownUserInfoKey` [info]: their pages
  give no Swift declaration, and a Swift program cannot catch the exception that carries them.
  They are not declared.

## Documented behavior

### Keys and key paths

- B1. A key is a string naming a property, normally the property's own name. The guide expects
  keys to be ASCII, without whitespace, and usually lowercase-initial [G-basic].
- B2. A key path is a string of keys separated by dots. The first key applies to the receiver,
  and each later key applies to the value the previous key produced [G-basic] [vKP].
- B3. `value(forKeyPath:)` gets each intermediate object with `value(forKey:)` and returns
  `value(forKey:)` of the last key on the last object [vKP]. `setValue(_:forKeyPath:)` walks
  the same way and sends `setValue(_:forKey:)` to the final object [sKP]. Without an accessor,
  the destination keeps a strong reference to the value; it does not copy it [sKP].
- B4. When a key before the last one in the path names a collection, the result is a
  collection of the values of the rest of the path, one per element. This nests through
  several collections [G-basic].
- B5. An object in the path that cannot answer its key receives `value(forUndefinedKey:)` (or,
  when setting, `setValue(_:forUndefinedKey:)`) [G-basic].

### The getter: `value(forKey:)` [vK] [G-search]

- G1. Accessor methods are tried first, in the order `get<Key>`, `<key>`, `is<Key>`,
  `_<key>`. The first one found is called.
- G2. Next, if the class has `countOf<Key>` and at least one of `objectIn<Key>AtIndex:` and
  `<key>AtIndexes:`, the getter returns a proxy that behaves as an `NSArray` and forwards to
  those methods. The proxy also uses `get<Key>:range:` if it exists.
- G3. Next, if the class has all of `countOf<Key>`, `enumeratorOf<Key>` and `memberOf<Key>:`,
  the getter returns a proxy that behaves as an `NSSet`.
- G4. Next, if `accessInstanceVariablesDirectly` is true, instance variables are tried in the
  order `_<key>`, `_is<Key>`, `<key>`, `is<Key>`.
- G5. An object result is returned as is. A scalar that NSNumber can hold comes back as an
  NSNumber. Any other non-object value comes back as an NSValue [G-search] [G-types].
- G6. If nothing is found, the getter calls `value(forUndefinedKey:)` [vU].
- G7. In the placeholders, `<Key>` is the key with its first letter uppercased and `<key>` is
  the key as given. For key `hidden`, the names are `hidden` and `isHidden` [G-search].

### The setter: `setValue(_:forKey:)` [sK] [G-search] [G-types]

- T1. The setter calls the first of `set<Key>:` and `_set<Key>` that exists.
- T2. Otherwise, if `accessInstanceVariablesDirectly` is true, it writes the first instance
  variable found in the order `_<key>`, `_is<Key>`, `<key>`, `is<Key>`. The variable then
  holds a strong reference to the value.
- T3. Otherwise it calls `setValue(_:forUndefinedKey:)` [sU].
- T4. For a property that is not an object, the setter unwraps the value by sending it the
  matching `<type>Value` message (`intValue`, `doubleValue`, ...). On iOS a `BOOL` property is
  read with `boolValue`, so an NSString such as "YES" is acceptable there [G-types].
- T5. A nil value for a non-object property makes the setter call `setNilValueForKey(_:)`.
  By default that raises `NSInvalidArgumentException` [sNil] [G-types].
- T6. [G-types] notes that in Swift all properties are objects. The scalar wrapping in G5 and
  T4 applies only to properties that Objective-C sees as scalars. Swift `@objc` properties of
  type `Int`, `Double` or `Bool` are exposed with scalar accessors. How Swift types map to
  encodings is an oracle question (G8).

### Undefined keys [vU] [sU] [exc] [info]

- U1. By default, `value(forUndefinedKey:)` and `setValue(_:forUndefinedKey:)` raise
  `NSUndefinedKeyException` (`NSExceptionName.undefinedKeyException`). Subclasses may override
  them to answer something else.
- U2. The exception's userInfo names the target object and the failing key [info]. Swift
  cannot catch an Objective-C exception, so for a Swift program the observable effect is that
  the process ends.
- U3. `accessInstanceVariablesDirectly` answers true by default. A subclass may override it to
  answer false, which turns off G4 and T2 [aiv].

### Batch members [dict] [sKs] [G-basic]

- D1. `dictionaryWithValues(forKeys:)` calls `value(forKey:)` once per key and returns a
  dictionary with every key. A nil value appears as `NSNull`.
- D2. `setValuesForKeys(_:)` calls `setValue(_:forKey:)` once per pair. An `NSNull` value is
  passed on as nil.

### Collection operators [G-ops] [op]

- O1. A key path may contain an operator: a word that starts with `@`. The part before it (the
  left path) names the collection, and the part after it (the right path) names the property
  of each element the operator works on. A collection receiver may omit the left path.
  NSObject's `value(forKeyPath:)` implements the operators.
- O2. Every operator except `@count` needs a right path. `@count` returns the element count as
  an NSNumber and ignores any right path.
- O3. `@sum` and `@avg` read the right path of each element, convert it to a double (nil counts
  as 0), and return the total or the arithmetic mean as an NSNumber.
- O4. `@max` and `@min` compare the right path's values with `compare:` and return the largest
  or smallest. Nil values are skipped.
- O5. `@unionOfObjects` returns an array of the right path's values. `@distinctUnionOfObjects`
  returns the same without duplicates.
- O6. `@unionOfArrays` and `@distinctUnionOfArrays` work on a collection of arrays. They
  combine the right path's values of every inner element into one array, the second without
  duplicates. `@distinctUnionOfSets` works the same way on a set of sets and returns an
  NSSet. [op] also names `@unionOfSets`, which the guide does not describe.
- O7. The array and nesting operators raise an exception if a leaf value is nil.
- O8. The guide's examples for O3–O6 give numbers for sample data (13 elements, total 5935,
  mean shown as 456.54 in currency, the distinct payees). A probe may reproduce that data. The
  guide gives no order for the distinct operators.
- O9. [op] lists the eleven operator constants, each described only as the operator it names
  (`@avg`, `@count`, `@distinctUnionOfArrays`, `@distinctUnionOfObjects`,
  `@distinctUnionOfSets`, `@max`, `@min`, `@sum`, `@unionOfArrays`, `@unionOfObjects`,
  `@unionOfSets`).

### Validation [val]

- V0. `validateValue(_:forKey:)` looks for a method `validate<Key>:error:`; in Swift that is a
  throwing `@objc func validate<Key>(_:)` that takes an `AutoreleasingUnsafeMutablePointer`.
  If the method exists, it may replace the value or throw. If it does not exist, validation
  succeeds and the value is unchanged. The key-path form resolves the path with
  `value(forKey:)` and validates the last key.

### Mutable proxies [mut] [G-search]

- M0. `mutableArrayValue(forKey:)`, `mutableSetValue(forKey:)` and
  `mutableOrderedSetValue(forKey:)` always return a mutable proxy. Changing the proxy changes
  the receiver's relationship. The proxy uses, in this order: the indexed or set mutation
  methods (`insertObject:in<Key>AtIndex:` with `removeObjectFrom<Key>AtIndex:`, or
  `insert<Key>:atIndexes:` with `remove<Key>AtIndexes:`; for sets `add<Key>Object:`,
  `remove<Key>Object:`, `add<Key>:`, `remove<Key>:`), then `set<Key>:` (a replacement
  collection for each change), then the instance variable `_<key>` or `<key>` when
  `accessInstanceVariablesDirectly` allows it. If none applies, each mutation sends
  `setValue(_:forUndefinedKey:)`. The key-path forms resolve the path first.

## Means of observation

- Test classes are Swift `NSObject` subclasses written in the probe, with `@objc` properties
  and methods named as G1–G4 and T1–T2 describe. Their own members record which accessor ran
  (a counter or a log array), so G1's order shows up as data.
- Results are recorded through the Swift type of the answer: `is NSNumber`, `as? Int`,
  `as? String`, `is NSNull`, `is NSArray`, `is NSSet`, `(x as? NSNumber)?.objCType` read
  through `String(cString:)`, `type(of:)` only as `is` tests against public classes.
- An exception (U1, T5, O7) cannot be caught in Swift. Such a probe records the values it
  computed before the call and then makes the call as its last statement. The golden records
  that the process ended. Of such a crash, record only that the process ended and the
  precondition (R66).

## Unspecified: confirm with a probe

### K: what the compiler accepts

- K1. One compile probe per entry: assign each member to a variable of its `api-docs` type.
  The conformances are checked with `NSKeyValueOperator.sumKeyValueOperator as any Hashable`
  and similar.
- K2. Whether `validateValue(_:forKey:)` can be called with `&v` where `var v: AnyObject?`.
  Record accepted or the diagnostic.

### G: the getter

- G8. On a class with `@objc var i: Int = 7`, `@objc var d: Double = 1.5`, `@objc var b: Bool
  = true`, `@objc var s: String = "x"`, `@objc var o: String? = nil` and `@objc var r: CGRect`,
  record for each key: whether the value is nil, whether it is an NSNumber, `as? Int` /
  `as? Double` / `as? Bool` / `as? String`, and for numbers the `objCType` string. Answers:
  scalars come back as NSNumber with one of several encodings (`q`, `d`, `c` or `B` for Bool),
  `o` comes back as nil, `r` comes back as an NSValue; or something else.
- G9. Accessor order (G1): one class per subset of the methods `getK()`, `k()`, `isK()`,
  `_k()` (all `@objc`, each returning a distinct Int: 1, 2, 3, 4). Record `value(forKey: "k")`
  for the full set and for each set with the earlier ones removed. Answers: 1, 2, 3, 4 in G1's
  order, or another order.
- G10. Key capitalization (G7): key `k` with only `@objc func getK()`, and key `URL` with
  `@objc var URL`. Record the value or that the process ended.
- G11. Instance variables (G4). A Swift class has a stored property `var _hidden = 5` that is
  not `@objc`. Record `value(forKey: "hidden")`, `value(forKey: "_hidden")` and the same with
  `accessInstanceVariablesDirectly` overridden to false. Answers for each: an NSNumber 5, nil,
  or the process ended (no ivar visible, or an ivar without a usable type).
- G12. Inherited members of NSObject itself: `NSObject().value(forKey:)` with `"description"`,
  `"hash"`, `"self"`, `"superclass"`, `"isProxy"`. Record the type of each answer (String,
  NSNumber with its intValue compared to `hash`, the same object by `===`), or that the
  process ended.
- G13. `value(forKey: "")`: nil, a value, or the process ended.
- G14. Collection proxies (G2, G3): a class with `@objc func countOfItems() -> Int` and
  `@objc func objectInItemsAtIndex(_ i: Int) -> Any`. Record `value(forKey: "items")` with
  `is NSArray`, its count and its elements. Also a class with the three set methods, with
  `is NSSet` and count.
- G15. `accessInstanceVariablesDirectly` on `NSObject` and on a subclass that does not
  override it: true or false.

### S: the setter

- S1. Setter order (T1): a class with `@objc func setK(_:)` and `@objc func _setK(_:)` that
  log their calls. Record which ran.
- S2. Unwrapping (T4) into `@objc var i: Int`: setting `NSNumber(value: 3)`, `3.9 as
  NSNumber`, `"12" as NSString`, `true as NSNumber`. Record `i` after each, or that the process
  ended. Answers for the string: 12, 0, or the process ended.
- S3. `@objc var b: Bool`: setting `"YES"`, `"no"` and `NSNumber(value: 2)`. Record `b`.
- S4. A nil value for `@objc var i: Int` (T5). In one probe, a subclass overrides
  `setNilValueForKey(_:)` to set `i = -1`: record `i` and the key passed in. In another,
  without the override, the process ends (record that only).
- S5. A nil value for `@objc var o: String?`: record that `o` is nil afterwards.
- S6. The value goes through the setter: with `@objc var s: String { didSet { log } }`, record
  the log after `setValue("v", forKey: "s")`.

### P: key paths

- P1. `value(forKeyPath: "a.b.c")` through three objects; `"a"` alone; a path whose middle
  value is nil (`a.b` with `b == nil`): nil or the process ended.
- P2. Through a dictionary: an object whose `@objc var info: NSDictionary` holds `"k": 1`.
  Record `value(forKeyPath: "info.k")` and `value(forKeyPath: "info.missing")` (nil or
  something else).
- P3. Through a collection (B4): `"items.name"` where `items` is an NSArray of three objects,
  one of which has `name == nil`. Record `is NSArray`, the count and the elements, with
  `is NSNull` for the nil one.
- P4. Malformed paths: `""`, `"."`, `"a."`, `".a"`, `"a..b"`. For each, record nil, a value,
  or that the process ended (one probe per path).
- P5. `setValue(_:forKeyPath:)` with `"a.b"`: record `a.b` afterwards. With a collection in
  the middle (`"items.name"`), record each element's name.

### O: collection operators

For each item, the receiver is an immutable `NSArray` (and, where noted, an `NSSet`) of
objects with `@objc var n: NSNumber?` and `@objc var name: String?`.

- O10. `@count` on `[1, 2, 3]`, on the empty array, and `@count.n` (right path ignored?).
  Record `as? Int`.
- O11. `@sum.n` and `@avg.n` on `[1, 2, 4]`, on `[1, nil, 4]` and on the empty array.
  Record nil-ness, `is NSDecimalNumber`, `as? Double`, and `objCType`. Answers for the empty
  array: 0, nil, or another value. Whether the result class is NSNumber or NSDecimalNumber
  decides how the implementation sums.
- O12. `@max.n` and `@min.n` on `[3, nil, 1, 2]` and on the empty array. Record nil-ness and
  `as? Int`. Also `@max.name` on strings, recording `as? String`.
- O13. `@unionOfObjects.name` and `@distinctUnionOfObjects.name` on
  `["b", "a", "b", "c"]`. Record the element sequence in order (the distinct form's order is
  not documented: insertion order, sorted, or hash order), and the count.
- O14. `@unionOfObjects.name` when one element has nil (O7): the process ends, or the result
  skips the nil, or the result holds NSNull.
- O15. `@unionOfArrays.name`, `@distinctUnionOfArrays.name` on an array of two arrays.
  `@distinctUnionOfSets.name` and `@unionOfSets.name` on a set of two sets: record the result's
  class (`is NSSet` / `is NSArray`) and its sorted contents.
- O16. An operator after a left path: an object with `@objc var items: NSArray`, path
  `"items.@sum.n"` and `"items.@count"`.
- O17. An operator sent to a non-collection: `obj.value(forKeyPath: "@count")` on a plain
  NSObject subclass. Record a value, nil, or that the process ended.
- O18. An unknown operator `"@foo.n"` on an array: a value, nil, or the process ended.
- O19. The operators on an `NSSet` receiver: `@count`, `@sum.n`, `@max.n`,
  `@distinctUnionOfObjects.name` (record the result's class).

### D: batch members

- D3. `dictionaryWithValues(forKeys: ["s", "o"])` where `o` is nil: record the count,
  `d["s"] as? String` and `d["o"] is NSNull`.
- D4. `setValuesForKeys(["s": "v", "o": NSNull()])`: record `s` and whether `o` is nil.
  `["i": NSNull()]` for an Int property: does it reach `setNilValueForKey` (observe it with an
  override that logs)?
- D5. The order of calls in D4 for a two-key dictionary is not documented. Do not record it.
  Record only the final state.

### U: undefined keys

- U4. A subclass overrides `value(forUndefinedKey:)` to return `"u:" + key`. Record
  `value(forKey: "nope")` and `value(forKeyPath: "nope.x")` (does the override's string then
  answer `x`?, a value or the process ended).
- U5. A subclass overrides `setValue(_:forUndefinedKey:)` to log the key. Record the log after
  `setValue(1, forKey: "nope")` and after `setValuesForKeys(["nope": 1])`.
- U6. Without overrides, `value(forKey: "nope")` on an NSObject subclass ends the process. One
  bounding probe records the values computed first, then makes the call.
- U7. A Swift property that is not `@objc` (`var plain = 1`) asked by key: a value or the
  process ended (G4 reaches the ivar `plain` only if the runtime describes it).

### V: validation

- V1. No `validate<Key>` method: `try validateValue(&v, forKey: "s")` does not throw, and `v`
  is unchanged (`===` the original).
- V2. With `@objc func validateS(_ p: AutoreleasingUnsafeMutablePointer<AnyObject?>) throws`
  that replaces the value with `"fixed"`: record `v`. With one that throws
  `NSError(domain: "d", code: 7)`: record the caught error's domain and code.
- V3. `validateValue(_:forKeyPath:)` with `"a.s"` reaches the validator of `a`: record its log.

### M: mutable proxies

- M1. `mutableArrayValue(forKey: "items")` with only `@objc var items: [String]`: append `"x"`
  through the proxy, then record `items`. Also record the proxy's `count` before and after.
- M2. The same with indexed mutation methods present: record which methods ran.
- M3. `mutableSetValue(forKey:)` and `mutableOrderedSetValue(forKey:)` the same way, with
  `NSSet` / `NSOrderedSet` properties.
- M4. A key no property answers: creating the proxy succeeds, and the first mutation ends the
  process. Record the values before the mutation.

### C: constants

- C1. `rawValue` of each of the eleven `NSKeyValueOperator` constants. The pages describe each
  only by its operator, so the strings must be recorded whole: all eleven, one record each
  (R68). Candidates: the operator with its `@` (`"@avg"`) or without it.
- C2. `NSExceptionName.undefinedKeyException.rawValue`.
- C3. `NSKeyValueValidationError`: its Int value.

## Boundaries and interactions of each symbol

| Symbol | Happy path | Edge (empty / nil) | Error |
|---|---|---|---|
| `value(forKey:)` | G8, G9, G12 | G13, S5 (nil property) | U6 |
| `setValue(_:forKey:)` | S1, S2, S6 | S4, S5 | U5 |
| `value(forKeyPath:)` | P1, P2, P3, O10–O16 | P1 (nil middle), O10/O11 empty | P4, O17, O18 |
| `setValue(_:forKeyPath:)` | P5 | — | P4 |
| `value(forUndefinedKey:)` | U4 | — | U6 |
| `setValue(_:forUndefinedKey:)` | U5 | — | U6 analog |
| `setNilValueForKey(_:)` | S4 (override) | — | S4 (default) |
| `dictionaryWithValues(forKeys:)` | D3 | empty key list | U6 analog |
| `setValuesForKeys(_:)` | D4 | `[:]` | U5 |
| `accessInstanceVariablesDirectly` | G15 | — | G11 |
| `validateValue` (both) | V1, V2, V3 | — | V2 (throwing) |
| proxies (six) | M1–M3 | empty relationship | M4 |
| constants | C1–C3 | — | — |

## Observed

No golden of this area exists yet. Earlier areas' goldens send keys to the root class's getter:

- Foundation/NSArray/v2_value_forKey_nested_length: `value(forKey: "length")` on an `NSArray`
  of two `NSArray`s of `NSString` answers arrays of the strings' lengths (`[[1], [1, 2]]`).
  The innermost step is the root getter of an NSString for key `length`, which answers a
  number (G1 with `<key>`, G5).
- Foundation/NSDictionary/l4_value_forKey_at_count and l4_value_forKey_at_allKeys: an
  `NSDictionary` of three entries asked for `"@count"` answers 3, and asked for `"@allKeys"`
  answers an array of 3. The NSDictionary page sends such keys, without the `@`, to the
  inherited getter. These are therefore the root getter's answers for `count` and `allKeys` on
  a dictionary.

## Not probed

Everything under "Unspecified" is not probed. The inputs that settle each item are given
there.

## Ended the process

On the oracle, an uncaught Objective-C exception from KVC ends the host process; Swift cannot
catch it. Observed calls (receiver: an NSObject subclass or a collection; the calls were last
in their probe, and the probes are discarded):

- `value(forKey:)` on a receiver with no accessor, ivar or `valueForUndefinedKey:` override,
  also for the key `""`; likewise `value(forKeyPath:)` with a key path made of `.` only, empty,
  or with a leading, trailing or doubled dot (the empty segment becomes an undefined key).
- `setValue(_:forKey:)` for a missing key without a `setValue:forUndefinedKey:` override.
- `setValue(nil, forKey:)` on a scalar property without a `setNilValueForKey:` override.
- `value(forKeyPath: "@count")` on a plain object (the operator is read as a key).
- `value(forKeyPath:)` with an unknown operator, or `@unionOfObjects`-style operators the
  receiver class does not implement (`NSSet` and `@unionOfSets`): NSInvalidArgumentException.

Precondition (general): the key or operator is not handled by the receiver and no override
turns the failure into a value. Public probes one step short: the keys that exist, overrides
of `valueForUndefinedKey:`, `setValue:forUndefinedKey:` and `setNilValueForKey:` (`s4_nil_override`,
the U and M probes), and operators on collections that support them.
