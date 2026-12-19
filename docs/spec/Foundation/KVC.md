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

40 entries of `api-docs/Foundation.json` have `"area": "Foundation/KVC"`:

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
- Members of `NSKeyValueOperator` [op]: `init(rawValue:)`, `rawValue`, `==`, `hash(into:)`, five
  conformances (`Equatable`, `Hashable`, `RawRepresentable`, `Sendable`, `SendableMetatype`)
  and the eleven operators `averageKeyValueOperator`, `countKeyValueOperator`,
  `distinctUnionOfArraysKeyValueOperator`, `distinctUnionOfObjectsKeyValueOperator`,
  `distinctUnionOfSetsKeyValueOperator`, `maximumKeyValueOperator`, `minimumKeyValueOperator`,
  `sumKeyValueOperator`, `unionOfArraysKeyValueOperator`, `unionOfObjectsKeyValueOperator`,
  `unionOfSetsKeyValueOperator`. The struct itself is listed in `Foundation/TypeIndex`.

The public probes cover the root methods, validation and mutable relationships as well as
the constants. See the oracle answers below for the cases exercised.

### What Nashi declares

- `Sources/Foundation/Root/include/Foundation/NSKeyValueCoding.h` declares the category
  `NSObject (NSKeyValueCoding)` with every member except the two ordered-set proxies. It also
  declares the string-backed type `NSKeyValueOperator` as `swift_newtype(enum)`, so Swift sees
  a struct with `init(rawValue:)` and no unlabeled `init(_:)`, matching [op].
- `Sources/Foundation/Root/KeyValueCoding.m` implements lookup, boxing and unboxing, paths,
  validation and batch operations. `KeyValueProxies.m` supplies live array and set views.
  Array and ordered-set edits share the indexed mutation search. All three mutable
  proxies copy the current collection for a setter and edit a direct ivar in place.
  An insertion or append through a proxy backed by a nil array or ordered-set
  ivar installs a new mutable collection, as does adding to a nil set ivar.
  For direct object writes, Nashi uses the stored property's strong ownership
  attribute when the declaring class has no strong ivar layout. The Nashi
  compiler emits this combination for Swift properties such as those in M0.
  Without mutation accessors, a setter or a usable ivar, all three proxies read
  the current value through `value(forKey:)` before sending the edited copy to
  the undefined-key setter (M4).
- `Sources/Foundation/Root/KeyValueCoding.swift` implements selector spelling, collection
  operators and constants. It supplies the ordered-set proxies as `@objc` members of an
  `NSObject` extension because `NSMutableOrderedSet` is a Swift class here.
- O11 uses the `NSDecimalNumber` class described in `NumberFormatter.md` [DN].
  The type check in `o11_sum` requires the public class. KVC passes the computed
  Decimal to the internal convenience initializer `NSDecimalNumber(decimal:)`,
  which retains the decimal and initializes the underlying `NSNumber` with
  its double conversion.
- Nashi lacks `NSException`. The default hooks in U1 and T5 report the unimplemented
  member by name. An unsupported operator or missing required right path reports
  `NSObject.value(forKeyPath:)`. These are Nashi diagnostics.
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

- T1. The setter calls the first of `set<Key>:` and `_set<Key>:` that exists.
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
  returns the same without duplicates. The guide's array result matches an NSArray
  receiver (O13). On the simulator an NSSet receiver returns an NSSet for the distinct
  operator (O19, `o19_set_distinct_union`). The ordinary union on NSSet ended the process.
- O6. `@unionOfArrays` and `@distinctUnionOfArrays` work on a collection of arrays. They
  combine the right path's values of every inner element into one array, the second without
  duplicates. `@distinctUnionOfSets` works the same way on a set of sets and returns an
  NSSet. [op] also names `@unionOfSets`, which the guide does not describe.
- O7. The guide says the array and nesting operators raise an exception if a leaf value
  is nil. The simulator contradicts this for `@unionOfObjects` (O14, `o14_union_nil`)
  and `@distinctUnionOfObjects` (O23, `o23_distinct_union_nil`) on NSArray.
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
  `accessInstanceVariablesDirectly` allows it. If none applies, the guide describes a
  fallback to `setValue(_:forUndefinedKey:)`. On the simulator, adding to an unreadable
  relationship fails in `value(forKey:)` for all three proxy types (M4, "Ended the process").
  The key-path forms resolve the path first.

## Means of observation

- Test classes are Swift `NSObject` subclasses written in the probe, with `@objc` properties
  and methods named as G1–G4 and T1–T2 describe. In `g9_accessor_order` the getters return
  different integers to identify the selected method. In `s1_setter_order` each setter
  appends its own name to a log.
- Results are recorded through the Swift type of the answer: `is NSNumber`, `as? Int`,
  `as? String`, `is NSNull`, `is NSArray`, `is NSSet`, `(x as? NSNumber)?.objCType` read
  through `String(cString:)`, `type(of:)` only as `is` tests against public classes.
- Calls that ended the oracle process have no golden. See "Ended the process" for their
  preconditions.

## Unspecified by the documentation — oracle answers

Probe names below are relative to `Foundation/KVC`.

### Declarations and constants

- K1. The `compile_*` probes each recorded `compiled == true`, including the operator
  conformances and the signatures of the six mutable proxy methods. K2. Passing `&v` for
  `var v: AnyObject?` works for both validation methods (`v1_no_validator`, `v3_key_path`).
- C1. In `c1_operator_raw_values`, the raw strings are `avg`, `count`, `distinctUnionOfArrays`,
  `distinctUnionOfObjects`, `distinctUnionOfSets`, `max`, `min`, `sum`, `unionOfArrays`,
  `unionOfObjects`, `unionOfSets`. None carries the leading @. `c1_operator_init` round-trips
  sum, preserves the unknown string "nonsense" and finds sum unequal to count.
  `c1_operator_hash` finds equal hashes for equal values and two distinct set members.
- C2. `c2_undefined_key_exception` gives `NSUnknownKeyException` as the raw string.
  C3. `c3_validation_error` gives 1024.

### Getters

- G8. `g1_int`, `g2_double`, `g3_bool` and `g7_objc_types` show NSNumber with encodings
  `q`, `d`, `c` for Int, Double and Bool respectively. The integer 7 also casts to Double.
  `g2_double` reads back 1.5 and true gives integer 1 in `g3_bool`.
  `g4_string` reads "x" as String and passes the NSString test.
  In `g5_nil_optional` the unset optional returns nil, fails the NSNull test and reads
  "set" after assignment.
