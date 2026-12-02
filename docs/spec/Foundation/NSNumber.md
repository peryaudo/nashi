<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSNumber

Spec memo for the classes `NSValue` and `NSNumber` (the initializers and accessors of each numeric
type, `stringValue` and `description(withLocale:)`, `compare(_:)`, `isEqual(to:)`, equality and
`hash`, `objCType`, raw values, pointers, and ranges) and for the bridging between `NSNumber` and
`Int`, `Double`, and `Bool`: the casts with `as`, and the initializers `init(truncating:)`,
`init(exactly:)`, and `init(_:)` those three types take from an `NSNumber` (PROMPT.md §7.6 step 2).
Every statement under "Documented behavior" is an own-words summary of the cited source; nothing
is quoted. "Unspecified" marks what the sources do not say; each such item states the inputs that
make the open answers differ and the value that tells them apart. Two statements rest on the
oracle's first run of this area: the build diagnostics that answer K3 and the cases of "Ended the
process"; no other statement rests on an observation.

The area was first written as a baseline area (PROMPT_AMENDMENTS item 24; cycle 44): this memo,
the `api-docs` entries, the probes, and their goldens. It is now implemented under
`Sources/Foundation/Number/` for the Nashi target (PROMPT_AMENDMENTS item 31). This revision adds
the declarations ("What Nashi declares"), records the labelled initializers as unavailable (K3),
and states as items of their own the cases of five symbols that the first version held only as
keys of one item (A13, B12 to B17, V14 to V19).

The pages say little. For `NSNumber` they give: one initializer per C type, one accessor per C
type that converts "as necessary", a table of four small conversions, the `printf` format that
`description(withLocale:)` uses for each type, and that `compare(_:)` follows the conversion rules
of C. For `NSValue` they give the pairing of bytes with a type encoding, and equality by type and
contents. Which type a number reports, what an accessor returns when the value does not fit, what
a Boolean prints, how a number compares across the signed, unsigned, and floating kinds at the
edges, what `hash` is, and all of `value(of:)` are open, and are listed below.

## Sources

Fetched 2026-11-30, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the three archived guides were read as the
HTML pages named; the two files of Apple's open-source repositories were read at the URLs named.
The exact URL of each symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [N] | https://developer.apple.com/documentation/foundation/nsnumber (overview, the four conversion tables, subclassing notes, the lists of members and conformances) |
| [Ninit] | the 13 pages `init(value:)` under [N] (`-1ojz2` Bool, `-8krjs` CChar, `-15chk` Double, `-2vlwk` Float, `-7jvmg` Int32, `-5jcjl` Int, `-40ad0` Int64, `-16drx` Int16, `-8se67` UInt8, `-47coa` UInt32, `-3l4ek` UInt, `-43lc7` UInt64, `-87y9m` UInt16) |
| [Ninit2] | the 13 pages under [N] `init(bool:)`, `init(char:)`, `init(double:)`, `init(float:)`, `init(int:)`, `init(integer:)`, `init(longLong:)`, `init(short:)`, `init(unsignedChar:)`, `init(unsignedInt:)`, `init(unsignedInteger:)`, `init(unsignedLongLong:)`, `init(unsignedShort:)` |
| [Nacc] | the 14 pages under [N] `boolValue`, `int8Value`, `uint8Value`, `int16Value`, `uint16Value`, `int32Value`, `uint32Value`, `intValue-95zzp`, `uintValue`, `int64Value`, `uint64Value`, `floatValue`, `doubleValue`, `decimalValue` |
| [Nstr] | https://developer.apple.com/documentation/foundation/nsnumber/stringvalue |
| [Ndesc] | https://developer.apple.com/documentation/foundation/nsnumber/description(withlocale:) |
| [Ncmp] | https://developer.apple.com/documentation/foundation/nsnumber/compare(_:) |
| [Neq] | https://developer.apple.com/documentation/foundation/nsnumber/isequal(to:) |
| [Nlit] | the three pages under [N] `init(booleanliteral:)`, `init(floatliteral:)`, `init(integerliteral:)` and the three collection pages `expressibleby...literal-implementations` that list them |
| [V] | https://developer.apple.com/documentation/foundation/nsvalue (overview, subclassing notes, the lists of members and conformances) |
| [Vraw] | the pages under [V] `init(bytes:objctype:)`, `init(_:withobjctype:)`, `getvalue(_:)`, `getvalue(_:size:)`, `objctype`, `value(of:)` |
| [Vptr] | the pages under [V] `init(pointer:)`, `pointervalue`, `init(nonretainedobject:)`, `nonretainedobjectvalue` |
| [Vrng] | the pages under [V] `init(range:)`, `rangevalue` |
| [Veq] | https://developer.apple.com/documentation/foundation/nsvalue/isequal(to:) |
| [OEq] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:) |
| [OHash] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/hash |
| [ODesc] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/description |
| [CR] | https://developer.apple.com/documentation/foundation/comparisonresult |
| [WFT] | https://developer.apple.com/documentation/swift/working-with-foundation-types |
| [Conv] | the nine pages https://developer.apple.com/documentation/swift/int/init(truncating:), `swift/int/init(exactly:)-177ax`, `swift/int/init(_:)-3mb3q`, `swift/double/init(truncating:)`, `swift/double/init(exactly:)-8e00y`, `swift/double/init(_:)-8kme5`, `swift/bool/init(truncating:)`, `swift/bool/init(exactly:)`, `swift/bool/init(_:)-3mody` |
| [Num] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/NumbersandValues/Articles/Numbers.html (archived guide "Using Numbers") |
| [Val] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/NumbersandValues/Articles/Values.html (archived guide "Using Values") |
| [Enc] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ObjCRuntimeGuide/Articles/ocrtTypeEncodings.html (archived guide "Type Encodings") |
| [SE170] | https://github.com/swiftlang/swift-evolution/blob/main/proposals/0170-nsnumber_bridge.md (Swift evolution proposal SE-0170, implemented in Swift 4.0) |
| [Ovl] | https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/NSNumber.swift (the Foundation overlay for `NSNumber` as Apple published it in the Swift repository) |

[SE170] and [Ovl] are Apple's official open-source repositories (PROMPT.md §2.1 item 4). [Ovl] is
the last published state of an overlay that has since left that repository: it says how the
bridging was written then, and the simulator's Foundation may have changed since. Every statement
taken from [Ovl] is therefore repeated under "Unspecified" as an item for the oracle, and where
the simulator disagrees the simulator decides (RULEBOOK R2).

## Scope

### The declarations

93 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSNumber"`:

- `NSValue`, kind `class` [V]; 13 members: `init(bytes:objCType:)`, `init(_:withObjCType:)`,
  `getValue(_:)`, `getValue(_:size:)`, `objCType`, `init(pointer:)`, `init(nonretainedObject:)`,
  `pointerValue`, `nonretainedObjectValue`, `init(range:)`, `rangeValue`, `isEqual(to:)`,
  `value(of:)`; and 9 conformances [V] lists: `CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSCoding`, `NSCopying`,
  `NSObjectProtocol`, `NSSecureCoding`.
- 47 members of `NSNumber`: the 13 `init(value:)` [Ninit], the 13 labelled initializers
  [Ninit2] (recorded as unavailable on every platform, K3), the three literal initializers
  [Nlit], the 14 accessors [Nacc],
  `description(withLocale:)`, `stringValue`, `compare(_:)`, `isEqual(to:)`; and 14 conformances
  [N] lists: `CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`,
  `ExpressibleByBooleanLiteral`, `ExpressibleByFloatLiteral`, `ExpressibleByIntegerLiteral`,
  `Hashable`, `NSCoding`, `NSCopying`, `NSObjectProtocol`, `NSSecureCoding`, `Sendable`,
  `SendableMetatype`.
- 9 initializers of the standard library's types that Foundation adds [Conv]:
  `init(truncating:)`, `init?(exactly:)`, and the deprecated `init(_:)`, each taking an
  `NSNumber`, on `Int`, `Double`, and `Bool`.