- G8 (structure). In `g6_rect`, reading the property `r` initialized to
  `NSRange(location: 1, length: 3)` returns a non-nil value that passes the NSValue
  test and fails the NSNumber test. For that same range, `g6_range_fields` records
  `objCType` as `{_NSRange=QQ}` and reads location 1 and length 3 from `rangeValue`.
  `g6_point_bytes`, `g6_size_bytes` and `g6_rect_bytes` each record an NSValue
  from `value(forKey:)`. Their oracle encodings are `{CGPoint=dd}`,
  `{CGSize=dd}` and `{CGRect={CGPoint=dd}{CGSize=dd}}` respectively.
  `getValue(_:size:)` returns the point (-2.5, 7.25), size (3.5, 11.25),
  and rectangle with origin (-5.5, 2.25) and size (13.75, 9.5).
- G9. `g9_accessor_order` returns 1, 2, 3, 4 as each earlier method is removed from
  `getK`, `k`, `isK`, `_k`, confirming G1.
- G10. With only `getK` available, `g10_get_prefix` returns 11 for `k`.
  `g10_uppercase_key` returns "u" for the key and property spelled `URL`.
- G11. In `g11_swift_stored_ivars`, the Swift-only properties reach the
  undefined-key override with direct ivar access enabled and with it disabled.
- G12. In `g12_nsobject_keys`, description casts to String, hash as an NSNumber has the
  receiver's hash as its intValue, self preserves identity and isProxy gives false.
- G14. `g14_array_proxy` gets an NSArray of count 3 with elements 10, 20, 30 from count and
  indexed accessors. `g14_set_proxy` gets an NSSet of count 2 from count, enumerator and
  member accessors. The NSArray test is false.
- G15. `g15_access_ivars` records true for NSObject and its plain subclass,
  false for the override.
- G15, G4, T2 (strings). `g15_access_ivars_string` and `g15_access_ivars_mutable_string`
  read the class property on the runtime class of bridged NSString and NSMutableString
  instances (empty, short, long and non-ASCII) and on the two declared classes. Both goldens
  record true for all five cases. Nashi inherits the default class property. Its direct
  KVC lookup excludes implementation storage based on the declaring class's framework
  image. Ivars declared by application subclasses remain eligible under G4 and T2.
- G15, G4, T2 (string subclasses). `g15_subclass_ivar_string` and
  `g15_subclass_ivar_mutable_string` both record true for direct ivar access and an
  empty log of undefined-key calls. With no accessor, the NSString subclass reads
  31 from `_n` and stores 47. The NSMutableString subclass reads −5 from `m` and
  stores 12.
- T2, T3 (read-only `length`). `t3_read_only_length_string` and
  `t3_read_only_length_mutable_string` each record one call to the undefined-key
  setter with `length` after assigning a number to that key. The recorded length
  stays 40 for the immutable string and 80 for the mutable string.
- G4, T2 (range-backed NSValue). `g4_range_value_size`, `g4_range_value_storage` and
  `g4_range_value_encoding` each take an NSValue made with `NSValue(range:)`, put both
  undefined-key hooks on a runtime subclass of its class, then read and write the key
  `size`, `storage` or `encoding`. They record whether the read gives nil, the hook calls
  of the read and of the write, and `rangeValue` after the write. The hooks show whether
  the key reaches them or some implementation storage; the range shows whether a write
  changed the boxed value. All three goldens record a nil read and one call to each
  undefined-key hook with the corresponding key. The recorded range stays
  (100000, 200000) for `size`, (300000, 400000) for `storage`, and
  (500000, 600000) for `encoding`.

### Setters, undefined keys and batch operations

- S1. `s1_setter_order` logs only `setK` with both setters available.
  `s1_underscore_only` logs `_setK` when that is the only setter. S2. `s2_unwrap_int`
  writes 3, 3, 1 for 3, 3.9 and true. `s2_unwrap_string` writes 12 for the string "12".
  `s2_unwrap_double` writes 4.0 and 2.25 for integer and floating-point inputs.
  `s2_unwrap_int_negative` records −2 and −3 after assigning −2.5 and −3.9 to
  an Int, respectively. Both assignments truncate toward zero. The target
  passes this probe using the selected integer setter encoding and NSNumber
  conversion.
- S3. `s3_bool` gives true, false, true for "YES", "no", 2. `s3_int32_string`
  writes 42 for "42". On a computed Swift Bool, `s3_bool_computed` records true
  and false for "YES" and "no", and `s3_bool_computed_number` records true and
  false for 1 and 0. `s3_bool_computed_number_two` records true for 2, and
  `s3_bool_computed_number_256` records true for 256.
  `s3_bool_computed_number_fraction` records true for 0.5, 1e-300 and −0.5.
  `s3_bool_computed_number_beyond_int64` records true for 9.3e18,
  1.8446744073709552e19 and 1e30. `s3_bool_computed_number_nan` and
  `s3_bool_computed_number_infinity` record true for NaN and both infinities.
  `s3_bool_computed_number_negative_zero` records false for −0.0.
  `s3_bool_inherited_setter` records true, false and true for 2, 0 and 0.5.
  `s3_bool_override_setter` records one override call after assigning 2,
  with the override storing false for 2 and true for 0.
  `s3_int8_number` writes 100, −7 and 0 for NSNumber inputs
  100, −7 and 256. See "Ended the process" for NSString assigned to Int8.

  Toolchain patch 0024 distinguishes native Swift Bool accessors with the
  `B` encoding. KVC uses `boolValue` for `B` and `charValue` for the `c`
  encoding of Int8. The focused `PropertyEncodings` toolchain test checks
  both accessor encodings and the property attributes. An earlier direct
  check with the compiler built through patch 0023 emitted `c` for both
  types. The two conversions require distinct metadata to preserve S3's
  Boolean behavior and Int8 truncation.

- S4. `s4_nil_override` delivers
  the key `i` once and the override sets the integer to −1. S5. `s5_nil_optional` clears
  an optional string. S6. `s6_through_setter` records one didSet for "v" and reads "v".
  `s7_set_string` reads back "hello".
- T4 (structure). In `g6_range_set_roundtrip`, after `setValue(_:forKey:)` assigns
  an `NSValue(range:)` with location 7 and length 0, both the property and the
  `rangeValue` read back through `value(forKey:)` give location 7 and length 0.
- S8. The four `s8_responder_to_*` goldens record that the receiver of the conversion
  message was asked and that the destination received the returned structure. Range,
  point and size each give components 3 and 4, and the rectangle gives origin (1, 2)
  and size (3, 4). The source objects answer `rangeValue`, `pointValue`, `sizeValue`
  and `rectValue` respectively. Nashi calls the matching accessor using the
  structure's return convention.
  The `s8_value_to_point`, `s8_value_to_size` and `s8_value_to_rect` goldens also
  show that NSValue boxed with the encoding obtained from the destination's getter
  supplies the assigned bytes.
- S8. For a differently encoded box, `s8_size_value_to_point`, `s8_point_value_to_size`
  and `s8_pair_value_to_point` each preserve both double components. The
  `s8_range_value_to_point`, `s8_range_value_to_size`, `s8_ints_value_to_point` and
  `s8_ints_value_to_size` goldens each give two zeros even though the source words
  hold nonzero double bit patterns. A box with one double gives two zeros in
  `s8_single_value_to_size`. For points, `s8_single_value_to_point` records x = 0 and
  a change from the old y, and `s8_single_value_to_point_y` records y = 0.
  When no typed conversion selector is available, Nashi copies an exact encoding
  match. For point and size, it also copies a foreign struct encoded with two
  double fields and uses zero for incompatible boxes.
- S8. `s8_scalar_value_to_point` and `s8_scalar_value_to_size` assign an NSValue of encoding
  `d` holding 1.5. Both record zero for the first component and a changed second component.
  `s8_scalar_value_to_point_y` records y = 0 for a box holding -2.5.
  `s8_number_value_to_point` and `s8_number_value_to_size` record zero for the first
  component and a changed second component when assigned `NSNumber(value: 1.5)`.
  For a scalar NSValue holding -2.5, `s8_scalar_value_to_size_height` records height = 0.
  For NSNumber holding -2.5, `s8_number_value_to_point_y` records y = 0 and
  `s8_number_value_to_size_height` records height = 0.
- S8. `s8_number_matrix_to_point`, `s8_number_matrix_to_size`,
  `s8_scalar_matrix_to_point` and `s8_scalar_matrix_to_size` each record two
  finite zeros for all six scalar inputs (1.5, −2.5, NaN, both infinities
  and the greatest finite double). The existing point and size conversion
  zeros incompatible boxes without inspecting their payload.
- S8. `s8_foreign_words_to_range` records location 13 and length 21 from
  an NSValue of encoding `{Words=QQ}`. The range setter sends `rangeValue`,
  which on the target reads the words from a box of the correct size.
  `s8_foreign_rect_to_rect` records (1.5, −2.5, 3, 4) from
  `{Quad={Pair=dd}{Pair=dd}}`. The rectangle fallback accepts the layout
  of two nested, unnamed-field double pairs irrespective of the struct names.
- S8. `s8_flat_value_to_rect` records (1.5, −2.5, 3, 4) from a flat
  NSValue struct of encoding `{X=dddd}`. Nashi copies four unnamed
  double fields in declaration order, both for a flat struct and for
  two nested double pairs.
- S8. `s8_point_value_to_rect`, `s8_size_value_to_rect`,
  `s8_range_value_to_rect` and `s8_scalar_value_to_rect` each record four
  zeros when assigning a smaller NSValue box to a CGRect setter.
  `s8_named_fields_to_rect` also records four zeros when the nested
  foreign rectangle encoding includes field names. Nashi zeros each
  component when a box has no typed accessor and its encoding does not
  match the destination layout.
- S8. `s8_named_pair_value_to_point` and `s8_named_pair_value_to_size` box 1.5 and -2 as
  `{Pair="first"d"second"d}` and record two zeros. `s8_named_point_value_to_point` and
  `s8_named_size_value_to_size` also record two zeros with named fields and the destination's
  own struct name.
- S8. `s8_string_to_pointer`, `s8_string_to_selector` and `s8_string_to_cstring`
  each record a single call to `setValue(_:forUndefinedKey:)` for the property key and
  an unchanged, nonnil property. The selector also differs from the one spelled
  by the string. Nashi routes these assignments to the undefined-key setter.
- S8. For each of `pointer`, `selector` and `cstring`, the `s8_<input>_to_<type>_setter`
  and `s8_<input>_to_<type>_ivar` goldens record one undefined-key setter call and unchanged,
  nonnil storage for nil, NSNumber and NSValue. The `s8_string_to_<type>_ivar` goldens
  record the same result for NSString. The direct ivars have encodings `^v`, `:` and `*`.
  For each type, `s8_read_<type>_getter` and `s8_read_<type>_ivar` record one undefined-key
  getter call and the string returned by that override. `s8_ivar_control` shows that an
  integer ivar built the same way is read and written. These results qualify G5 and T5 for
  these encodings. Nashi dispatches both undefined-key hooks for these types, including
  the setter hook for nil.
- U4. `u4_override_get` answers "u:nope" for the missing key "nope". U5. The setter
  override logs the missing key once for each of a direct set, a one-component path
  and a batch (`u5_set_undefined`, `u5_set_key_path_undefined`, `u5_set_values_undefined`).
- D3. `d3_dictionary_values` gets two entries, "x" and NSNull. `d1_empty_keys` gets zero.
  D4. `d4_set_values` sets the string to "v" and clears the optional for NSNull.
  `d4_set_values_null_int` delivers `i` once to the nil override, leaving −1.
- D5. The two-key batch in `d4_set_values` records the resulting values. The single-key batches
  `d4_set_values_null_int` and `u5_set_values_undefined` also record the hook calls.
  `d5_set_values_log` records no calls for an empty dictionary and one call each
  for "a" and "b" after sorting the log. These probes leave the order of two writes open.

### Key paths and collection operators

- P1. `p1_single_key` preserves child identity. `p1_three_levels` gets "b" and 3 through
  one and two children. `p1_nil_middle` returns nil when the child is nil. P2. `p2_dictionary`
  returns 1 for the stored key and nil for the absent one. P3. `p3_collection` returns an
  NSArray of three elements with NSNull between "a" and "c".
- P5. `p5_set_path` changes the child name to "z" and leaves the root name "a".
  `p5_set_collection` writes "same" to both elements.