The entry of the class `NSNumber` itself is not among them: `Foundation/NumberFormatter` added it
by type only (`"membersTranscribed": false`, with that area's compile probe), and this unit
leaves that entry as it is. Its members are the entries above; `init(coder:)` is still not
transcribed (below).

### What Nashi declares

`Sources/Foundation/Number/NSValue.swift` and `NSNumber.swift` declare the two classes as Swift
classes under their Objective-C names, `open` with `open` members as an imported Objective-C
class is, and the nine initializers of `Int`, `Double`, and `Bool` in extensions. Every body is
an unimplemented trap named as `api-docs` names the symbol. The conformances `CVarArg`,
`CustomStringConvertible`, `CustomDebugStringConvertible`, `Equatable`, `Hashable`, and
`NSObjectProtocol` come by inheritance from `NSObject`; `NSCopying` is stated on `NSValue`,
`Sendable` (unchecked) and the three literal protocols on `NSNumber`.

- **Selectors.** The Objective-C side of [N] and [V] gives the name of each member there:

  | Swift | Objective-C | Carried now |
  |---|---|---|
  | `NSValue.init(bytes:objCType:)` | `initWithBytes:objCType:` | yes |
  | `NSValue.init(_:withObjCType:)` | `value:withObjCType:` (class method) | no (an initializer cannot carry it) |
  | `init(pointer:)`, `init(nonretainedObject:)`, `init(range:)` | `valueWithPointer:`, `valueWithNonretainedObject:`, `valueWithRange:` (class methods) | no (the same) |
  | `getValue(_:)`, `getValue(_:size:)` | `getValue:`, `getValue:size:` | yes |
  | `objCType`, `pointerValue`, `nonretainedObjectValue`, `rangeValue` | the same names | yes |
  | `NSValue.isEqual(to:)` | `isEqualToValue:` | yes |
  | `value(of:)` | none: the page has no Objective-C side | no |
  | `NSNumber.init(value:)` | `initWithBool:`, `initWithChar:`, `initWithUnsignedChar:`, `initWithShort:`, `initWithUnsignedShort:`, `initWithInt:`, `initWithUnsignedInt:`, `initWithInteger:`, `initWithUnsignedInteger:`, `initWithLongLong:`, `initWithUnsignedLongLong:`, `initWithFloat:`, `initWithDouble:`, by the C type of D2 | yes |
  | `boolValue`, `floatValue`, `doubleValue`, `stringValue` | the same names | yes |
  | `int8Value`, `uint8Value` | `charValue`, `unsignedCharValue` | yes |
  | `int16Value`, `uint16Value` | `shortValue`, `unsignedShortValue` | yes |
  | `int32Value`, `uint32Value` | `intValue`, `unsignedIntValue` | yes |
  | `intValue`, `uintValue` | `integerValue`, `unsignedIntegerValue` | yes |
  | `int64Value`, `uint64Value` | `longLongValue`, `unsignedLongLongValue` | yes |
  | `decimalValue` | `decimalValue` | no (`Decimal` is a Swift structure here) |
  | `description(withLocale:)` | `descriptionWithLocale:` | yes |
  | `compare(_:)` | `compare:` | no (`ComparisonResult` is a Swift enumeration here) |
  | `NSNumber.isEqual(to:)` | `isEqualToNumber:` | yes |

  The Swift name `intValue` is the Objective-C `integerValue`, and the Objective-C `intValue`
  is the Swift `int32Value`; an implementation that answers selectors must not confuse the two.
  The literal initializers are `@nonobjc`, as [Nlit] declares them.
- **Initializers.** `NSValue.init(bytes:objCType:)` is the designated initializer ([Vraw]); the
  other four of `NSValue` are class methods of Objective-C that Swift shows as initializers,
  which a Swift class can only write as convenience initializers. The 13 `init(value:)` are
  designated, as [Ninit] shows them without `convenience`; the three literal initializers are
  `required convenience`, as [Nlit] shows them. Because both classes state designated
  initializers of their own, Swift source cannot write `NSValue()`, `NSNumber()`, or an
  initializer of `NSValue` on `NSNumber` (`NSNumber(range:)`); whether iOS accepts those is N10.
- **`CChar`.** [Ninit] and [Nacc] spell the type of `init(value:)` for `signed char` and of
  `int8Value` as `CChar`. On iOS that alias names `Int8`; the declarations say `Int8`, so that
  the overload set is the same wherever `CChar` names another type. The `api-docs` entries keep
  the page's spelling.
- **Discardable results.** `isEqual(to:)` of both classes, `compare(_:)`, and
  `description(withLocale:)` are `@discardableResult`: the compiler lets the result of a method
  it imports from Objective-C go unused, and a Swift declaration needs the attribute to behave
  the same. `value(of:)` has no Objective-C side and does not carry it.
- **`copy(with:)`.** `NSValue` states `NSCopying`, so it declares the requirement, with a trap
  named `NSValue.copy(with:)`. That name is no entry of this area (the requirement is
  `NSCopying.copy(with:)` of `Foundation/Root`); the trap goes with the implementation (V12).
- **What is inherited and not yet overridden.** `isEqual(_:)`, `hash`, `description`,
  `debugDescription`, and the operator `==` are members of `NSObject` and have no entry in this
  area; they are not overridden by a trap. While every initializer traps no instance exists
  that could answer them with the root class's behavior. The implementation overrides them
  (C10 to C14, S9, V8, V13, P12).

Not declared, though `api-docs` records them:

- The 13 labelled initializers: the compiler of the oracle refuses each (K3), so Nashi has no
  declaration and source that calls one does not build here either.
- The conformances of both classes to `NSCoding` and `NSSecureCoding`: neither protocol exists
  on the target. They stay uncovered until `Foundation/NSCoding` declares the protocols.
- `Sendable` needs no statement beyond the class's; `SendableMetatype` holds for every class
  that is not isolated and has no declaration of its own.

Not declared, and no entry of `api-docs`: the conformances of `Int`, `Double`, and `Bool` to
`_ObjectiveCBridgeable` (see "Not in this area"). Until the implementation adds them, known from
[Ovl] (PROMPT_AMENDMENTS item 28), the casts of K5 do not build for the target.

### Decisions taken from the pages

- [N] gives `NSValue` as the superclass of `NSNumber` and `NSDecimalNumber` as its subclass; [V]
  gives `NSObject` as the superclass of `NSValue`. Availability of both classes is from iOS 2.0;
  `getValue(_:size:)` is from iOS 11.0 and `value(of:)` from iOS 13.0; the three literal
  initializers and the nine [Conv] initializers are listed from iOS 8.0.
- `getValue(_:)` is marked deprecated from version 27.3 of every platform [Vraw]. The oracle's
  runtime is iOS 26.2 (DECISIONS.md), where it is not yet deprecated; the entry records what the
  page says (`"deprecated": true` with `deprecatedAt`), as the 15 entries of other areas with the
  same mark do.
- The three `init(_:)` of [Conv] are marked deprecated for the Swift language from version 4.0,
  with no platform version; [SE170] and [Ovl] name `init(truncating:)` as the replacement. Their
  entries carry `"deprecatedAt": {"Swift": "4.0"}`. A call builds with a deprecation warning.
- [Ninit] declares the `signed char` initializer with the parameter type `CChar` and `int8Value`
  with the result type `CChar`; the entries keep that spelling. Which integer type `CChar` names
  is not stated on those pages (K2).
- `Sendable` and `SendableMetatype` are listed for `NSNumber` and not for `NSValue`.
- The pages of the 13 labelled initializers [Ninit2] state the availability of the class and no
  deprecation, and the oracle's compiler refuses every one of them as removed from the language
  (K3). Where the two disagree the compiler decides what source can use (RULEBOOK R2, R28): the
  entries carry `null` availability for every platform and `"deprecated": false`, the form
  `api-docs` uses for a symbol a page lists and no platform has, and name no compile probe.
- [N] lists the three literal conformances without a version of their own. Their entries carry
  the availability of the one requirement each has, the literal initializer [Nlit] (iOS 8.0),
  since a conformance cannot be older than its requirement.
- [V] lists no `init()`; its subclassing notes say that a subclass calls the `init()` of the
  superclass and that the class has no designated initializer, while [Vraw] calls
  `init(bytes:objCType:)` the designated initializer. Creating an `NSValue` with `NSValue()` is
  not in this area.

### Not in this area

- `NSDecimalNumber` and `NSDecimalIsNotANumber(_:)` [N]: the area of `NSDecimalNumber`.
  `decimalValue` is here, because it is an accessor of `NSNumber`; its result type `Decimal` is
  used only through `description`, `==`, and `isNaN`.
- `init(coder:)` of both classes and the members of `NSCoding` and `NSSecureCoding`:
  `Foundation/NSCoding`. Here the two conformances are entries and nothing is archived.
- The other members [V] lists: the Foundation geometry values (`init(point:)`, `init(size:)`,
  `init(rect:)` and their accessors), the CoreGraphics, UIKit, CoreAnimation, CoreMedia, MapKit,
  SceneKit, and GameController values (`init(CGPoint:)`, `cgRectValue`, `uiEdgeInsetsValue`,
  `caTransform3DValue`, and the rest). Each needs the structure of its own framework and belongs
  to that framework's milestone.
- The conformances [N] lists that belong to other frameworks: `CKRecordValue`,
  `CKRecordValueProtocol` (CloudKit), `NSFetchRequestResult` (CoreData); and `Copyable` and
  `Escapable`, which every class type has.
- The initializers `init(truncating:)`, `init(exactly:)`, `init(_:)` of the other numeric types
  ([SE170] lists `Int8` to `UInt64`, `UInt`, `Float`, `CGFloat`) and their bridging: the BACKLOG
  line names `Int`, `Double`, and `Bool`. `Float` appears here only as the argument of
  `init(value:)` and the result of `floatValue`.
- The toll-free bridging to `CFNumber` and `CFBoolean` [N]: CoreFoundation.
- Subclassing `NSValue` or `NSNumber` ([N] and [V], subclassing notes).
- Bridging of collections that hold numbers (`[Int] as NSArray`, a dictionary with number keys):
  `Foundation/NSArray` and `Foundation/NSDictionary`. X3 below asks only what a single number
  does inside `AnyHashable`.
- The protocol `_ObjectiveCBridgeable`, through which [Ovl] makes `as` work for `Int`, `Double`,
  and `Bool`, has no documentation page and gets no entry (RULEBOOK R6); probes reach it only
  through `as`, `as?`, and `is`. The unit that implements this area under `Sources/Foundation/`
  will need the conformances, known from [Ovl] (PROMPT_AMENDMENTS item 28).

## Documented behavior

### NSNumber: creation

- D1. `NSNumber` wraps one C scalar and gives it back as any of the C numeric types or as a
  Boolean. A number object does not necessarily keep the type it was created with [N].
- D2. Each `init(value:)` returns a number that contains the argument, treated as one C type:
  `Bool` as `BOOL`, `CChar` as `signed char`, `UInt8` as `unsigned char`, `Int16` as `short`,
  `UInt16` as `unsigned short`, `Int32` as `int`, `UInt32` as `unsigned int`, `Int` as
  `NSInteger`, `UInt` as `NSUInteger`, `Int64` as `long long`, `UInt64` as
  `unsigned long long`, `Float` as `float`, `Double` as `double` [Ninit].
- D3. The 13 labelled initializers ([Ninit2]: `init(bool:)` to `init(unsignedShort:)`) have a
  page with a declaration and no description. Each page shows the Swift type of one
  `init(value:)`: `bool` Bool, `char` CChar, `unsignedChar` UInt8, `short` Int16,
  `unsignedShort` UInt16, `int` Int32, `unsignedInt` UInt32, `integer` Int, `unsignedInteger`
  UInt, `longLong` Int64, `unsignedLongLong` UInt64, `float` Float, `double` Double. No Swift
  source can call them (K3), so they have no behavior to observe; this item records only what
  the pages show.
- D4. The three literal initializers create an instance from the literal's value: an integer
  literal as `Int`, a floating-point literal as `Double`, a Boolean literal as `Bool` [Nlit].
  [Ovl] writes each as a call of `init(value:)` with that type.
- D5. A number records the numeric type it was created with and uses it when it compares and
  when it converts; `objCType`, however, need not name the type of the initializer that created
  the number [Num]. A subclass must report one of the twelve codes `c`, `C`, `s`, `S`, `i`, `I`,
  `l`, `L`, `q`, `Q`, `f`, `d` from `objCType` for the other methods to work [N]. By [Enc] they
  mean, in that order: `char`, `unsigned char`, `short`, `unsigned short`, `int`,
  `unsigned int`, `long`, `unsigned long`, `long long`, `unsigned long long`, `float`,
  `double`; [Enc] adds that `l` is a 32-bit quantity in a 64-bit program, and that `B` is the
  code of a C99 `_Bool`, which is not among the twelve.

### NSNumber: accessors

- D6. Every accessor returns the stored value converted to the type asked for [N]. Asking for a
  type that cannot hold the value gives an erroneous result ([N]: a `double` above the largest
  `float` read with `floatValue`; a negative integer read with `uintValue`. [Num]: a `float`
  above the largest `NSInteger` read as an integer), and asking for a narrower type may lose
  precision ([N]: a `double` with many digits read with `floatValue`; a large integer read with
  `int8Value`). Conversions follow the rules of C for numeric conversion [Num].
- D7. `boolValue` is `false` for a value of 0 and `true` for every other value [Nacc].
- D8. The four tables of [N] (they carry no captions; by their rows they are the Boolean, the
  signed integer, the unsigned integer, and the floating-point values) give, for the columns
  `boolValue`, `intValue`, `uintValue`, `floatValue`:
  - Boolean `false`: `false`, 0, 0, 0.0. Boolean `true`: `true`, 1, 1, 1.0.
  - signed 0: `false`, 0, 0, 0.0. Signed 1: `true`, 1, 1, 1.0. Signed -1: `true`, -1, an invalid
    result, -1.0.
  - unsigned 0: `false`, 0, 0, 0.0. Unsigned 1: `true`, 1, 1, 1.0.
  - floating 0.0: `false`, 0, 0, 0.0. Floating 1.0: `true`, 1, 1, 1.0. Floating -1.0: `true`,
    -1, an invalid result, -1.0.
- D9. `decimalValue` is the value as a `Decimal`; for a `float` or a `double` it is not
  guaranteed to be exact [Nacc].

### NSNumber: strings

- D10. `stringValue` is `description(withLocale:)` with `nil` [Nstr].
- D11. `description(withLocale:)` formats the number with the locale given, or without locale
  formatting for `nil`; a number with the integer value 522 gives the string of the three digits
  5, 2, 2. It builds the string with the string class's formatting initializer that takes a
  locale, with a format chosen by the type the number was created with [Ndesc]:

  | Created as | Format |
  |---|---|
  | `char` | `%i` |
  | `short` | `%hi` |
  | `int` | `%i` |
  | `long` | `%li` |
  | `long long` | `%lli` |
  | `unsigned char` | `%u` |
  | `unsigned short` | `%hu` |
  | `unsigned int` | `%u` |
  | `unsigned long` | `%lu` |
  | `unsigned long long` | `%llu` |
  | `float` | `%0.7g` |
  | `double` | `%0.16g` |

  `BOOL` has no row. The parameter is declared `Any?`; the page says it is an object that
  contains locale information.

### NSNumber: comparison and equality

- D12. `compare(_:)` returns `.orderedAscending` when the argument is greater than the receiver,
  `.orderedSame` when the two are equal, `.orderedDescending` when the argument is less. It
  follows the conversion rules of C: an integer compared with a floating-point number is first
  converted to floating point [Ncmp]. [CR] names the three cases.
- D13. `isEqual(to:)` (an `NSNumber` argument) is `true` when the two are the same object or
  have equivalent values as `compare(_:)` determines [Neq].
- D14. `isEqual(_:)` of the root protocol defines equality of objects; with `nil` it is `false`;
  two objects that are equal must have the same `hash` [OEq], [OHash]. Neither page says what
  `NSNumber` or `NSValue` does in `isEqual(_:)` or returns from `hash`.

### NSValue

- D15. An `NSValue` holds one C or Objective-C item: a scalar, a pointer, a structure, an object
  reference. It is immutable. The class is the public face of a class cluster whose primitive
  methods are `getValue(_:)` and `objCType` [V].
- D16. `init(bytes:objCType:)` returns a value that contains the data the first pointer points
  to, taken to be of the type the second argument encodes. The encoding is a C string in the
  form the compiler's `@encode()` produces; the page says to take it from `@encode()` and not to
  write it by hand. The object returned may be another object than the one that received the
  message [Vraw]. The type must have a constant length: no C string, no variable-length array
  or structure; a pointer to such an item can be stored [Val].
- D17. `init(_:withObjCType:)` has the same effect as `init(bytes:objCType:)` [Vraw].
- D18. `getValue(_:)` copies the value into the buffer, which must be large enough for it;
  `getValue(_:size:)` does the same, `size` being the number of bytes to copy [Vraw].
- D19. `objCType` is a C string that holds the Objective-C type of the contained data, the same
  string `@encode()` gives [Vraw].
- D20. `init(pointer:)` holds the pointer itself, not what it points to, and is equivalent to
  creating the value from the address of the pointer variable with the encoding of `void *`
  (`^v` by [Enc]: `^` for a pointer, `v` for `void`). `pointerValue` returns the value as an
  untyped pointer; its result is undefined when the value was not created to hold an item of
  pointer size [Vptr].
- D21. `init(nonretainedObject:)` holds a reference to the object without retaining it and is
  equivalent to creating the value from the address of the object variable with the encoding of
  `void *`. `nonretainedObjectValue` returns it; its result is undefined when the value was not
  created to hold an item of pointer size [Vptr].
- D22. `init(range:)` holds an `NSRange`, and `rangeValue` returns the range [Vrng]. [Val]
  creates the same value from the address of a range with the encoding of `NSRange`.
- D23. `isEqual(to:)` (an `NSValue` argument) is `true` when the two values are equal; the class
  compares the type and the contents [Veq].
- D24. `value(of:)` is generic over a type `StoredType`, takes that metatype, and returns
  `StoredType?`. The page has a declaration and no description [Vraw].
- D25. [Enc]: a structure is encoded as `{name=...}` with the codes of its fields in order after
  the tag; a pointer as `^` and the code of the pointee; an object reference as `@`. The same
  encoding results from a structure's type name and from its tag.

### Bridging and the initializers of Int, Double, Bool

- D26. The Swift numeric types are the value types that correspond to `NSNumber`; a value is
  cast to the reference type, and back, with `as` [WFT].
- D27. `value as NSNumber` gives a number equal to `NSNumber(value: value)` ([SE170]; [Ovl]
  writes it so for every numeric type and for `Bool`).
- D28. `number as? T` asks whether the value stored in the number can be expressed safely as a
  `T`, whatever type the number was created with: a number created from the `UInt32` 543 casts
  to `UInt32` and to `Int16` as 543, and to `Int8` as `nil`. `is` answers as `as?` does [SE170].
  [Ovl] writes the conditional cast of each integer type and of `Bool` as that type's
  `init(exactly:)`.
- D29. `init(truncating:)` gives what the accessor of that type gives: `intValue`,
  `doubleValue`, `boolValue` ([SE170]; [Ovl]). The deprecated `init(_:)` is written the same way
  in [Ovl]. (One example of [SE170] says the unlabelled initializer of `Int8` gives `nil` for a
  number too large; its design section and [Ovl] make it the truncating one, non-optional.)
- D30. `init?(exactly:)` is `nil` when the type cannot express the number's value exactly
  [SE170]. As [Ovl] writes it:
  - `Int`: take `intValue`; succeed when a number created from that `Int` is equal (`==`) to the
    argument.
  - `Double`: when the first character of the argument's `objCType` is `Q`, convert
    `uint64Value` exactly or fail; when it is `q`, convert `int64Value` exactly or fail;
    otherwise convert `doubleValue` exactly.
  - `Bool`: `true` when the argument is the Boolean-true object or is equal to the number 1;
    `false` when it is the Boolean-false object or is equal to the number 0; otherwise `nil`.
- D31. The conditional cast to `Double` in [Ovl] succeeds with the number's `doubleValue` when
  that is a NaN, and otherwise is `Double(exactly:)`.
- D32. A forced cast `as!` whose conditional form fails stops the program with a fatal error
  [Ovl]. An unconditional bridge of a number that does not fit (what a parameter imported from
  Objective-C performs) gives 0 or `false` in [Ovl]; no Swift source of a probe reaches that
  path.
- D33. Inside `AnyHashable`, [Ovl] represents a number as the first of these that applies: for
  the Boolean-true and Boolean-false objects, the `Bool`; when a number created from
  `int64Value` equals it, that `Int64`; when a number created from `uint64Value` equals it, that
  `UInt64`; when a number created from `doubleValue` equals it, that `Double`. The stated
  purpose is that a number and the Swift value it stands for meet as the same key.

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- Record Swift values only: `Bool`, `Int`, `String`, arrays and string-keyed dictionaries of
  them. Never hand an `NSNumber` or an `NSValue` to the recorder (RULEBOOK R58).
- The recorder rounds floating-point numbers to 6 decimal places. Where the digits beyond that
  decide an item (a `float` widened to `double`, a large integer read as `double`), record the
  Swift description of the value (`String(x)`) or its `bitPattern` in hexadecimal as a string.
  Record 64-bit integers outside ±2^53 as strings too (`String(x)`).
- `objCType` is a pointer: record `String(cString: v.objCType)`.
- Record a `ComparisonResult` as one of three strings chosen with a `switch` over its cases.
- Record `Decimal` results through `description`, and `isNaN` as a `Bool`.
- Swift has no `@encode()`. A probe writes an encoding as a string literal passed where
  `UnsafePointer<CChar>` is expected (valid for the call), using only the codes of [Enc] and D5:
  `c`, `C`, `s`, `S`, `i`, `I`, `q`, `Q`, `f`, `d`, `^v`, and a structure of those. Where a
  probe needs the encoding the framework itself uses for a type, it takes the pointer another
  value's `objCType` returned (of a number, of a range value) while that value is alive.
- The buffer given to `getValue` is the probe's own memory of exactly the stored size
  (`withUnsafeMutableBytes(of:)` on a variable of the stored type), except where an item says
  otherwise. `getValue(_:size:)` is always given the stored size: any other size ended the
  process ("Ended the process").
- Where an item means the `signed char` initializer or `int8Value`, write the type as `Int8`,
  not `CChar`: the alias is the compiling platform's, and with another meaning the same source
  would pick another `init(value:)` ("What Nashi declares"). K2 alone asks about the alias.
- `getValue(_:)` is deprecated only from version 27.3 [Vraw]; at the oracle's 26.2 a call
  builds without a warning. The three `init(_:)` of [Conv] build with a deprecation warning,
  which is not an error.
- For the casts, the operand must be a variable or a constant of the stated type, not a literal:
  `5 as NSNumber` goes through the literal initializer (D4), `x as NSNumber` with `x: Int`
  through the bridge (D27).
- Identity is observed with `===`; the items that use it say so.
- Hash values are recorded as equalities between two hashes unless an item asks for the value.
- On Linux the probes of this area are built against the toolchain's Foundation until the
  area is listed in `conformance/TARGET_AREAS.txt`, and against Nashi's from then on. Three
  kinds of statement may not build against the toolchain's: the coercion `x as NSNumber` of a
  value, a member this area lists that the toolchain's module lacks, and a deprecated one it
  has removed. Whether each builds is found with `harness/build-request`, not from this memo;
  the forms `x as Any as? NSNumber` and `x as AnyObject as? NSNumber` reach the same bridge
  through a dynamic cast and are separate items (B9) for that reason.
- Items marked "may end the process" can raise an Objective-C exception or trap on iOS: each is
  alone in its probe, records every other value before the call in question, and is handled by
  RULEBOOK R64 if it does end the process.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `NSNumber(value: 5)`, `NSNumber(value: 5.5)`, and `NSNumber(value: true)`, with
  untyped literals, build without ambiguity among the 13 overloads; which overload each takes is
  shown by `objCType` and `stringValue` being equal to those of `NSNumber(value: Int(5))`,
  `NSNumber(value: Double(5.5))`, `NSNumber(value: Bool(true))`. The build decides; `api-docs`
  is corrected from a diagnostic (R28).
- K2. Whether each of the 13 `init(value:)` builds with an argument of exactly its type,
  `Int8(1)` for the `CChar` one, and whether `type(of: n.int8Value) == Int8.self`.
- K3. Whether each of the 13 labelled initializers of D3 builds, with its label and type, as a
  non-failable initializer whose result is assigned to a constant of type `NSNumber`. Answered
  by the oracle's build (first run of this area, R28): none builds; Xcode's compiler rejects
  each of the 13 as obsoleted in Swift 3 and renamed to `init(value:)`. They are unavailable,
  not deprecated: a deprecated member builds with a warning and these do not build. Their
  `api-docs` entries therefore carry `null` availability ("Decisions taken from the pages") and
  name no compile probe, Nashi does not declare them, and no probe calls them.
- K4. Whether `let a: NSNumber = 5`, `let b: NSNumber = 5.5`, `let c: NSNumber = true` build,
  and whether `NSNumber(integerLiteral: 5)`, `NSNumber(floatLiteral: 5.5)`,
  `NSNumber(booleanLiteral: true)` build as direct calls.
- K5. Whether, for `i: Int`, `d: Double`, `b: Bool`, and `n: NSNumber`, each of `i as NSNumber`,
  `d as NSNumber`, `b as NSNumber`, `n as? Int`, `n as? Double`, `n as? Bool`, `n is Int`,
  `n is Double`, `n is Bool` builds.
- K6. Whether `Int(truncating: n)`, `Int(exactly: n)`, and the same for `Double` and `Bool`
  build, `init(exactly:)` giving an optional; whether `Int(n)`, `Double(n)`, `Bool(n)` build
  (with a deprecation warning) and give a non-optional.
- K7. Whether `n.isEqual(to: m)` with `m: NSNumber` and `n.isEqual(to: v)` with `v: NSValue`
  both build on a receiver of type `NSNumber` (the two methods differ only in the parameter
  type), and `v.isEqual(to: n)` on a receiver of type `NSValue`.
- K8. Whether `v.value(of: NSRange.self)` builds and has the type `NSRange?`, and likewise
  `v.value(of: Int32.self)` the type `Int32?`.
- K9. Whether a constant of type `NSNumber` can be passed to a generic function that requires
  `T: Sendable`, and both classes to ones that require `Hashable`, `CVarArg`,
  `CustomStringConvertible`, `CustomDebugStringConvertible`, `NSCopying`; `NSNumber` to ones
  that require each of the three literal protocols.
- K10. Whether `n.compare(m)` has the type `ComparisonResult` and `n.description(withLocale:)`
  accepts `nil`, a `Locale`, and an `NSLocale`.

### T: the type a number reports

- T1. `objCType` of a number from each of the 13 `init(value:)`, with the value 1 (`true` for
  `Bool`). Open for each: the code of the C type of D2 as [Enc] gives it (`c` for `BOOL` and for
  `CChar`, `C`, `s`, `S`, `i`, `I`, `q` for `Int` and `Int64`, `Q` for `UInt` and `UInt64`,
  `f`, `d`), a wider code (D5 says the type need not be kept), `l` or `L` for `Int` and `UInt`,
  or `B` for `Bool`. Record the 13 strings.
- T2. Whether the value changes the code: `objCType` of `NSNumber(value: Int64(1))`, of
  `NSNumber(value: Int64.max)`, of `NSNumber(value: UInt64(1))`, of
  `NSNumber(value: UInt64.max)` (a value above `Int64.max`), of `NSNumber(value: UInt32.max)`,
  of `NSNumber(value: Double(1))`, and of `NSNumber(value: Float(1.5))`. Open: one code per
  initializer, or a code chosen by the magnitude of the value.
- T3. Withdrawn: it asked whether a labelled initializer of D3 gives the same number as the
  `init(value:)` of its type. By K3 no labelled initializer builds, so nothing is open; the
  number is kept so that the items after it keep theirs.
- T4. `objCType` and `stringValue` of the three literal forms of K4 against `NSNumber(value:)`
  of `Int`, `Double`, and `Bool` (D4 says they are the same).
- T5. Whether two numbers created from the same `Bool` are one object
  (`NSNumber(value: true) === NSNumber(value: true)`, and the same for `false`), and whether a
  `Bool` number is the same object as `true as NSNumber` and as the literal `true` assigned to
  an `NSNumber`. [N] says Boolean values correspond to `CFBoolean`, and D30 and D33 speak of
  "the" Boolean-true object. Record the four identities.
- T6. Whether a number created from a `Bool` stays distinguishable from the integer 1: for
  `NSNumber(value: true)` and `NSNumber(value: Int(1))` record `objCType`, `stringValue`, `==`
  between them, and `===` between them.

### A: accessors

For every item, record each named accessor of the one number; values per "Means of observation".

- A1. The rows of D8, each as its own inputs: `Bool` `false` and `true`; `Int` 0, 1, -1;
  `UInt` 0 and 1; `Double` 0.0, 1.0, -1.0; for each, `boolValue`, `intValue`, `uintValue`,
  `floatValue`. For -1 and -1.0 the table calls `uintValue` invalid: open are `UInt.max` (the
  conversion of C for the integer), 0, and any other value.
- A2. All 14 accessors of one small value that every type holds: `NSNumber(value: Int(42))`,
  and the same of `NSNumber(value: Double(42))` and `NSNumber(value: true)`.
- A3. Integers too wide for the type asked: `NSNumber(value: Int(300))` read with `int8Value`
  and `uint8Value` (open: the low byte, 44, as C truncates; a clamp to 127 and 255; 0);
  `NSNumber(value: Int(70000))` with `int16Value` and `uint16Value` (the low 16 bits are 4464);
  `NSNumber(value: Int64(5_000_000_000))` with `int32Value` and `uint32Value` (the low 32 bits
  are 705032704); `NSNumber(value: Int(-1))` with `uint8Value`, `uint16Value`, `uint32Value`,
  `uint64Value`.
- A4. Unsigned values above the signed maximum: `NSNumber(value: UInt64.max)` with `int64Value`
  and `intValue` (open: -1, `Int64.max`), `uint64Value`, `doubleValue`, `floatValue`,
  `boolValue`; `NSNumber(value: UInt8(200))` with `int8Value` (open: -56, 127) and `intValue`
  (200 if the type is kept).
- A5. Fractions read as integers: `NSNumber(value: 3.99)` and `NSNumber(value: -3.99)` with
  `intValue`, `int8Value`, `uintValue` (open for the first two: 3 and -3 as C truncates toward
  zero, or 4 and -4 by rounding); `NSNumber(value: 0.5)` with `boolValue` and `intValue` (D7
  makes `boolValue` `true` since the value is not 0; a conversion to an integer first would give
  `false`); `NSNumber(value: -0.0)` with `boolValue`.
- A6. Whether `boolValue` looks at the whole value: `NSNumber(value: Int(256))`,
  `NSNumber(value: Int64(1) << 32)`, `NSNumber(value: Int(-1))`, `NSNumber(value: UInt64.max)`,
  each with `boolValue` (D7: all `true`; a truncation to a byte or to 32 bits first would give
  `false` for the first two).
- A7. Floating values no integer holds: `NSNumber(value: 1e30)`, `NSNumber(value: -1e30)`,
  `NSNumber(value: Double.infinity)`, `NSNumber(value: -Double.infinity)`,
  `NSNumber(value: Double.nan)`, each with `intValue`, `int64Value`, `uint64Value`,
  `int32Value`, `int8Value`, `boolValue`. D6 calls the result erroneous; open are 0, the
  minimum or the maximum of the type, and other values. Record as strings. `boolValue` of a NaN
  is `true` by D7 as written.
- A8. `floatValue` of doubles: `NSNumber(value: 0.1)` (precision loss, D6), `NSNumber(value:
  1e300)` (open: infinity, the largest finite `Float`), `NSNumber(value: 1e-300)` (open: 0, the
  least positive `Float`), `NSNumber(value: Double.nan)` (`isNaN`).
- A9. `doubleValue` of a `Float` number: `NSNumber(value: Float(0.1))`. Open: the widened
  `Float` (0.10000000149011612) or 0.1. Record `String(n.doubleValue)`.
- A10. `doubleValue` and `floatValue` of integers they cannot hold exactly:
  `NSNumber(value: Int64(9_007_199_254_740_993))` (2^53 + 1) with `doubleValue`,
  `NSNumber(value: Int64.max)` and `NSNumber(value: Int64.min)` with `doubleValue`,
  `NSNumber(value: Int32(16_777_217))` with `floatValue`. Open: round to nearest even, as C
  does, or another rounding. Record as strings.
- A11. `decimalValue`: its `description` for `NSNumber(value: Int(42))`, `NSNumber(value:
  Int(-7))`, `NSNumber(value: true)`, `NSNumber(value: UInt64.max)`, `NSNumber(value:
  Int64.min)`, `NSNumber(value: Double(0.1))`, `NSNumber(value: Float(0.1))`, `NSNumber(value:
  Double(1e20))`, `NSNumber(value: Double(1.0) / 3.0)`. D9 leaves the floating ones open: the
  short decimal (`0.1`), the exact binary expansion, or a value cut at some number of digits.
  For `NSNumber(value: Double.nan)` and `NSNumber(value: Double.infinity)` record `isNaN` and
  `description`.
- A12. The extremes of each integer type read back with the accessor of the same type:
  `Int8.min`, `Int8.max`, `UInt8.max`, `Int16.min`, `Int16.max`, `UInt16.max`, `Int32.min`,
  `Int32.max`, `UInt32.max`, `Int.min`, `Int.max`, `UInt.max`, `Int64.min`, `Int64.max`,
  `UInt64.max` (D2 says the number contains the value; record as strings), and
  `Float.greatestFiniteMagnitude` with `floatValue`, `Double.greatestFiniteMagnitude` and
  `Double.leastNonzeroMagnitude` with `doubleValue` (record the `bitPattern`).

- A13. `decimalValue` beside `stringValue` of the same number: for each of `NSNumber(value:
  Int(42))`, `NSNumber(value: Int(-7))`, `NSNumber(value: UInt64.max)`, `NSNumber(value:
  true)`, `NSNumber(value: Double(0.5))`, `NSNumber(value: Double(0.1))`, `NSNumber(value:
  Double(1e20))`, and `NSNumber(value: Float(0.1))`, record `decimalValue.description`,
  `stringValue`, and whether the two strings are equal. Open: equal for every integer and for
  0.5 and different where S3, S5, and A11 leave the digits open (0.1 as a `double` and as a
  `float`, 1e20, where the two may differ in digits or in the exponent form); `true` gives 1
  from one and may give a word from the other (S1). Each number is a case of its own.

### S: strings

"By the table" means: the result of the C format D11 names for the type of D2, applied to the
value. These expectations are derived from the format, not stated on the page.

- S1. `stringValue` of `NSNumber(value: true)` and of `NSNumber(value: false)`. D11 has no row
  for `BOOL`. Open: the digits 1 and 0 (the `char` row), the words `true` and `false`, or `YES`
  and `NO`.
- S2. `stringValue` of the integer kinds: `NSNumber(value: Int8(65))` (open: the digits 6 and 5
  by the `%i` of the table, or the letter with that code), `NSNumber(value: Int8(-5))`,
  `NSNumber(value: UInt8(200))`, `NSNumber(value: Int16.min)`, `NSNumber(value: UInt16.max)`,
  `NSNumber(value: Int32.min)`, `NSNumber(value: UInt32.max)`, `NSNumber(value: Int(0))`,
  `NSNumber(value: Int.min)`, `NSNumber(value: Int64.max)`, `NSNumber(value: UInt64.max)`
  (open for the last: 18446744073709551615 by `%llu`, or -1 if the value is read as signed).
- S3. `stringValue` of doubles, where `%0.16g` and the shortest string that reads back as the
  same value differ, or where the form changes: `0.1 + 0.2` (by the table 0.3; shortest
  0.30000000000000004), `Double(1) / 3` (16 threes by the table), `Double(2) / 3`, `Double.pi`,
  `1.0` (by the table without a fraction part), `100.0`, `-0.0` (by the table with a minus
  sign), `0.0001` and `0.00001` (by the table the second in exponent form with a two-digit
  exponent), `1e15` and `1e16` (by the table the second in exponent form), `1e21`,
  `123456789.125`, `Double.greatestFiniteMagnitude`, `Double.leastNonzeroMagnitude`,
  `5e-324`.
- S4. `stringValue` of `NSNumber(value: Double.nan)`, `NSNumber(value: Double.infinity)`,
  `NSNumber(value: -Double.infinity)`. Open: the lower-case words of the C format, capitalized
  forms, or others.
- S5. `stringValue` of floats: `Float(0.1)` (by the `float` row 0.1; if the number is formatted
  as a `double`, the widened digits), `Float(1.5)`, `Float.pi` (seven significant digits by the
  table), `Float(1234567)`, `Float(16_777_216)` (by the table in exponent form),
  `Float.greatestFiniteMagnitude`, `Float.nan`.
- S6. Whether `description(withLocale: nil)` equals `stringValue` (D10) for one number of each
  kind: `Bool`, `Int`, `UInt64.max`, `Float(0.1)`, `Double(1234.5)`.
- S7. `description(withLocale:)` with a locale, for `NSNumber(value: Double(1234.5))`,
  `NSNumber(value: Int(1234567))`, `NSNumber(value: Double(-0.5))`, and `NSNumber(value:
  true)`, with `Locale(identifier: "en_US")`, `Locale(identifier: "fr_FR")`,
  `Locale(identifier: "de_DE")`, and `Locale(identifier: "ar_EG")`. Open for each: whether the
  decimal separator is the locale's, whether digits are grouped, whether the digits are the
  locale's own, whether the integer is touched at all. Record the strings, and their Unicode
  scalar values where a string is not ASCII.
- S8. Whether an `NSLocale` object (`NSLocale(localeIdentifier: "fr_FR")`) gives the same string
  as the `Locale` of the same identifier for `NSNumber(value: Double(1234.5))`.
- S9. `description`, `debugDescription`, `String(describing: n)`, and the interpolation
  `"\(n)"` against `stringValue`, for `NSNumber(value: Int(42))`, `NSNumber(value:
  Double(0.1) + 0.2)`, `NSNumber(value: true)`, `NSNumber(value: Float(0.1))`. [ODesc] says
  only that `description` describes the object. Record each string.

### C: comparison, equality, hash

Record `compare` in both directions for every pair, as the strings of "Means of observation".

- C1. Within one kind: `Int` 1 and 2, 2 and 2, -1 and 1; `Double` 1.5 and 2.5; `UInt64.max` and
  `UInt64.max - 1`; `Int64.min` and `Int64.max`; `Bool` `false` and `true`, `true` and `true`.
- C2. Integer against floating (D12): `Int(1)` and `Double(1.5)`, `Int(2)` and `Double(1.5)`,
  `Int(1)` and `Double(1.0)`, `Int(-1)` and `Double(-0.5)`.
- C3. Integer against floating where the conversion of D12 loses the difference:
  `Int64(9_007_199_254_740_993)` against `Double(9_007_199_254_740_992)`. Open: `.orderedSame`
  (the integer converted to `double` first, as D12 says) or `.orderedDescending` (compared
  exactly). Also `Int64.max` against `Double(9_223_372_036_854_775_807)` (which is 2^63 as a
  `double`), and `UInt64.max` against `Double(18_446_744_073_709_551_615)`.
- C4. Signed against unsigned: `Int64(-1)` against `UInt64.max`. Open: `.orderedSame` (C
  converts the signed operand to unsigned), or `.orderedAscending` (compared by value). Also
  `Int(-1)` against `UInt(1)`, `Int64.max` against `UInt64(Int64.max) + 1`, `Int8(-1)` against
  `UInt8(255)`, `Int32(-1)` against `UInt32.max`.
- C5. `Float` against `Double`: `Float(0.1)` against `Double(0.1)` (the widened float is the
  greater; equal if both are narrowed), `Float(0.5)` against `Double(0.5)`,
  `Float(16_777_216)` against `Int32(16_777_217)`.
- C6. `Bool` against the other kinds: `true` against `Int(1)`, `Int(2)`, `Double(1.0)`,
  `Double(0.5)`; `false` against `Int(0)`, `Double(-0.0)`.
- C7. Zeros and infinities: `Double(0.0)` against `Double(-0.0)`; `Double.infinity` against
  `Double.greatestFiniteMagnitude`, against `Int64.max`, and against itself;
  `-Double.infinity` against `Int64.min`.
- C8. NaN: `NSNumber(value: Double.nan)` against `Double(1.0)`, `Int(1)`, `Double.infinity`,
  against a second number created from `Double.nan`, and against itself (the same object). In C
  every ordered comparison with a NaN is false, which fits none of the three results. Record
  each in both directions.
- C9. `isEqual(to:)` (the `NSNumber` one) for every pair of C2 to C8, to be read against D13:
  it must be `true` exactly where `compare` gave `.orderedSame`, and for the same object. The
  NaN compared with itself, as the same object, separates the two halves of D13.
- C10. `isEqual(_:)` (the root protocol's, argument `Any?`) of `NSNumber(value: Int(1))` with:
  `nil`; `NSNumber(value: Int(1))`; `NSNumber(value: Double(1.0))`; `NSNumber(value: true)`;
  `NSNumber(value: Int(2))`; the string `"1"`; the Swift `Int` 1 passed as `Any`; an `NSValue`
  created with `init(bytes:objCType:)` from an `Int` 1 and the number's own `objCType`. D14
  gives `false` for `nil` and nothing else.
- C11. The operator `==` between two `NSNumber` constants, and `!=`, for the pairs `Int(1)` and
  `Double(1.0)`, `Int(1)` and `Int(2)`, `true` and `Int(1)`, `Float(0.1)` and `Double(0.1)`, a
  NaN and itself; whether `==` agrees with `isEqual(_:)` in each.
- C12. `hash` of numbers that are equal: record whether `hash` is the same for
  `NSNumber(value: Int(1))`, `NSNumber(value: Int8(1))`, `NSNumber(value: UInt64(1))`,
  `NSNumber(value: Double(1.0))`, `NSNumber(value: Float(1.0))`, `NSNumber(value: true)`. D14
  requires it for those that C10 found equal.
- C13. The value of `hash`, as a string: for `Int` 0, 1, 2, 42, -1, `Int.max`; for `Double`
  0.5, 1.5, -0.0, a NaN; for `Bool` `false` and `true`. Open: the integer value itself, a mix
  of its bits, the bits of the `double`. Also whether `hashValue` (of `Hashable`) equals
  `hash`.
- C14. In a `Set<NSNumber>`: the count after inserting `NSNumber(value: Int(1))`,
  `NSNumber(value: Double(1.0))`, `NSNumber(value: true)`, `NSNumber(value: Int(2))`; and
  whether a `[NSNumber: String]` dictionary filled under the key `NSNumber(value: Int(7))`
  answers for the key `NSNumber(value: Double(7.0))`.

### B: bridging, and the initializers of Int, Double, Bool

- B1. To the reference type (D27): for `i: Int = 42`, `d: Double = 1.5`, `b: Bool = true`,
  record of `i as NSNumber`, `d as NSNumber`, `b as NSNumber`: `objCType`, `stringValue`, and
  `isEqual(to:)` against `NSNumber(value:)` of the same variable. Boundaries: `Int.min`,
  `Double.nan` (`doubleValue.isNaN`), `-0.0` (the sign of `doubleValue`), `false`.
- B2. `as? Int` (D28, D30): of numbers created from `Int(42)`, `Int8(-5)`, `UInt64(42)`,
  `UInt64.max` (does not fit), `UInt64(Int64.max)`, `Double(42.0)` (open: 42, or `nil` because
  the number is floating), `Double(42.5)`, `Double(1e30)`, `Double.nan`, `Double.infinity`,
  `Double(-0.0)`, `Float(3.0)`, `true` and `false` (open: 1 and 0, or `nil`). Record the value
  or the string `nil`.
- B3. `as? Double` (D28, D30, D31): of numbers created from `Double(1.5)`, `Int(42)`,
  `Int64(9_007_199_254_740_993)` (not exact as a `double`: `nil` by D30),
  `Int64(9_007_199_254_740_992)`, `UInt64.max` (`nil` by D30), `UInt64(1) << 63`,
  `Int64.min`, `Float(0.1)` (open: the widened value, or `nil`), `Double.nan` (D31: a NaN, not
  `nil`), `Float.nan`, `Double.infinity`, `true`. Record `String(value)` or `nil`.
- B4. `as? Bool` (D30): of numbers created from `true`, `false`, `Int(1)`, `Int(0)`, `Int(2)`,
  `Int(-1)`, `Double(1.0)`, `Double(0.0)`, `Double(-0.0)`, `Double(0.5)`, `Double.nan`,
  `UInt8(1)`, `Float(1.0)`. By D30 as [Ovl] writes it: the value for those equal to 0 or 1,
  `nil` for the others. Open besides: `true` for every nonzero value.
- B5. `is`: `n is Int`, `n is Double`, `n is Bool` for one input of B2, B3, and B4 each where
  the cast succeeds and one where it fails; D28 says `is` answers as `as?` does.
- B6. `init(exactly:)` of each of the three types, with the same inputs as B2, B3, and B4;
  whether each result equals the conditional cast's. D31 predicts one difference: for a NaN,
  `Double(exactly:)` (open: `nil`, since a NaN equals nothing, or a NaN) against `as? Double`.
- B7. `init(truncating:)` (D29): `Int(truncating:)` against `intValue`, `Double(truncating:)`
  against `doubleValue`, `Bool(truncating:)` against `boolValue`, for numbers created from
  `Int(42)`, `Double(3.99)`, `Double(-3.99)`, `UInt64.max`, `Double(1e30)`, `Double(0.5)`,
  `Int(256)`, `Float(0.1)`, `true`.
- B8. The deprecated `init(_:)` (D29): `Int(n)`, `Double(n)`, `Bool(n)` for numbers created
  from `Double(3.99)`, `UInt64.max`, `Int(2)`, against `init(truncating:)` of the same number.
- B9. The dynamic forms: for `i: Int = 42`, `d: Double = 1.5`, `b: Bool = true`, whether
  `(i as Any) as? NSNumber`, `(d as Any) as? NSNumber`, `(b as Any) as? NSNumber`, and
  `(i as AnyObject) as? NSNumber` are non-nil, and their `objCType` and `stringValue`; and for
  `n = NSNumber(value: Int(42))`, `(n as Any) as? Int`, `(n as Any) as? Double`,
  `(n as Any) as? Bool`, `(n as Any) as? String` (`nil` expected: no bridge between a number
  and a string).
- B10. The round trip keeps the value and loses the type (D28): `(Int8(5) as NSNumber) as?
  Int`, `(UInt64(5) as NSNumber) as? Int`, `(Float(2.5) as NSNumber) as? Double`,
  `(Int(1) as NSNumber) as? Bool`, `(true as NSNumber) as? Int` with `true` held in a `Bool`
  variable, `(Double(1.0) as NSNumber) as? Int`.
- B11. An optional operand: for `o: NSNumber? = nil` and for `o = NSNumber(value: Int(3))`,
  `o as? Int`; for `oi: Int? = 3`, whether `oi as NSNumber?` builds and what it holds.

- B12. `init(truncating:)`, each type on values it holds (D29): `Int(truncating:)` of numbers
  created from `Int(42)`, `Int64(-7)`, `UInt8(200)`; `Double(truncating:)` of numbers created
  from `Double(1.5)`, `Int(42)`, `Float(2.5)`; `Bool(truncating:)` of numbers created from
  `true`, `false`, `Int(1)`, `Int(0)`. Record the value and whether it equals the accessor
  (`intValue`, `doubleValue`, `boolValue`) of the same number. The three types are three cases.
- B13. `init(truncating:)` at the edges, each type a case of its own. `Int(truncating:)` of
  numbers created from `UInt64.max`, `Double(1e30)`, `Double(-3.99)`, `Double.nan`
  (open as in A4, A5, A7; record as strings). `Double(truncating:)` of numbers created from
  `Int64(9_007_199_254_740_993)`, `UInt64.max`, `Int64.min`, `Float(0.1)` (open as in A9 and
  A10; record `String(value)`). `Bool(truncating:)` of numbers created from `Double(0.5)`,
  `Int(256)`, `Int64(1) << 32`, `Double(-0.0)`, `Double.nan` (open as in A5 and A6). For each,
  also whether it equals the accessor of the same number.
- B14. `init(truncating:)` together with the other ways to and from a number, each type a case
  of its own: for `i: Int = 42`, `Int(truncating: i as NSNumber)`; for `n: NSNumber = 5.5` (the
  literal form), `Int(truncating: n)`, `Double(truncating: n)`, `Bool(truncating: n)`; for a
  number `n` created from `Double(3.99)`, whether `NSNumber(value: Int(truncating: n))` is
  `isEqual(to:)` `n` (expected `false`: the value was cut) and the same for a number created
  from `Double(42.0)` (expected `true` if C2 finds integer and floating numbers of one value
  equal); for a number created from `Double(3.99)`, `Int(truncating: n)` beside `n as? Int` and
  `Int(exactly: n)` (a value beside two `nil`, by D29 and D30); the same for `Bool` with a
  number created from `Int(2)`, and for `Double` with one created from
  `Int64(9_007_199_254_740_993)`.
- B15. The deprecated `init(_:)` on values each type holds (D29): `Int(n)`, `Double(n)`,
  `Bool(n)` with the inputs of B12, type by type. Record the value and whether it equals
  `init(truncating:)` of the same number. Each use builds with a deprecation warning (K6).
- B16. The deprecated `init(_:)` at the edges, with the inputs of B13, type by type. The result
  is not optional (K6). Open: the truncating value, as D29 has it from [Ovl], or another value;
  the one example of [SE170] that shows `nil` cannot hold for a result that is not optional.
  Record as in B13, and whether each equals `init(truncating:)` of the same number.
- B17. The deprecated `init(_:)` together with the other ways, type by type: `Int(i as
  NSNumber)` for `i: Int = 42`; `Int(n)`, `Double(n)`, `Bool(n)` for `n: NSNumber = 5.5`;
  and, for the three numbers of B14 whose conditional cast fails, `Int(n)` beside `n as? Int`,
  `Bool(n)` beside `n as? Bool`, `Double(n)` beside `n as? Double`.

### V: raw values

- V1. Round trip of scalars: a value created with `init(bytes:objCType:)` from an `Int32`
  -123456 with `"i"`, from an `Int64.min` with `"q"`, from a `Double` 1.5 with `"d"`, from a
  `UInt8` 200 with `"C"`; read back with `getValue(_:size:)` into a variable of the same type,
  and `String(cString: objCType)` (D19: the encoding given).
- V2. A structure: two `Int32` fields 7 and -9 with the encoding `"{P=ii}"`, and an `Int32` 7
  followed by a `Double` 2.5 (16 bytes with padding in Swift's layout of that struct) with
  `"{Q=id}"`; read back the fields, and `objCType`. Open: whether `objCType` returns the
  string given, character for character.
- V3. The value is a copy (D15, D16): change the source variable after creating the value, then
  read with `getValue(_:size:)`; the original bytes are expected.
- V4. `init(_:withObjCType:)` against `init(bytes:objCType:)` with the same `Int32` and `"i"`
  (D17): `isEqual(to:)` between the two, and the same bytes and `objCType` from each.
- V5. `getValue(_:)` (deprecated from 27.3) against `getValue(_:size:)` for the value of V2:
  the same bytes.
- V6. `getValue(_:size:)` with a size that is not the stored size, for a value holding an
  `Int64` 0x0102030405060708 with `"q"`: size 4 into an 8-byte buffer pre-filled with 0xFF
  bytes, and size 16 into a 16-byte buffer pre-filled with 0xFF. Open: the first `size` bytes
  copied and the rest untouched; the whole value copied whatever the size; nothing copied; an
  exception. May end the process; the two sizes are separate cases. Both ended the process in
  the oracle's first run (see "Ended the process"); the probes `v6_getValue_size_equal_int64`
  (the same value, size 8 into a 16-byte buffer pre-filled with 0xFF) and
  `v6_getValue_size_equal_int32` (an `Int32` 0x01020304 with `"i"`, size 4 into an 8-byte
  buffer pre-filled with 0xFF) take their place and record the bytes: whether exactly `size`
  bytes are copied and the rest left untouched when the size is the stored size.
- V7. `isEqual(to:)` between values (D23): same bytes and same encoding (`true`); the same four
  bytes with `"i"` and with `"I"` (`false` by D23: the type differs); the same encoding with
  other bytes (`false`); two encodings that are equal strings held in different memory;
  `"{P=ii}"` against `"{R=ii}"` with the same bytes (open: whether the tag is part of the
  type); the value compared with itself.
- V8. `isEqual(_:)`, `==`, and `hash` of two values that V7 found equal and of two it found
  different: D14 requires equal hashes for the equal pair. Also `isEqual(_:)` with `nil` and
  with a string.
- V9. A number as a value: for `NSNumber(value: Int32(7))`, `getValue(_:size:)` with the size
  of the Swift type passed to `init(value:)` (`MemoryLayout<Int32>.size`, a fixed input that
  does not depend on the answer; record the bytes and the `objCType` code), and for
  `NSNumber(value: Double(2.5))` the same. Open: whether the bytes are those of the type
  `objCType` names.
- V10. A value against a number: `v` created with `init(bytes:objCType:)` from an `Int32` 7
  with `"i"`, and `n = NSNumber(value: Int32(7))`. Record `v is NSNumber`, `v.isEqual(to: n)`
  (the `NSValue` one), `n.isEqual(to: v)` (the `NSValue` one, K7), `v.isEqual(n)`,
  `n.isEqual(v)`, `v == n`, and whether the hashes are equal. Open: the cluster returns a
  number for a numeric encoding (D16 allows another object), or a plain value that is, or is
  not, equal to the number.
- V11. `value(of:)` (D24): for a value created from an `Int32` 7 with `"i"`:
  `value(of: Int32.self)` (expected 7), `value(of: UInt32.self)` (same size, another type:
  open 7 or `nil`), `value(of: Int64.self)` and `value(of: Int8.self)` (another size: open
  `nil` or a value), `value(of: Float.self)`. For the structure of V2 with a Swift struct of
  two `Int32`. For `NSNumber(value: Int(5))`: `value(of: Int.self)`, `value(of: Double.self)`,
  `value(of: Int32.self)`. May end the process when the size differs; the same-size cases and
  the other-size cases are separate.
- V12. `copy()` of a value and of a number: whether the result is the same object (`===`,
  D15: immutable), and `isEqual(_:)` with the original.
- V13. `description` and `debugDescription` of a value created from an `Int32` 7 with `"i"`,
  and of the structure of V2. Record the strings (neither holds an address by construction;
  if a string turns out to hold one, the item is "Not probed").

- V14. `init(_:withObjCType:)` alone, on scalars (D17): a value created with it from an `Int32`
  -123456 with `"i"`, from an `Int64.min` with `"q"`, from a `Double` 1.5 with `"d"`, from a
  `UInt8` 200 with `"C"`; read back with `getValue(_:size:)` into a variable of the same type,
  and `String(cString: objCType)`. D17 expects what V1 finds for the other initializer.
- V15. `init(_:withObjCType:)` at the edges: the two structures of V2 (`"{P=ii}"`, and
  `"{Q=id}"` with its padding), read back field by field, with `objCType`; a one-byte value
  (an `Int8` -1 with `"c"`); and the copy of V3 (change the source variable after creating the
  value, then read).
- V16. `init(_:withObjCType:)` together with the other members: created from the address of a
  variable that holds a pointer `p`, with `"^v"`: whether `pointerValue` equals `p` and whether
  it is `isEqual(to:)` `NSValue(pointer: p)` (D20); created from an `NSRange` with the
  `objCType` pointer of a living range value: `rangeValue`, and `isEqual(to:)` the value of
  `init(range:)`; created from an `Int32` 7 with `"i"`: `value(of: Int32.self)`, `isEqual(to:)`
  and equality of `hash` with the value `init(bytes:objCType:)` makes of the same variable, and
  the questions of V10 against `NSNumber(value: Int32(7))`.
- V17. `getValue(_:)` alone, on scalars (D18): the four values of V1, each read with
  `getValue(_:)` into a variable of exactly the stored type; record the value read.
- V18. `getValue(_:)` at the edges: a one-byte value (a `UInt8` 200 with `"C"`, an `Int8` -1
  with `"c"`); the 16-byte structure `"{Q=id}"` of V2, all 16 bytes recorded after the buffer
  was pre-filled with 0xFF (open: whether the four padding bytes are copied from the source,
  left as they were, or zero; the source's padding is set to 0 by creating the structure in
  memory the probe zeroed first); a value from an `Int32` 0x01020304 with `"i"` read into an
  8-byte buffer pre-filled with 0xFF (D18 asks only that the buffer be large enough; open:
  whether the four bytes beyond the value stay 0xFF).
- V19. `getValue(_:)` on values the other initializers made: a range value `{4, 10}` read into
  an `NSRange`; a value of `init(pointer:)` read into a pointer variable (equality with the
  pointer, never the address); a value of `init(nonretainedObject:)` read into a pointer-sized
  variable, compared with `Unmanaged.passUnretained(object).toOpaque()`; a number created from
  `Double(2.5)` read into a `Double`; and, for each, whether `getValue(_:size:)` with the
  stored size gives the same bytes.

### P: pointers, objects, ranges

- P1. `init(pointer:)` with the address of memory the probe allocated and keeps alive:
  `pointerValue` equals that pointer (record the equality, never the address), and
  `String(cString: objCType)` (D20: `^v`).
- P2. `init(pointer: nil)`: `pointerValue` is `nil`; `objCType`; and `isEqual(to:)` between two
  such values.
- P3. Two values created from the same pointer: `isEqual(to:)`, `==`, equal hashes; two values
  from different pointers: not equal.
- P4. A pointer value against a raw value of the same bytes: `init(pointer: p)` against
  `init(bytes:objCType:)` given the address of a variable holding `p` and `"^v"` (D20 says they
  are equivalent): `isEqual(to:)`, and `pointerValue` of the second equals `p`.
- P5. `init(nonretainedObject:)` with an instance of a class the probe declares (a subclass of
  `NSObject`), kept alive by the probe: `nonretainedObjectValue` cast to that class is the
  same object (`===`); `String(cString: objCType)` (D21 gives the encoding of `void *`; open:
  `^v` or `@`).
- P6. `init(nonretainedObject: nil)`: whether `nonretainedObjectValue` is `nil`.
- P7. Two values from the same object, and from two objects: `isEqual(to:)`; and a value from
  an object against `init(pointer:)` with `Unmanaged.passUnretained(object).toOpaque()`
  (D20 and D21 give both the same encoding and the same bits): `isEqual(to:)`.
- P8. `init(range:)` and `rangeValue` (D22): `NSRange(location: 4, length: 10)` gives back
  location 4 and length 10. Boundaries: location 0 and length 0; location `NSNotFound` and
  length 0; location `Int.max` and length `Int.max`.
- P9. `String(cString: objCType)` of a range value. Open: `{_NSRange=QQ}` (the structure's tag
  and two `unsigned long long` codes, by D25), the same with `L` codes, or the tag without the
  underscore.
- P10. A range value as raw bytes: `getValue(_:size:)` with the size of `NSRange` gives the two
  words; a value created with `init(bytes:objCType:)` from an `NSRange` and the `objCType`
  pointer of a living range value is `isEqual(to:)` the one from `init(range:)` and gives the
  same `rangeValue` (D22, [Val]); `value(of: NSRange.self)` gives the range.
- P11. Equality of range values: equal ranges are equal with equal hashes; `{4, 10}` against
  `{4, 11}` is not; a range value against a pointer value is not.
- P12. `description` of the range value `{4, 10}`.

### X: together

- X1. A number as a format argument (`CVarArg`): `String(format: "%@", NSNumber(value:
  Int(42)))`, the same with `NSNumber(value: Double(0.1) + 0.2)` and with `NSNumber(value:
  true)`, against `stringValue` of each.
- X2. Sorting with `compare`: the array of numbers created from `Double(2.5)`, `Int(1)`,
  `true`, `UInt64(3)`, `Float(-1.5)`, `Int(0)`, sorted with `sorted { $0.compare($1) ==
  .orderedAscending }`; record the `stringValue` of each in order. `Int(1)` and `true` compare
  as equal (C6), and both print as `1`, so the golden shows the order of the other four inputs
  around that tie but not which of the two tied numbers comes first.
- X3. A number inside `AnyHashable` (D33): whether `AnyHashable(NSNumber(value: Int(1))) ==
  AnyHashable(Int(1))`, the same against `AnyHashable(Int64(1))`, `AnyHashable(Double(1.0))`,
  `AnyHashable(true)`, `AnyHashable(UInt8(1))`; for `NSNumber(value: true)` against
  `AnyHashable(true)` and `AnyHashable(Int(1))`; for `NSNumber(value: Double(1.5))` against
  `AnyHashable(Double(1.5))` and `AnyHashable(Float(1.5))`; and whether a `[AnyHashable:
  String]` dictionary filled under the key `Int(7)` answers for the key `NSNumber(value:
  Int(7))` and the reverse.
- X4. The accessors after a cast: `(Double(3.99) as NSNumber).intValue`, `(Int(300) as
  NSNumber).int8Value`, `(true as NSNumber).stringValue` with the operand a `Bool` variable,
  each against the same accessor of `NSNumber(value:)` (D27).
- X5. A number through `NSValue`'s interface: for `n = NSNumber(value: Int(5))` held in a
  constant of type `NSValue`, `String(cString: objCType)` against the number's own, and
  `isEqual(to:)` with a second number of the same value created as a `Double`
  (through the `NSValue` method, which D23 says compares type and contents, while D13 compares
  values).
- X6. Numbers of one value and different kinds as dictionary keys and in equality with the
  literal forms: `(5 as NSNumber) == NSNumber(value: Int(5))` with the literal form,
  `(5.0 as NSNumber) == (5 as NSNumber)`, `(true as NSNumber) == (1 as NSNumber)`.

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those above.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `NSNumber.init(value:)` (13) | D2, A2, T1 | A12 (extremes of each type), T2 | T3, C1 to C6, B1 |
| labelled initializers (13) | K3 (unavailable: they do not build, and nothing can call them) | none | none |
| literal initializers (3) | K4, T4 | T5 (`true` literal against the Boolean object) | X6 |
| integer accessors (10) | A1, A2 | A3, A4, A5, A7, A12 | B7, X4 |
| `boolValue` | D7, A1 | A5, A6, A7 | B7, C6 |
| `floatValue`, `doubleValue` | A1, A2 | A8, A9, A10, A12 | B7, C5 |
| `decimalValue` | A11 (integers) | A11 (floating, NaN, extremes) | A13 |
| `stringValue` | D11, S2 | S1, S3, S4, S5 | S6, S9, X1 |
| `description(withLocale:)` | S6 | S7 | S8, S9 |
| `NSNumber.compare(_:)` | C1, C2 | C3, C4, C7, C8 | C5, C6, X2 |
| `NSNumber.isEqual(to:)` | C9 over C2 | C9 over C3, C4, C8 | C10, C11, C12, C14 |
| `Int`, `Double`, `Bool` `init(truncating:)`, each of the three | B7, B12 | B13 | B14, X4 |
| `Int`, `Double`, `Bool` `init(exactly:)` | B6 | B6 (NaN, 2^53 + 1, `UInt64.max`) | B6 against `as?` |
| `Int`, `Double`, `Bool` `init(_:)`, each of the three | B8, B15 | B16 | B17 |
| casts with `as`, `as?`, `is` | B1, B2, B3, B4 | the failing inputs of B2 to B4, B11 | B5, B9, B10, X3 |
| `NSValue.init(bytes:objCType:)` | V1 | V2, V3 | V7, V10, P4, P10 |
| `NSValue.init(_:withObjCType:)` | V4, V14 | V15 | V16 |
| `getValue(_:)` | V5, V17 | V18 | V19 |
| `getValue(_:size:)` | V1 | V6 (the stored size into a larger buffer) | V9, P10 |
| `objCType` | V1, T1 | V2, P9 | T2, X5, P10 |
| `init(pointer:)`, `pointerValue` | P1 | P2 | P3, P4, P7 |
| `init(nonretainedObject:)`, `nonretainedObjectValue` | P5 | P6 | P7 |
| `init(range:)`, `rangeValue` | P8 | P8 (zero, `NSNotFound`, `Int.max`) | P10, P11 |
| `NSValue.isEqual(to:)` | V7 | V7 (tag, itself) | V8, V10, P3, P11, X5 |
| `value(of:)` | V11 (same type) | V11 (other size, other type) | V11 on a number, P10 |
| conformances of both classes | K9 | V12, C13 | C14, X1, V13, P12 |

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named (RULEBOOK
R62).

- N1. A forced cast that fails (`NSNumber(value: 1.5) as! Int`): D32 says the program stops.
  Nothing else can be recorded from it.
- N2. `pointerValue` and `nonretainedObjectValue` of a value that does not hold an item of
  pointer size (a range value, a value from an `Int32` with `"i"`), and of a number: D20 and
  D21 call the result undefined.
- N3. `rangeValue` of a value that was not created from a range (a number, a pointer value, a
  16-byte structure with another encoding): the pages do not say, and the first two would read
  more bytes than the value holds.
- N4. Whether `init(nonretainedObject:)` really does not retain: it would be seen by a `weak`
  reference to an object whose only other reference is dropped while the value lives. When the
  object is released depends on autorelease pools the probe does not control, so the answer is
  not stable; and `nonretainedObjectValue` must never be read after the object is gone.
- N5. `init(nonretainedObject:)` with a value that is not an object (an `Int` or a struct
  passed as `Any`): the value would be boxed in a temporary object that nothing keeps alive.
- N6. `init(bytes:objCType:)` and `init(_:withObjCType:)` with an encoding that is not one: an
  empty string, an unknown code, an unterminated structure, a C string (`*`), a bit field, a
  variable-length type. D16 and [Val] make a valid, constant-length encoding a precondition.
- N7. Whether the value copies the encoding string or keeps the caller's pointer: it would be
  seen by reading `objCType` after the memory of the string given has been overwritten, which
  reads freed or changed memory if the pointer was kept.
- N8. `getValue` into a buffer smaller than the value: D18 makes the size a precondition.
  (`getValue(_:size:)` with a size other than the stored size was probed and ended the process:
  see "Ended the process".)
- N9. `description(withLocale:)` with an object that holds no locale information (a string, a
  number, a dictionary): D11 names the parameter as locale information; inputs that would
  settle it are `"fr_FR" as NSString` and a `[String: Any]` dictionary with a decimal-separator
  key.
- N10. The initializers of `NSValue` called on `NSNumber` (`NSNumber(bytes:objCType:)`,
  `NSNumber(pointer:)`, `NSNumber(range:)`), and `NSValue()` and `NSNumber()`: the pages say
  nothing of them (see "Decisions taken from the pages"). Nashi's declarations do not let Swift
  source write them ("What Nashi declares"), which assumes the least; whether each builds on
  the Mac, and what it returns, would settle it.
- N15. What a labelled initializer of D3 returns (the withdrawn T3): no Swift source can call
  one (K3). Only Objective-C source could, through the selectors `initWithBool:` to
  `initWithDouble:`, which the 13 `init(value:)` already carry.
- N11. Identity of two numbers of one small integer value (`NSNumber(value: 1) ===
  NSNumber(value: 1)`), and of a number and its `copy()` beyond V12: no page promises either
  answer for integers, and the answer may depend on the value and the architecture. Inputs that
  would settle it: the identities for 0, 1, `Int.max`, and 1.5.
- N12. `stringValue` and `compare` under a current locale other than the oracle's
  (`en_US_POSIX`): D10 fixes the locale argument to `nil`, so the current locale should not
  matter; a probe cannot change the process's current locale.
- N13. Use of one number or value from several threads (`Sendable` of `NSNumber`): the
  conformance is a compile-time fact (K9).
- N14. The members and conformances listed under "Not in this area".

## Ended the process

Source: the oracle's first run of this area (cycle 44). Each public probe below ended the oracle
host's process during the call named; the probe was removed and the probes named beside the
case bound it (RULEBOOK R64).

- `getValue(_:size:)` on an `NSValue` created with `init(bytes:objCType:)` from an `Int64`
  0x0102030405060708 with `"q"` (8 bytes), called with size 4 into an 8-byte buffer (probe
  `v6_getValue_size_smaller`, removed) and with size 16 into a 16-byte buffer (probe
  `v6_getValue_size_larger`, removed). Precondition: the size passed equals the size of the type
  the value's encoding names; D18 calls `size` the number of bytes to copy and says nothing of
  another size, the two recorded cases (one smaller, one larger) both break it, and no golden of
  this area contradicts it, since every golden that calls `getValue(_:size:)` passes the stored
  size (V1 to V6, V9, P10; the two V6 probes that remain pass exactly the stored size).
  Bounded by `v6_getValue_size_equal_int64` (the same value and a 16-byte buffer, with size 8)
  and `v6_getValue_size_equal_int32` (a 4-byte value with size 4 into an 8-byte buffer), which
  also show what the buffer beyond `size` holds afterwards.

## Probes

553 probes: 435 public and 118 holdout (21.3%). Of the probes first written, those that call a
labelled initializer did not build in the oracle's first run (K3) and were removed: in the
public set the 13 `compile_init_<label>`, the 13 `t3_labelled_*`, and
`c1_compare_labelled_and_init_value`, and in the holdout the probes that called them. The two
`v6_` probes of "Ended the process" were replaced by two others.

- Compile probes (PROMPT.md §7.5 item 2; `api-docs` names each under `compileProbe`): one per
  entry of the area except the 13 labelled initializers (K3), 80 in all, named `compile_<member>`, `compile_nsvalue_<member>`,
  `compile_conforms_<protocol>`, `compile_nsvalue_conforms_<protocol>`, and
  `compile_<type>_init_<form>` for the initializers of `Int`, `Double`, and `Bool`. An
  initializer or method is bound to a constant of its function type, which picks the overload
  among the 13 `init(value:)`; a property is bound to a `KeyPath` of its type; a conformance is
  a generic function that requires the protocol; `value(of:)` is bound with `Int32` and also
  called with `NSRange` (K8).
- Behavior probes: each name starts with the item it answers (`k1_`, `t1_`, `a7_`, `s3_`,
  `c9_`, `b6_`, `v11_`, `p10_`, `x3_`, ...), and every item of "Unspecified" has at least one
  public probe with the inputs the item names (R59). Where an item names several inputs that
  are one behavior they share a probe, each under its own key; inputs that are separate cases
  (each `init(value:)` of T1, each double of S3) have a probe each. K3 is answered by the
  oracle's build diagnostics and T3 has no probe (see K3). Four items of K are answered by the
  probes of other items, whose build is the answer: K4 by the `t4_` probes, K5 by the `b1_` to `b5_` probes, K6 by
  the `compile_<type>_init_*` and the `b6_` to `b8_` probes, K9 by `compile_conforms_<protocol>`
  and `compile_nsvalue_conforms_<protocol>`.
- The items marked "may end the process" have their own probes: `v11_value_of_int64_from_int32`, `v11_value_of_int8_from_int32`,
  and `v11_value_of_number_int32`; each records `objCType` before the call. The two of V6 ended
  the process and were replaced (see "Ended the process").
- The items added by the revision that declared the area (A13, B12 to B17, V14 to V19) have 49
  public probes and 13 holdout probes. In the public set: A13 one probe per number it names
  (`a13_decimal_beside_string_<number>`, 8); each of B12 to B17 one probe per type
  (`b12_truncating_<type>_held`, `b13_truncating_<type>_edges`,
  `b14_truncating_<type>_with_other_ways`, `b15_unlabelled_init_<type>_held`,
  `b16_unlabelled_init_<type>_edges`, `b17_unlabelled_init_<type>_with_other_ways`, 18); V14
  and V17 one probe per scalar of V1 (`v14_withObjCType_round_trip_<scalar>`,
  `v17_getValue_round_trip_<scalar>`, 4 each); V15 the two structures, the one-byte value and
  the copy (4); V16 the pointer, the range and the `Int32` cases (3); V18 the two one-byte
  values, the padded structure and the `Int32` read into 8 bytes (4); V19 the range, the
  pointer, the object and the number (4). B14 and B17 split the interactions by the type of
  the initializer: the `Int` probe holds the cast of `i: Int` and the rebuilt numbers, and
  each probe holds the literal `5.5` and the number of its type whose conditional cast fails.
  Each B probe records, beside each value, whether it equals the accessor (B12, B13) or
  `init(truncating:)` (B15, B16) of the same number, `Double` results compared by
  `bitPattern`. The 13 holdout probes repeat A13, B12, B13, B15, B16, and V14 to V19 with
  other inputs, each beside a public probe of the same item (and, for B, of the same type)
  that observes the same behavior; B14 and B17 have none in the holdout.
- Means of observation as applied: every number passed to `init(value:)` has its Swift type
  written out (`Double(3.99)` for the `3.99` of A5), except in K1, which asks about untyped
  literals; V9 passes the `MemoryLayout` size of the Swift type of its input and always
  records the bytes; V7 makes the two encoding
  strings in different memory with `strdup`.
- The holdout repeats items with other inputs: other values of the integer and floating kinds,
  other locales, other pairs for the comparisons and equalities, other structures and scalars
  for the raw values, and other ranges and pointers. Each holdout probe was checked against
  the public probes of its item, and each behavior it observes is observed by a public probe
  of the same item with other inputs (R60). No compile probe is in the holdout.