- O10. `o10_count`, `o10_count_empty` and `o10_count_right_path` give 3, 0 and 3, the last
  for `@count.n`. O11. `o11_sum` and `o11_sum_type` give an NSDecimalNumber with Double value
  7 and encoding `d` for 1, 2, 4. `o11_avg` records 2.333333. Replacing 2 by nil gives 5
  and 1.666667 (`o11_sum_nil`, `o11_avg_nil`), consistent with including the nil in the
  divisor. Empty input gives zero sum and nil average (`o11_sum_empty`, `o11_avg_empty`).
  `o11_avg_type` records encoding `d` for both the fractional and whole results,
  with values of 2.333333 and 3. `o11_sum_large` preserves 9007199254740993 in
  the decimal value and description, while its Double value rounds to 2^53.
  `o11_sum_fractions` records a sum of 1.875 and mean of 0.625.
  For an array containing only an NSNumber made from `Double.leastNonzeroMagnitude`,
  `o11_sum_least_nonzero` records a present NSNumber whose Double value has bit pattern
  `0x7ff8000000000000` (quiet NaN) and compares unequal to zero. Nashi propagates an
  unrepresentably small nonzero magnitude as decimal NaN in `@sum`.
  `o11_sum_small_e100` and `o11_sum_small_e128` record finite nonzero Double
  results of 1.0000000000000008e-100 and 1.0000000000000008e-128 respectively.
  `o11_sum_small_e140` and `o11_sum_small_e200` record quiet NaN for the
  single inputs 1e-140 and 1e-200. `o11_sum_mixed_underflow` and
  `o11_sum_mixed_underflow_negative` both record quiet NaN when a
  positive or negative underflowing input is summed with a representable one.
- O12. `o12_max` and `o12_min` give 3 and 1 with a nil among the numbers. An empty array has
  nil maximum (`o12_max_empty`). `o12_max_string` gives "zebra" and "apple" as extrema.
- O13. `o13_union_objects` returns an NSArray with strings "b", "a", "b", "c" in that
  order. For the same input, `o13_distinct_union_objects` also returns an NSArray.
  Its three strings sort to "a", "b", "c". The probe sorts before recording, leaving
  the original order open.
- O14. Despite O7, `o14_union_nil` returns an array of count 2 for "a", nil, "c".
  Its contents were not recorded.
- O15. On an NSArray of two arrays, `o15_union_arrays` returns an NSArray with strings
  "a", "b", "b", "c" in that order. With the same input, `o15_distinct_union_arrays`
  passes the NSArray test. On an NSSet of two sets, `o15_distinct_union_sets` passes
  the NSSet test and fails the NSArray test. All three paths project `name` on the
  inner items. Both distinct probes sort the strings before recording "a", "b", "c".
  In `o15_union_sets_array` and `o15_union_sets_orderedset` the receiver is an **NSArray**
  of two sets in both cases. For `@unionOfSets.name` both record an NSArray, a negative
  NSSet test and sorted strings "a", "b", "b", "c". The duplicate across sets survives.
  Neither golden establishes enumeration order. With projected duplicates and an
  empty inner set, `o15_union_sets_multiplicity` records sorted values
  ["a", "a", "b"] for the ordinary union and ["a", "b"] for the distinct union.
  Nashi deduplicates the projection of each inner set before concatenating the
  projections. The distinct union on an NSArray of sets returns an NSArray with
  duplicates removed across projections (`o15_distinct_union_sets_class`).
  `o15_union_sets_empty_first` records sorted ["a", "b"] both when the empty
  set precedes and when it follows the nonempty set.
- O16. After `items`, count gives 3 and sum gives 7 (`o16_left_path_count`,
  `o16_left_path_sum`). O19. `o19_set_count`, `o19_set_sum`, `o19_set_max` give 3, 6, 3.
  For `@distinctUnionOfObjects.name` on an NSSet with names "a", "a", "b",
  `o19_set_distinct_union` passes the NSSet test, fails the NSArray test and
  records sorted strings "a", "b".
- O20. For an ordered set containing items with numbers 1, 2 and 4,
  `o20_ordered_set_sum` records count 3, sum 7 and maximum 4. See "Ended the process"
  for the other O20 calls and O21–O22.
- O23. Despite O7, `o23_distinct_union_nil` gives an array of count 1 containing "a"
  for "a", nil, "a". In `o23_nested_union_nil`, the right path names an array on each
  item. With ["a"], [] and ["a", "b"], the distinct union is an array whose strings
  sort to "a", "b".

### Validation and mutable proxies

- V1. `v1_no_validator` keeps the same object without throwing.
- V2. In `v2_replace`, validation changes "orig" to "fixed" without throwing.
  `v2_throws` catches an error with domain "d" and code 7.
- V3. `v3_key_path` logs the inner validator once and reads "inner".
- M0. Adding "x" through a proxy for a nil direct array or set ivar installs a
  collection containing "x" (`m0_nil_array_add_ivar`, `m0_nil_set_add_ivar`).
  Adding "x" through the nil direct ordered-set relationship or inserting it at
  index zero through either nil indexed relationship leaves ["x"] in the ivar
  (`m0_nil_ordered_set_add_ivar`, `m0_nil_array_insert_ivar`,
  `m0_nil_ordered_set_insert_ivar`).
  `m0_nonnil_set_add_setter` records one setter call and the stored values "a"
  and "x". `m0_remove_last_setter_empty` records a setter call and counts of 0
  before and after removal, including in the backing store.
  `m0_remove_last_setter_nonempty` records one setter call and leaves ["a"].
- M1. `m1_array_proxy` grows from one to two and the property becomes ["a", "x"].
  M2. `m2_indexed_methods` logs one insertion and the store becomes [1, 7].
  M3. In both `m3_set_proxy` and `m3_ordered_set_proxy` the count grows from one to
  two after adding "b". The first probe sorts the strings before recording ["a", "b"].
  The second reads ["a", "b"] directly from the ordered set's array.
  Without reading the proxy, `m3_set_proxy_add_only` and `m3_ordered_set_proxy_add_only`
  record the same strings from the properties, sorted only for the unordered set.
- M4. `m4_unknown_key_proxy` reads counts 0 then 1 around an append, records ["x"]
  in the backing store and sees both undefined-key hooks. It does not record their order.
  In `m4_unknown_key_proxy_setter_only` the receiver overrides **both** hooks. Creating
  the array proxy leaves the log empty. Appending "x" logs one undefined-key read
  followed by one undefined-key write for the same key. The setter records ["x"].
  With **only** the setter override, `m4_unknown_key_proxy_setter_only_create`,
  `m4_unknown_key_set_proxy_setter_only_create` and
  `m4_unknown_key_ordered_set_proxy_setter_only_create` each record successful
  creation and an empty setter log. See "Ended the process" for subsequent uses.
  With only indexed getters, `m4_indexed_getters_only` reads count 3, first 0 and last 20.
  With both undefined-key hooks, `m4_unknown_key_set_proxy` and
  `m4_unknown_key_ordered_set_proxy` both record ["x"] in the backing store.
  The set logs one get and one set. The ordered set logs two gets and one set.
- M5. In `m5_key_path_proxy`, appending "x" through the array proxy for `inner.items`
  leaves the initially empty inner array holding ["x"].
- Further proxy and batch probes. `m1_array_proxy_remove_at` and `m3_set_proxy_remove`
  observe removal through property-backed array and set proxies.
  `m2_indexed_methods_insert_middle` and `m2_indexed_methods_remove_at` observe the indexed
  methods and the index they receive for a change before the end.
  `d3_dictionary_values_int` and `d4_set_values_int` observe an Int property through the
  batch members.

- M2. On an ordered-set proxy backed by indexed accessors,
  `m2_ordered_set_indexed_methods_add` logs insertion at index 3,
  `m2_ordered_set_indexed_methods_insert_middle` logs insertion at index 2,
  and `m2_ordered_set_indexed_methods_remove_at` logs removal at index 1.
  `m2_ordered_set_indexed_methods_add_existing` logs insertion at index 3
  for an existing "q" and the store becomes ["p", "q", "s", "q"].
  With bulk mutation methods, `m2_ordered_set_index_set_methods_add` logs
  insertion of ["t"] at indexes [3] and `m2_ordered_set_index_set_methods_remove_at`
  logs removal at indexes [1].
- M3. `m3_set_object_methods_add` and `m3_set_object_methods_remove` log the
  single-object methods for "b" and "c" respectively. With only set methods,
  `m3_set_set_methods_add` and `m3_set_set_methods_remove` log singleton sets
  containing those objects. With both pairs present, `m3_set_both_methods_add`
  and `m3_set_both_methods_remove` log only the single-object methods.
- M5. `m5_key_path_set_proxy` and `m5_key_path_ordered_set_proxy` both record
  ["x"] in the initially empty collection at `inner.tags` after an add.

- M6. Both ordered-set read probes record live count and element reads, including the first
  and last members. `m6_ordered_set_proxy_reads_indexed` records ["p", "q", "s"],
  then ["p", "t", "q", "s"] after insertion and ["t", "q", "s"] after removal.
  `m6_ordered_set_proxy_reads_property` records ["a", "b", "c"], then
  ["a", "d", "b", "c"] and ["d", "b", "c"] for the same operations.
- M6. `m6_ordered_set_proxy_contains_indexed` and
  `m6_ordered_set_proxy_index_of_indexed` record that both present and absent member
  lookups call `indexInItemsOfObject:`. Membership is true for "s" and false for "zz".
  Index lookup returns 2 for "s" and `NSNotFound` (recorded as -1) for "zz".
  The property-backed lookup probes `m6_ordered_set_proxy_contains_property` and
  `m6_ordered_set_proxy_index_of_property` record the same membership and index results.
  `m6_ordered_set_proxy_duplicate_elements` records all four positions ["p", "q", "s", "q"]
  after adding "q". `m6_ordered_set_proxy_index_of_duplicate` records that the accessor was
  called and the proxy returned its answer, index 3. See "Ended the process" for lookup
  on indexed accessors without an index-by-member method.

## Boundaries and interactions of each symbol

| Symbol | Happy path | Edge (empty / nil) | Error |
|---|---|---|---|
| `value(forKey:)` | G8, G9, G12 | G8 (nil property) | G13, U6 |
| `setValue(_:forKey:)` | S1, S2, S6, T4 (structure) | S4, S5 | U5 |
| `value(forKeyPath:)` | P1–P3, O10–O16, O19, O20 | P1 (nil middle), O10/O11 empty, O14/O23 nil leaves | P4, O15, O17, O18, O20–O22 |
| `setValue(_:forKeyPath:)` | P5 | — | P4 |
| `value(forUndefinedKey:)` | U4 | — | U6 |
| `setValue(_:forUndefinedKey:)` | U5 | — | U6 analog |
| `setNilValueForKey(_:)` | S4 (override) | — | S4 (default) |
| `dictionaryWithValues(forKeys:)` | D3 | empty key list | U6 analog |
| `setValuesForKeys(_:)` | D4 | D4 (NSNull for optional and scalar) | U5 |
| `accessInstanceVariablesDirectly` | G15 | G15 (string classes) | G11 |
| `validateValue` (both) | V1, V2, V3 | — | V2 (throwing) |
| mutable proxies | M1–M3 (key), M5 (array path), M6 (ordered-set reads) | M4, M5 (empty array) | M4 (count or add without a getter) |
| constants | C1–C3 | — | — |

## Observed

Earlier areas’ goldens send keys to the root class's getter:

- Foundation/NSArray/v2_value_forKey_nested_length: `value(forKey: "length")` on an `NSArray`
  of two `NSArray`s of `NSString` answers arrays of the strings' lengths (`[[1], [1, 2]]`).
  The innermost step is the root getter of an NSString for key `length`, which answers a
  number (G1 with `<key>`, G5).
- Foundation/NSDictionary/l4_value_forKey_at_count and l4_value_forKey_at_allKeys: an
  `NSDictionary` of three entries asked for `"@count"` answers 3, and asked for `"@allKeys"`
  answers an array of 3. The NSDictionary page sends such keys, without the `@`, to the
  inherited getter. These are therefore the root getter's answers for `count` and `allKeys` on
  a dictionary.

## Target verification

The supplied flow result for `make conform FILTER=Foundation/KVC` exited 2.
Rejudging the saved public target results with
`tools/conform --filter Foundation/KVC --results .build/conform/results --no-write`
exited 1 and reproduced 172 of 185 passes, 11 failures and two traps.
On this continuation, the fresh `make conform FILTER=Foundation/KVC` run
(`kvc-verify` through `harness/long-run`) stopped after invoking
`tools/conform --filter Foundation/KVC`. The harness reported
`state=exited` and `exit=killed` without a fresh judge result. The 172
passes are from the saved results. A further run (`kvc-current`) also
reported `state=exited` and `exit=killed` after invoking the area judge.
`toolchain/build --status` reported that the compiler build was still running.

- Boolean setters account for five failures and two traps. The judge reports
  false for 256 in `s3_bool_computed_number_256`, for 0.5, 1e-300 and −0.5
  in `s3_bool_computed_number_fraction`, for negative infinity in
  `s3_bool_computed_number_infinity`, for NaN in `s3_bool_computed_number_nan`,
  and for 0.5 in `s3_bool_inherited_setter`. The NSString assignments in `s3_bool` and
  `s3_bool_computed` trap at `NSObject.setValue(_:forKey:)`. These results
  are consistent with the installed compiler emitting the shared `c`
  encoding for Swift Bool and Int8. KVC reads `charValue` on that route.
  The truncation recorded by `s3_int8_number` requires retaining that
  conversion for Int8. The focused `PropertyEncodings` test exited 5
  during setup because the installed compiler ends at patch 0023 and the
  worktree requires 0024. `toolchain/build --status` reported a running
  compiler job. Patch 0024 distinguishes Swift Bool from Int8 in Objective-C
  metadata. Verification of S3 requires a successful compiler build, the
  focused metadata test, and a fresh target and probe build. The saved judge
  results do not verify the behavior with that patch installed.
- Geometry setters account for six build failures. `s8_responder_to_point`, `s8_responder_to_size`,
  `s8_responder_to_rect`, `s8_value_to_point`, `s8_value_to_size` and
  `s8_value_to_rect` compiled on the simulator with `import Foundation`.
  The target compiler reports that `CGPoint`, `CGSize` and `CGRect` are out
  of scope, so the judge has yet to observe either setter path on the target.
  Those declarations are outside the KVC API inventory. The M5
  geometry work (PROMPT.md §9.1 and [the Foundation module boundary](CGFloat.md))
  must make the types available through `import Foundation` and usable in
  `@objc` accessors. The responder probes check the typed conversion message.
  The value probes round-trip through the getter's `NSValue.objCType` and check
  the assigned components, so verification also depends on the target emitting
  usable Objective-C struct encodings for the geometry accessors.
  `s8_responder_to_range` and `g6_range_set_roundtrip` exercise an NSRange
  setter on the target.

The saved counts are complete: the 11 failures are the five Boolean failures
and the six geometry build failures, and the two traps are `s3_bool` and
`s3_bool_computed`.

At main `7c497598f`, `api-docs/Foundation.json` has no entry for `CGPoint`,
`CGSize` or `CGRect`, and no public probe there uses them. This area adds no
entry: an inventory entry declares nothing on the target, and the geometry
types belong to their own areas ([Foundation module boundary](CGFloat.md)).
The six geometry probes stay as written, since the simulator compiled and
answered them; they cannot pass until the target declares those types.

The target area is already listed in `conformance/TARGET_AREAS.txt`. The two
entries shared with main under ADR-0137, `NSKeyValueOperator` and
`NSObject.setValue(_:forKey:)`, match main in field order and values
(compared with `git show main:api-docs/Foundation.json` at the same commit).

After the S8 oracle run, the target judge printed 178 of 213 passes, 30 failures and
five traps before the S8 hook changes. In addition to the Boolean and geometry results
above, 16 direct-ivar probes crashed in their setup because `imp_implementationWithBlock`
is unavailable in the ELF runtime. Three nil setter probes called the nil-value hook and
three getter probes trapped. `toolchain/build --status` subsequently reported a successful
compiler build. The `kvc-s8-build` long run exited `killed` after invoking `tools/build`,
so there is no fresh target verdict for the rebuilt compiler or the hook changes.

At landing, the saved compiler record predated the restored Git blob index in
patch 0024. The toolchain tests compare patch digests, so 16 test classes failed
during setup. Rebuilding with the current patch series exited with status 0.
The rerun of `python3 toolchain/tests/test_build.py` reported 293 tests, with
three failures and two skips. All 16 setup errors cleared. The three failures
were in the build harness tests for the success log and the Objective-C runtime
and standard-library timeouts.

### Review findings on the two target gaps (2026-12-13)

Neither finding is settled by a probe change, so the probe sources and goldens stay as they are.

- Geometry (six probes). The answer above holds: `CGPoint`, `CGSize` and `CGRect` have to
  come through `import Foundation` and work in `@objc` accessors. The setter conversions
  are the behavior under test, so a type declared by the probe would not observe them.
- `imp_implementationWithBlock` (16 direct-ivar probes). The function is public runtime API,
  the simulator ran the probes with it, and the ELF port of objc4 does not implement it yet
  (`ThirdParty/objc4/elf/README.md`, "Blocks as method implementations"). The probes use it
  to install the `setNilValueForKey:`, `setValue:forUndefinedKey:` and
  `valueForUndefinedKey:` hooks on a class that has an ivar and no accessor. Swapping that
  setup for one the target already runs would rewrite a recorded probe to fit the
  implementation (PROMPT.md §2.3.3). The runtime has to supply the function.

Both are prerequisites of this area's target run that lie outside the KVC inventory. Until
both exist, the public probes that depend on them cannot pass.

A fresh `make conform FILTER=Foundation/KVC` run through `harness/long-run`
exited `killed` after invoking `tools/conform --filter Foundation/KVC`.
It printed no probe results.

### Scalar string conversions

T4. `s3_string_unwrap_selectors` records that NSString answers `boolValue`, `intValue`,
`unsignedIntValue`, `longLongValue`, `floatValue` and `doubleValue` among the selectors
queried. It records false for `charValue`, `unsignedCharValue`, `shortValue`,
`unsignedShortValue`, `longValue`, `unsignedLongValue` and `unsignedLongLongValue`.
`s3_uint32_string` stores 3000000000 from the same decimal string. `s3_uint_responder`
stores 10000000000000000000 from a receiver answering `unsignedLongLongValue`.
`s3_int_string_above_range` stores 9223372036854775807 from "10000000000000000000".
`s3_float_string` and `s3_double_string` store 2.25 and −0.125 respectively.
Assigning an NSString to a UInt setter ended the process (see "Ended the process").
`s3_uint32_string_negative` stores 4294967289 from "-7" and
`s3_uint32_string_above_range` stores 705032704 from "5000000000".
Both results match narrowing the parsed integer to 32 bits.

### Review verification

Both `make build` and `make conform FILTER=Foundation/KVC` returned
`state=exited` and `exit=killed` through `harness/long-run`, after printing their
tool invocations. The conformance run produced no probe verdicts.

After the second-component goldens were recorded, `kvc-conform` ran
`make conform FILTER=Foundation/KVC` through `harness/long-run`. It reported
`state=exited` and `exit=killed` after invoking `tools/conform --filter Foundation/KVC`.
It produced no target probe verdicts.

The run for the scalar-string review fix also reported `state=exited` and
`exit=killed` after invoking `tools/conform --filter Foundation/KVC`. It produced
no target probe verdicts.

With a worktree-local Clang module cache, `make build` completed with zero
errors and warnings. The fresh target judge reported 234 of 278 public probes
passing, including both G15 string probes. All 44 failures occurred before
the probes could exercise KVC. Twenty-eight could not compile because the
geometry types were out of scope and 16 crashed in setup at
`imp_implementationWithBlock`.

After the string-subclass and read-only-length oracle run, the target judge
reported 238 of 282 public probes passing with a worktree-local Clang module
cache. All four new probes passed. The 28 geometry compile failures and 16
`imp_implementationWithBlock` setup crashes remain.

After the range-backed NSValue oracle run, the target judge reported 241 of 285
public probes passing with a worktree-local Clang module cache. The 44 failures
were the same 28 geometry compile failures and 16 setup crashes at
`imp_implementationWithBlock`.

### S8 target verification

The ELF runtime now installs copied blocks as method implementations using
the argument layout from Apple's objc4 block trampolines. This lets the
direct-ivar probes install their undefined-key hooks. See the
[ELF port notes](../../../ThirdParty/objc4/elf/README.md#imp_implementationwithblock).

`make conform FILTER=Foundation/KVC` reported 257 of 285 public probes passing
and 10 of 10 regression cases passing. All 16 direct-ivar probes pass. The
28 remaining failures are geometry compile errors listed in
[known gaps](../../known-gaps.md#foundationkvc). Every KVC probe listed in
`conformance/PASSING.txt` still passes. The focused x86_64 tests also passed
for block IMP lookup and removal, a block IMP returning a large struct, and
an NSString assignment to an NSRange setter reaching the unrecognized-selector
handler.

After the six additional S8 goldens, `make conform FILTER=Foundation/KVC`
reported 258 of 291 public probes and 10 of 10 regression cases passing.
The foreign range probe passed. The 33 failures are the existing geometry
compile gaps plus the four scalar matrices and the foreign rectangle probe.
Every listed KVC probe passed.

After the five additional CGRect goldens, the same command reported
258 of 296 public probes and 10 of 10 regression cases passing. All 38
failures are geometry compile errors, and every listed KVC probe passed.

With the flat-layout golden, the judge reported 258 of 297 public probes
and 10 of 10 regression cases passing. The flat-layout probe is one of the
39 geometry compile failures, and every listed KVC probe passed.

### Geometry accessor verification

Foundation now re-exports the CoreGraphics geometry declarations. KVC uses
the C declarations of CGPoint, CGSize and CGRect for the getter and setter
calling conventions and their Objective-C encodings. The existing S8
conversion rules apply to these types, including the typed responder selectors
and the compatible or incompatible NSValue encodings described above.
After this change, `make build` reported zero errors and warnings, and
`make conform FILTER=Foundation/KVC` reported 297 of 297 public probes
and 10 of 10 regression cases passing. All 39 geometry compile gaps are resolved.
With the three G8 geometry getter goldens, the same judge reported 300 of 300
public probes and 10 of 10 regression cases passing.

## Not probed

- T4. Assign NSString values "-1", "4294967296" and "18446744073709551616" to a UInt32
  setter to settle signed text and overflow behavior. Nashi narrows its existing
  signed string conversion to 32 bits.

- U4. Follow a missing key with `.length` when the override returns a string. B3 predicts
  the string's length.
- O13, O14, O23. Check distinct order with collisions and repeated runs. The array uses
  NSSet enumeration. Check actual contents after a nil leaf in the ordinary object union
  (assumed omitted as in O23), and nil in nested unions (O7).
- O2. Test `@sum` with no right path on an empty and a nonempty array.
- O11. Check `@avg.self` on positive and negative inputs around the decimal division
  underflow boundary, with one member and with multiple members.
- G12 with `superclass`; bulk accessors alone; identity of proxies across mutations.

## Ended the process

G13, P4, U6, S4, M4, M6, O15, O17, O18, O20, O21 and O22. These calls ended the oracle process on an NSObject
subclass or a collection. The discarded probes and the original versions of the two probes
repaired in `c641e38d3` have no golden for the failing call.

- `value(forKey:)` on a receiver with no accessor, ivar or `valueForUndefinedKey:` override,
  also for the key `""`; likewise `value(forKeyPath:)` with a key path made of `.` only, empty,
  or with a leading, trailing or doubled dot (the empty segment becomes an undefined key).
- `setValue(_:forKey:)` for a missing key without a `setValue:forUndefinedKey:` override.
- `setValue(nil, forKey:)` on a scalar property without a `setNilValueForKey:` override.
- `value(forKeyPath: "@count")` on a plain object (the operator is read as a key).
- `value(forKeyPath:)` with an unknown operator, or `@unionOfObjects`-style operators the
  receiver class does not implement (`NSSet` and `@unionOfSets`; `NSOrderedSet` with
  `@unionOfObjects`, `@distinctUnionOfObjects` or `@unionOfSets` (original
  `o15_union_sets_orderedset` in `c641e38d3`); `NSSet` with `@unionOfObjects` or
  `@unionOfArrays`; `NSArray` with `@distinctUnionOfSets` over an array-valued key).
- S3. An Int8 setter given an NSString ended the process (`-[NSTaggedPointerString charValue]`
  unrecognized selector). Nashi reports an unimplemented conversion for NSString
  assigned to signed or unsigned char or short encodings, whose conversion selectors
  NSString lacks. The diagnostic directly observed here is for `charValue`.
  Probes `s3_int8_string` and `s3_int8_computed_string` were discarded and have no goldens. `s3_int32_string` is one step short (`intValue` exists on NSString).
  The 16-bit and unsigned 8-bit probes listed under M4 below have the same step short and
  nearest inputs in "Remaining conversion inputs".
- S3. `setValue(_:forKey:)` with the NSString "10000000000000000000" on an NSObject subclass
  whose `@objc` property at the key is a UInt ended the process (`-[__NSCFString
  unsignedLongLongValue]` unrecognized selector). Precondition (general): the value given to a
  scalar setter does not answer the selector that unwraps that scalar. Probe `s3_uint_string`
  was discarded and has no golden. On Nashi, sending `unsignedLongLongValue` to NSString
  reaches the unrecognized-selector handler. One step short: `s3_uint_responder` and
  `s3_uint32_string`; nearest inputs: `s3_uint_number` and `s3_int_string_above_range`.
- O11. `@sum` or `@avg` over doubles that include nonfinite or extreme values (NaN, infinity,
  greatest finite magnitude plus 1) ended the process with `NSDecimalNumberOverflowException`
  from `decimalValue`; no precondition narrower than that is known. Probe `o11_sum_nonfinite`
  was discarded and has no golden. `o11_sum_fractions` and `o11_sum_large` cover
  successful conversions. Nashi stops at `nashiUnimplemented("NSObject.value(forKeyPath:)")`
  for failed conversions of nonfinite or excessive magnitudes. The target regression program exercises this path with
  NaN, both infinities, and the greatest finite double in `@sum`, and with the greatest
  finite double in `@avg`. The oracle also ended the process with
  `NSDecimalNumberOverflowException` for `@avg.self` on a single NSNumber made from
  `Double.leastNonzeroMagnitude` (discarded `o11_avg_least_nonzero`, commit `ad34e6718`).
  Nashi permits the underflow case above only for `@sum`.
  `@avg.self` on a single NSNumber of 1e-100 also ended the process, with
  `NSDecimalNumberUnderflowException` (discarded `o11_avg_small_e100`, no golden); `@sum` of the
  same value succeeds (`o11_sum_small_e100`). The target regression program checks that
  Nashi stops at `NSObject.value(forKeyPath:)` when decimal division fails for this average.
- M4. A read or mutation through a mutable array proxy requires a readable relationship
  when there are no accessors or accessible ivars. With only the undefined-key setter
  overridden, reading `count` and calling `add` separately each ended the process with
  `NSUnknownKeyException` from `valueForKey:`. Both probes were discarded in
  `11d14ef3a` and have no golden. Creation alone succeeds, as recorded above.
- M4. With the same setter-only receiver, reading `count` on a mutable set or
  ordered-set proxy ended the process. For each kind, a separate probe calling
  `add` followed by `count` also ended the process. The four probes discarded
  in `526e559a2` have no goldens. The latter two do not isolate the failing call.
- M4. With the same setter-only receiver, `add` alone on a mutable set or ordered-set proxy
  (no read) also ended the process with `NSUnknownKeyException` from `valueForKey:`. Both
  isolated probes were discarded in `f80e9a902` and have no golden. Creation alone succeeds.
- M4. With getter-backed nil relationships in the discarded cases, a mutable array, set or
  ordered-set proxy's `add`, `insert` or count ended the process with `NSInternalInconsistencyException`
  ("value for key ... is nil"); `removeLastObject` on an empty array-valued ivar ended it with
  an unrecognized selector, and on an empty indexed accessor receiver with `Index out of range`.
  The probes for the `add` and `insert` setter forms, the two empty `remove last` forms,
  and the signed/unsigned 16-bit and unsigned 8-bit string assignments (S3: `shortValue`,
  `unsignedShortValue`, `unsignedCharValue` unrecognized on NSString) were discarded and have no
  golden. The successful direct-ivar additions and setter-backed removals are recorded in M0.

Precondition (general): the key or operator is not handled by the receiver and no override
turns the failure into a value. Public probes one step short: the keys that exist, overrides
of `valueForUndefinedKey:`, `setValue:forUndefinedKey:` and `setNilValueForKey:` (`s4_nil_override`,
the U and M probes), and operators on collections that support them.

- S8. `setValue(_:forKey:)` with an NSString on an NSObject subclass whose `@objc` property
  at the key is an NSRange, CGPoint, CGSize or CGRect ended the process: unrecognized
  selector `rangeValue`, `pointValue`, `sizeValue` or `rectValue` sent to the string.
  The selector is sent to a non-boxed value that does not answer it. On Nashi
  this message reaches the unrecognized-selector handler. Probes
  `s8_string_to_range`, `s8_string_to_point`,
  `s8_string_to_size` and `s8_string_to_rect` were discarded and have no golden. One step
  short: the `s8_responder_to_*` probes (`s8_responder_to_range` for NSRange); nearest inputs:
  the `s8_value_to_*` probes (`s8_value_to_rect` gives a CGRect setter an NSValue) and
  `g6_range_set_roundtrip` (an NSRange setter given an NSValue).
- S8. The same call on a pointer, selector or C string property without a
  `setValue:forUndefinedKey:` override ended the process with `NSUnknownKeyException`.
  Precondition: the general one above (the key is not handled for writing). One step short:
  the three repaired `s8_string_to_*` probes, which override that method.
- M6. An indexed-backed ordered-set proxy (accessors `countOfItems`, `objectInItemsAtIndex:`,
  `insertObject:inItemsAtIndex:` and `removeObjectFromItemsAtIndex:` over ["p", "q", "s"])
  ended the process in a probe that called, in order, `contains("s")`, `index(of: "s")`,
  `contains("zz")`, `index(of: "zz")`, `add("q")`, `contains("q")`, `index(of: "q")`, `count`
  and `object(at: 3)`. The failing call is not isolated and no precondition can be given yet.
  Probe `m6_ordered_set_proxy_lookup_indexed` was discarded and has no golden. One step short:
  `m6_ordered_set_proxy_reads_indexed` (count and element reads),
  `m2_ordered_set_indexed_methods_add_existing` (`add("q")`) and
  `m6_ordered_set_proxy_duplicate_elements`; nearest inputs: the other
  `m6_ordered_set_proxy_contains_*` and `m6_ordered_set_proxy_index_of_*` probes.
- M6. The same proxy (those four accessors only, so no lookup accessor) also ended the
  process in three separate probes: `contains("s")` then `contains("zz")`; `index(of: "s")`
  then `index(of: "zz")`; and `index(of: "q")` over ["p", "q", "s", "q"]. In the first two,
  which of the two calls failed is not isolated. Precondition (general): a membership or index
  lookup on an ordered-set proxy over indexed accessors that offer no lookup by member.
  These probes (`m6_ordered_set_proxy_contains_indexed`, `..._index_of_indexed`,
  `..._index_of_duplicate`) were repaired by adding `indexInItemsOfObject:`, so the failing
  forms have no golden. One step short: `m6_ordered_set_proxy_reads_indexed` and
  `m6_ordered_set_proxy_duplicate_elements`; nearest inputs: the three repaired probes and
  the `..._property` lookup probes.
