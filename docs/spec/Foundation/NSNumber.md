<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSNumber

Spec memo for the classes `NSValue` and `NSNumber` (the initializers and accessors of each numeric
type, `stringValue` and `description(withLocale:)`, `compare(_:)`, `isEqual(to:)`, equality and
`hash`, `objCType`, raw values, pointers, and ranges) and for the bridging between `NSNumber` and
`Int`, `Double`, and `Bool`: the casts with `as`, and the initializers `init(truncating:)`,
`init(exactly:)`, and `init(_:)` those three types take from an `NSNumber` (PROMPT.md §7.6 step 2).
Every statement under "Documented behavior" is an own-words summary of the cited source; nothing
is quoted. "Unspecified" marks what the sources do not say; each such item states the inputs that
make the open answers differ and the value that tells them apart, and, since the oracle ran, the
answer after "Answer" with the public probes whose goldens show it (`nashi-implementer.md` R63).
Where the simulator contradicts a documented statement the item says so, and the simulator decides
(PROMPT.md §3).

The area was first written as a baseline area (PROMPT.md §7.6; cycle 44): this memo,
the `api-docs` entries, the probes, and their goldens. It is now implemented under
`Sources/Foundation/Number/` and, as far as it is adapted from [Ovl],
`ThirdParty/swift-overlay/Sources/Foundation/NumberBridging.swift` for the Nashi target
and listed in `conformance/TARGET_AREAS.txt` (PROMPT.md §6.3). "What Nashi declares" describes the implementation; the labelled initializers are unavailable (K3).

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

| [CFN] | https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/CoreFoundation/CFNumber.c and `Sources/CoreFoundation/include/ForFoundationOnly.h` of the same repository (CoreFoundation's number as Apple publishes it; fetched 2026-12-02, and `CFNumber.c` again 2026-12-07 for A14) |
| [Sup] | https://developer.apple.com/documentation/foundation/nscoding, https://developer.apple.com/documentation/foundation/nssecurecoding, https://developer.apple.com/documentation/foundation/nslocale, https://developer.apple.com/documentation/foundation/nslocale/init(localeidentifier:) (declarations and availability only; fetched 2026-12-02) |

[CFN] is read for what no page says and no golden shows: which type a number is stored as, how a
floating-point value becomes an integer of 128 bits, and the hash. Where a golden contradicts it
(the comparison, C3, C7 and C8) the golden decides, and every use of it beyond the goldens is
named under "Not probed".

[SE170] and [Ovl] are Apple's official open-source repositories (PROMPT.md §2.1 item 4). [Ovl] is
the last published state of an overlay that has since left that repository: it says how the
bridging was written then, and the simulator's Foundation may have changed since. Every statement
taken from [Ovl] is therefore repeated under "Unspecified" as an item for the oracle, and where
the simulator disagrees the simulator decides (PROMPT.md §3).

## Scope

### The declarations

177 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSNumber"`: the 93 of the
two classes and the conversions, listed here; four names of other areas that the probes of this
one need (`NSCoding`, `NSSecureCoding`, `NSLocale`, `NSLocale.init(localeIdentifier:)`); and the
80 of the bridge, which have no documentation page and carry the URL of [Ovl] and no
availability, as the entries of the bridge of `String` and `Array` do (the conformance to
`_ObjectiveCBridgeable` of each of the thirteen numeric types with its alias and four
requirements, and the conformance of `NSNumber` to `_HasCustomAnyHashableRepresentation` with
its one requirement). See "What Nashi declares".

- `NSValue`, kind `class` [V]; 14 members (including the first-app follow-up): `init(bytes:objCType:)`, `init(_:withObjCType:)`,
  `getValue(_:)`, `getValue(_:size:)`, `objCType`, `init(pointer:)`, `init(nonretainedObject:)`,
  `pointerValue`, `nonretainedObjectValue`, `init(range:)`, `rangeValue`, `cgRectValue`, `isEqual(to:)`,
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

`Sources/Foundation/Number/NSValue.swift` and `NSNumber.swift` hold the two classes as Swift
classes under their Objective-C names, `open` with `open` members as an imported Objective-C
class is; the nine initializers of `Int`, `Double`, and `Bool` are in extensions in
`NumberBridging.swift` ("The bridge"). The
conformances `CVarArg`, `CustomStringConvertible`, `CustomDebugStringConvertible`, `Equatable`,
`Hashable`, and `NSObjectProtocol` come by inheritance from `NSObject`; `NSCopying`, `NSCoding`
and `NSSecureCoding` are stated on `NSValue`, `Sendable` (unchecked) and the three literal
protocols on `NSNumber`.

- **Storage.** A value holds a copy of the bytes of its item and a copy of the encoding
  (`TypeEncoding.swift` gives the size of the type an encoding names, by the codes of [Enc] for
  a 64-bit program). A number is a value whose item is one of seven C types, as T1 and T2 found
  them: `c` for `Bool` and `Int8`, `s` for `UInt8` and `Int16`, `i` for `UInt16` and `Int32`,
  `q` for `UInt32`, `Int`, `Int64`, and for `UInt` and `UInt64` up to `Int64.max`, `Q` for an
  unsigned value above that, `f`, and `d`. The encoding of a number is a string of the program
  and outlives the number, since the `t2_` probes read it after the number is gone.
- **Selectors.** The Objective-C side of [N] and [V] gives the name of each member there:

  | Swift | Objective-C | Carried |
  |---|---|---|
  | `NSValue.init(bytes:objCType:)` | `initWithBytes:objCType:` | yes |
  | `NSValue.init(_:withObjCType:)` | `value:withObjCType:` (class method) | no (an initializer cannot carry it) |
  | `init(pointer:)`, `init(nonretainedObject:)`, `init(range:)` | `valueWithPointer:`, `valueWithNonretainedObject:`, `valueWithRange:` (class methods) | no (the same) |
  | `getValue(_:)`, `getValue(_:size:)` | `getValue:`, `getValue:size:` | yes |
  | `objCType`, `pointerValue`, `nonretainedObjectValue`, `rangeValue` | the same names | yes |
  | `cgRectValue` | `CGRectValue` | yes |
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
  | `compare(_:)` | `compare:` | yes (see [NSDictionary](NSDictionary.md), S4, and NSArray probes `s11_selector_number` and `s14_sort_selector_number`) |
  | `NSNumber.isEqual(to:)` | `isEqualToNumber:` | yes |
  | `copy(with:)`, `isEqual(_:)`, `hash`, `description` | `copyWithZone:`, `isEqual:`, `hash`, `description` | yes |

  The Swift name `intValue` is the Objective-C `integerValue`, and the Objective-C `intValue`
  is the Swift `int32Value`. The literal initializers are `@nonobjc`, as [Nlit] declares them.
  The test program `Sources/Foundation/Number/Tests/Programs/Numbers` sends each selector from
  Objective-C.
- **Initializers.** `NSValue.init(bytes:objCType:)` is the designated initializer ([Vraw]); the
  other four of `NSValue` are class methods of Objective-C that Swift shows as initializers,
  which a Swift class can only write as convenience initializers. Twelve of the 13
  `init(value:)` are designated, as [Ninit] shows them without `convenience`. The one that
  takes a `Bool` is a convenience initializer: it answers with one of two numbers that exist
  once (T5), which a designated initializer of a Swift class cannot do. The three literal
  initializers are `required convenience`, as [Nlit] shows them. Because both classes state
  designated initializers of their own, Swift source cannot write `NSValue()`, `NSNumber()`, or
  an initializer of `NSValue` on `NSNumber` (`NSNumber(range:)`); whether iOS accepts those is
  N10.
- **`CChar`.** [Ninit] and [Nacc] spell the type of `init(value:)` for `signed char` and of
  `int8Value` as `CChar`. On iOS that alias names `Int8`; the declarations say `Int8`, so that
  the overload set is the same wherever `CChar` names another type. The `api-docs` entries keep
  the page's spelling.
- **Discardable results.** `isEqual(to:)` of both classes, `compare(_:)`, and
  `description(withLocale:)` are `@discardableResult`: the compiler lets the result of a method
  it imports from Objective-C go unused, and a Swift declaration needs the attribute to behave
  the same. `value(of:)` has no Objective-C side and does not carry it.
- **Members of the root class.** Both classes override `isEqual(_:)` and `hash`; `copy(with:)`
  answers with the receiver (V12). `description` is added in `NumberSupport.m`, because the
  root class's `description` in Swift sends the Objective-C message and cannot be overridden
  from Swift; `debugDescription` of the root class sends `description`.
- **Preconditions.** Four calls end the process with a message that names the member:
  `getValue(_:size:)` with a size that is not the stored size ("Ended the process"); an
  initializer given an encoding that names no type of constant length (N6); `pointerValue` and
  `nonretainedObjectValue` of a value whose item has not the size of a pointer (N2);
  `rangeValue` of a value whose item has not the size of a range (N3).
- **The bridge.** `ThirdParty/swift-overlay/Sources/Foundation/NumberBridging.swift`
  holds the conformances to
  `_ObjectiveCBridgeable` of `Int8` to `UInt64`, `Int`, `UInt`, `Float`, `Double`, and `Bool`,
  and the conformance of `NSNumber` to `_HasCustomAnyHashableRepresentation` (D33). Neither
  protocol has a documentation page (their members are entries of `api-docs` with the URL of
  [Ovl], since a public declaration needs one); both are known from [Ovl] and [SE170] and
  needed by the casts of K5, B9, B10, and X3 (PROMPT.md §2.3a). The probes cast `Int8`, `UInt64`,
  and `Float` as well as the three types of this area, and [Ovl] bridges all thirteen alike.
  Their public `init(truncating:)`, `init(exactly:)`, and `init(_:)` are declared for `Int`,
  `Double`, and `Bool` only, the entries of this area.
- **Names of other areas the probes need.** Each is declared here because a public probe of
  this area does not build without it, with an entry in `api-docs` ([Sup]):
  - `NSCoding` and `NSSecureCoding` (`NSCoding.swift`): the two protocols as names, without
    their requirements, which name the coder class; `"membersTranscribed": false`. Both are
    Objective-C protocols, as the documentation pages of the two show: only a class conforms,
    a value of the protocol type is an object, and `conforms(to:)` answers for them. The
    conformances of both classes are stated against them (`compile_conforms_nscoding`,
    `compile_conforms_nssecurecoding`, and the two of `NSValue`). `Foundation/NSCoding` adds
    the requirements and, with them, `init(coder:)` and `encode(with:)` of both classes.
  - `NSLocale` and `NSLocale.init(localeIdentifier:)` (`NSLocale.swift`): an object that
    `description(withLocale:)` reads as the locale of that identifier (K10, S8). Its other
    members are not declared.
  - `NSNotFound` (`Bridge/include/Foundation/NSRange.h`), an entry of `Foundation/NSString`:
    the largest `NSInteger` (`p8_range_round_trip_not_found`).

Not declared, though `api-docs` records them:

- The 13 labelled initializers: the compiler of the oracle refuses each (K3), so Nashi has no
  declaration and source that calls one does not build here either.
- `Sendable` needs no statement beyond the class's; `SendableMetatype` holds for every class
  that is not isolated and has no declaration of its own.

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
  (K3). Where the two disagree the compiler decides what source can use (PROMPT.md §7.5): the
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
  SceneKit, and GameController values (`init(CGPoint:)`, `uiEdgeInsetsValue`,
  `caTransform3DValue`, and the rest). Each needs the structure of its own framework and belongs
  to that framework's milestone. The first-app follow-up brings `cgRectValue` into this area.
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
  and `Bool`, has no documentation page and gets no entry (`nashi-spec-author.md` R6); probes reach
  it only through `as`, `as?`, and `is`. The conformances are implemented from [Ovl]
  (PROMPT.md §2.3a; "What Nashi declares").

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
  converted to floating point [Ncmp]. [CR] names the three cases. The simulator contradicts
  the rules of C for a signed integer against an unsigned one: they are compared by value (C4).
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
  them. Never hand an `NSNumber` or an `NSValue` to the recorder (`nashi-probe-author.md` R58).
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
  `nashi-probe-author.md` R64 if it does end the process.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `NSNumber(value: 5)`, `NSNumber(value: 5.5)`, and `NSNumber(value: true)`, with
  untyped literals, build without ambiguity among the 13 overloads; which overload each takes is
  shown by `objCType` and `stringValue` being equal to those of `NSNumber(value: Int(5))`,
  `NSNumber(value: Double(5.5))`, `NSNumber(value: Bool(true))`. The build decides; `api-docs`
  is corrected from a diagnostic (R28).
  Answer (`k1_literal_overload_*`): each builds and takes the overload of `Int`, `Double`, and
  `Bool`.
- K2. Whether each of the 13 `init(value:)` builds with an argument of exactly its type,
  `Int8(1)` for the `CChar` one, and whether `type(of: n.int8Value) == Int8.self`.
  Answer (`k2_*`, `compile_init_value_*`): each builds, and `CChar` is `Int8`.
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
  Answer (`t4_literal_*`): all six forms build.
- K5. Whether, for `i: Int`, `d: Double`, `b: Bool`, and `n: NSNumber`, each of `i as NSNumber`,
  `d as NSNumber`, `b as NSNumber`, `n as? Int`, `n as? Double`, `n as? Bool`, `n is Int`,
  `n is Double`, `n is Bool` builds.
  Answer (`b1_*` to `b5_*`): every form builds.
- K6. Whether `Int(truncating: n)`, `Int(exactly: n)`, and the same for `Double` and `Bool`
  build, `init(exactly:)` giving an optional; whether `Int(n)`, `Double(n)`, `Bool(n)` build
  (with a deprecation warning) and give a non-optional.
  Answer (`compile_<type>_init_*`, `b6_*` to `b8_*`): all build, `init(exactly:)` as an optional
  and the other two not.
- K7. Whether `n.isEqual(to: m)` with `m: NSNumber` and `n.isEqual(to: v)` with `v: NSValue`
  both build on a receiver of type `NSNumber` (the two methods differ only in the parameter
  type), and `v.isEqual(to: n)` on a receiver of type `NSValue`.
  Answer (`k7_isEqual_to_both_overloads*`): all three build; the one that takes a number compares
  values, and the one that takes a value compares the type and the bytes, on a receiver of either
  class.
- K8. Whether `v.value(of: NSRange.self)` builds and has the type `NSRange?`, and likewise
  `v.value(of: Int32.self)` the type `Int32?`.
  Answer (`k8_value_of_result_types`): both build with those types.
- K9. Whether a constant of type `NSNumber` can be passed to a generic function that requires
  `T: Sendable`, and both classes to ones that require `Hashable`, `CVarArg`,
  `CustomStringConvertible`, `CustomDebugStringConvertible`, `NSCopying`; `NSNumber` to ones
  that require each of the three literal protocols.
  Answer (`compile_conforms_*`, `compile_nsvalue_conforms_*`): every one builds.
- K10. Whether `n.compare(m)` has the type `ComparisonResult` and `n.description(withLocale:)`
  accepts `nil`, a `Locale`, and an `NSLocale`.
  Answer (`k10_compare_type_and_locale_kinds`): all build.

### T: the type a number reports

- T1. `objCType` of a number from each of the 13 `init(value:)`, with the value 1 (`true` for
  `Bool`). Open for each: the code of the C type of D2 as [Enc] gives it (`c` for `BOOL` and for
  `CChar`, `C`, `s`, `S`, `i`, `I`, `q` for `Int` and `Int64`, `Q` for `UInt` and `UInt64`,
  `f`, `d`), a wider code (D5 says the type need not be kept), `l` or `L` for `Int` and `UInt`,
  or `B` for `Bool`. Record the 13 strings.
  Answer (`t1_objCType_init_value_*`): `c` for `Bool` and `Int8`, `s` for `UInt8` and `Int16`,
  `i` for `UInt16` and `Int32`, `q` for `UInt32`, `Int`, `UInt`, `Int64`, and `UInt64`, `f`, `d`.
  An unsigned type is held as the next wider signed one, as [CFN] creates a number; none of `C`,
  `S`, `I`, `B`, `l`, `L` appears.
- T2. Whether the value changes the code: `objCType` of `NSNumber(value: Int64(1))`, of
  `NSNumber(value: Int64.max)`, of `NSNumber(value: UInt64(1))`, of
  `NSNumber(value: UInt64.max)` (a value above `Int64.max`), of `NSNumber(value: UInt32.max)`,
  of `NSNumber(value: Double(1))`, and of `NSNumber(value: Float(1.5))`. Open: one code per
  initializer, or a code chosen by the magnitude of the value.
  Answer (`t2_objCType_magnitude_*`): one code per initializer, except that `UInt64.max` is `Q`
  where `UInt64(1)` is `q`. At which value the code changes is N16.
- T3. Withdrawn: it asked whether a labelled initializer of D3 gives the same number as the
  `init(value:)` of its type. By K3 no labelled initializer builds, so nothing is open; the
  number is kept so that the items after it keep theirs.
- T4. `objCType` and `stringValue` of the three literal forms of K4 against `NSNumber(value:)`
  of `Int`, `Double`, and `Bool` (D4 says they are the same).
  Answer (`t4_literal_*`): the same type, string, and value in all three.
- T5. Whether two numbers created from the same `Bool` are one object
  (`NSNumber(value: true) === NSNumber(value: true)`, and the same for `false`), and whether a
  `Bool` number is the same object as `true as NSNumber` and as the literal `true` assigned to
  an `NSNumber`. [N] says Boolean values correspond to `CFBoolean`, and D30 and D33 speak of
  "the" Boolean-true object. Record the four identities.
  Answer (`t5_*`): all four are the same object.
- T6. Whether a number created from a `Bool` stays distinguishable from the integer 1: for
  `NSNumber(value: true)` and `NSNumber(value: Int(1))` record `objCType`, `stringValue`, `==`
  between them, and `===` between them.
  Answer (`t6_*`): `c` against `q`, the same string, equal, and not the same object.

### A: accessors

For every item, record each named accessor of the one number; values per "Means of observation".

- A1. The rows of D8, each as its own inputs: `Bool` `false` and `true`; `Int` 0, 1, -1;
  `UInt` 0 and 1; `Double` 0.0, 1.0, -1.0; for each, `boolValue`, `intValue`, `uintValue`,
  `floatValue`. For -1 and -1.0 the table calls `uintValue` invalid: open are `UInt.max` (the
  conversion of C for the integer), 0, and any other value.
  Answer (`a1_table_*`): the rows as D8 gives them; `uintValue` of -1 and of -1.0 is `UInt.max`.
- A2. All 14 accessors of one small value that every type holds: `NSNumber(value: Int(42))`,
  and the same of `NSNumber(value: Double(42))` and `NSNumber(value: true)`.
  Answer (`a2_all_accessors_*`): every accessor gives the value (42, or 1 for `true`).
- A3. Integers too wide for the type asked: `NSNumber(value: Int(300))` read with `int8Value`
  and `uint8Value` (open: the low byte, 44, as C truncates; a clamp to 127 and 255; 0);
  `NSNumber(value: Int(70000))` with `int16Value` and `uint16Value` (the low 16 bits are 4464);
  `NSNumber(value: Int64(5_000_000_000))` with `int32Value` and `uint32Value` (the low 32 bits
  are 705032704); `NSNumber(value: Int(-1))` with `uint8Value`, `uint16Value`, `uint32Value`,
  `uint64Value`.
  Answer (`a3_narrow_*`): the low bits, as C truncates: 44, 4464, 705032704, and the maximum of
  each unsigned type for -1.
- A4. Unsigned values above the signed maximum: `NSNumber(value: UInt64.max)` with `int64Value`
  and `intValue` (open: -1, `Int64.max`), `uint64Value`, `doubleValue`, `floatValue`,
  `boolValue`; `NSNumber(value: UInt8(200))` with `int8Value` (open: -56, 127) and `intValue`
  (200 if the type is kept).
  Answer (`a4_*`): -1 for both signed accessors of `UInt64.max`, the value itself unsigned, 2^64
  as `double` and as `float`, `true`; -56 and 200 for `UInt8(200)`.
- A5. Fractions read as integers: `NSNumber(value: 3.99)` and `NSNumber(value: -3.99)` with
  `intValue`, `int8Value`, `uintValue` (open for the first two: 3 and -3 as C truncates toward
  zero, or 4 and -4 by rounding); `NSNumber(value: 0.5)` with `boolValue` and `intValue` (D7
  makes `boolValue` `true` since the value is not 0; a conversion to an integer first would give
  `false`); `NSNumber(value: -0.0)` with `boolValue`.
  Answer (`a5_*`): cut toward zero, 3 and -3, for `intValue` and `int8Value`; `uintValue` is 3
  and, for -3.99, `UInt.max` (not 2^64 - 3: [CFN] makes the low word of a negative fraction from
  a `double` that has rounded to 2^64). `boolValue` of 0.5 is `true` beside `intValue` 0, and of
  -0.0 `false`.
- A6. Whether `boolValue` looks at the whole value: `NSNumber(value: Int(256))`,
  `NSNumber(value: Int64(1) << 32)`, `NSNumber(value: Int(-1))`, `NSNumber(value: UInt64.max)`,
  each with `boolValue` (D7: all `true`; a truncation to a byte or to 32 bits first would give
  `false` for the first two).
  Answer (`a6_*`): all `true`.
- A7. Floating values no integer holds: `NSNumber(value: 1e30)`, `NSNumber(value: -1e30)`,
  `NSNumber(value: Double.infinity)`, `NSNumber(value: -Double.infinity)`,
  `NSNumber(value: Double.nan)`, each with `intValue`, `int64Value`, `uint64Value`,
  `int32Value`, `int8Value`, `boolValue`. D6 calls the result erroneous; open are 0, the
  minimum or the maximum of the type, and other values. Record as strings. `boolValue` of a NaN
  is `true` by D7 as written.
  Answer (`a7_nonintegral_double_*`): `intValue` and `int64Value` are the nearest end of the type
  (`Int64.max`, `Int64.min`) and 0 for a NaN; `int32Value` and `int8Value` are the low bits of
  that 64-bit result (-1, 0, 0); `uint64Value` is the low 64 bits of the value as the integer of
  128 bits [CFN] makes of it (5076964154930102272 for 1e30, 13369779918779449344 for -1e30,
  `UInt64.max` for infinity, 0 for minus infinity and for a NaN); `boolValue` is `true` for all
  five.
- A8. `floatValue` of doubles: `NSNumber(value: 0.1)` (precision loss, D6), `NSNumber(value:
  1e300)` (open: infinity, the largest finite `Float`), `NSNumber(value: 1e-300)` (open: 0, the
  least positive `Float`), `NSNumber(value: Double.nan)` (`isNaN`).
  Answer (`a8_floatValue_double_*`): the nearest `Float`; infinity for 1e300; 0 for 1e-300; a
  NaN.
- A9. `doubleValue` of a `Float` number: `NSNumber(value: Float(0.1))`. Open: the widened
  `Float` (0.10000000149011612) or 0.1. Record `String(n.doubleValue)`.
  Answer (`a9_doubleValue_float_0_1`): the widened `Float`.
- A10. `doubleValue` and `floatValue` of integers they cannot hold exactly:
  `NSNumber(value: Int64(9_007_199_254_740_993))` (2^53 + 1) with `doubleValue`,
  `NSNumber(value: Int64.max)` and `NSNumber(value: Int64.min)` with `doubleValue`,
  `NSNumber(value: Int32(16_777_217))` with `floatValue`. Open: round to nearest even, as C
  does, or another rounding. Record as strings.
  Answer (`a10_*`): round to nearest even in each.
- A11. `decimalValue`: its `description` for `NSNumber(value: Int(42))`, `NSNumber(value:
  Int(-7))`, `NSNumber(value: true)`, `NSNumber(value: UInt64.max)`, `NSNumber(value:
  Int64.min)`, `NSNumber(value: Double(0.1))`, `NSNumber(value: Float(0.1))`, `NSNumber(value:
  Double(1e20))`, `NSNumber(value: Double(1.0) / 3.0)`. D9 leaves the floating ones open: the
  short decimal (`0.1`), the exact binary expansion, or a value cut at some number of digits.
  For `NSNumber(value: Double.nan)` and `NSNumber(value: Double.infinity)` record `isNaN` and
  `description`.
  Answer (`a11_decimalValue_*`): an integer exactly; a floating-point value as the decimal number
  its `stringValue` names (`0.1` for the `double` and for the `float`, `100000000000000000000`,
  `0.3333333333333333`); a NaN and infinity are both the NaN of `Decimal`.
- A12. The extremes of each integer type read back with the accessor of the same type:
  `Int8.min`, `Int8.max`, `UInt8.max`, `Int16.min`, `Int16.max`, `UInt16.max`, `Int32.min`,
  `Int32.max`, `UInt32.max`, `Int.min`, `Int.max`, `UInt.max`, `Int64.min`, `Int64.max`,
  `UInt64.max` (D2 says the number contains the value; record as strings), and
  `Float.greatestFiniteMagnitude` with `floatValue`, `Double.greatestFiniteMagnitude` and
  `Double.leastNonzeroMagnitude` with `doubleValue` (record the `bitPattern`).
  Answer (`a12_extremes_*`): every extreme reads back unchanged.

- A13. `decimalValue` beside `stringValue` of the same number: for each of `NSNumber(value:
  Int(42))`, `NSNumber(value: Int(-7))`, `NSNumber(value: UInt64.max)`, `NSNumber(value:
  true)`, `NSNumber(value: Double(0.5))`, `NSNumber(value: Double(0.1))`, `NSNumber(value:
  Double(1e20))`, and `NSNumber(value: Float(0.1))`, record `decimalValue.description`,
  `stringValue`, and whether the two strings are equal. Open: equal for every integer and for
  0.5 and different where S3, S5, and A11 leave the digits open (0.1 as a `double` and as a
  `float`, 1e20, where the two may differ in digits or in the exponent form); `true` gives 1
  from one and may give a word from the other (S1). Each number is a case of its own.
  Answer (`a13_decimal_beside_string_*`): the two strings are equal for every number but 1e20,
  where `stringValue` is `1e+20`; `true` gives `1` from both.

- A14. `uint64Value` and `uintValue` of a negative floating-point number that has no fraction
  and that `Int64` holds, other than -1.0 (A1). No page says what an unsigned accessor gives
  for it: D6 calls it erroneous and D8 invalid. Three answers are open, and A1 does not part
  the first two, since both give `UInt.max` for -1.0:
  (a) the bits of the integer the value is, 2^64 minus the magnitude, as A3 shows for the
  integer -1 read unsigned;
  (b) what the arithmetic [CFN] publishes leaves: the value becomes an integer of 128 bits
  whose high word is the floor of the value over 2^64 (here -1) and whose low word is the
  `double` "value plus 2^64" converted to an unsigned integer. That sum is rounded to a
  `double` first, and next to 2^64 a `double` is a multiple of 2048 (ties to the even one): a
  magnitude up to 1024 rounds to 2^64 itself, which the unsigned type does not hold and which
  A5 shows as `UInt.max`; any larger magnitude, up to 2^63, gives a multiple of 2048, since
  the sum then lies in [2^63, 2^64), where every `double` is a multiple of 2048 whatever the
  spacing of the value itself. So (a) and (b) part for every magnitude in the domain that is no
  multiple of 2048, from 2^53 to 2^63 as below it;
  (c) anything else (0, a clamp, the bits of the `double`).
  Record `uint64Value`, `uintValue`, and beside them `int64Value` and `stringValue`, each as a
  string, one number per probe. The inputs and what (a) and (b) give for each:

  | Input | (a) | (b) |
  |---|---|---|
  | `NSNumber(value: Double(-2.0))` | 18446744073709551614 | 18446744073709551615 |
  | `NSNumber(value: Double(-5.0))` | 18446744073709551611 | 18446744073709551615 |
  | `NSNumber(value: Float(-1000))` | 18446744073709550616 | 18446744073709551615 |
  | `NSNumber(value: Double(-1024.0))` | 18446744073709550592 | 18446744073709551615 |
  | `NSNumber(value: Double(-1025.0))` | 18446744073709550591 | 18446744073709549568 |
  | `NSNumber(value: Double(-3072.0))` | 18446744073709548544 | 18446744073709547520 |
  | `NSNumber(value: Double(-9007199254740991.0))` | 18437736874454810625 | 18437736874454810624 |
  | `NSNumber(value: Double(-9007199254740994.0))` | 18437736874454810622 | 18437736874454810624 |
  | `NSNumber(value: Double(-4611686018427388928.0))` | 13835058055282162688 | 13835058055282163712 |
  | `NSNumber(value: Double(-2048.0))` | 18446744073709549568 | 18446744073709549568 |
  | `NSNumber(value: Float(-65536))` | 18446744073709486080 | 18446744073709486080 |
  | `NSNumber(value: -Double(sign: .plus, exponent: 63, significand: 1))` | 9223372036854775808 | 9223372036854775808 |

  The first nine rows part (a) from (b); -1024.0, -1025.0, and -3072.0 also show where and
  how (b) rounds (a tie at 1024 and at 3072, the first value past the tie at 1025). The eighth
  and ninth rows, -(2^53+2) and -(2^62+1024), lie between 2^53 and 2^63, where the `double`
  spacing of the value is 2 and 1024 but (b) still rounds to a multiple of 2048; they show
  which answer holds over the top of the domain (R68), where the spacing of the value alone
  does not part (a) from (b). The last
  three rows are controls where (a) and (b) agree and only (c) differs; the last is -2^63, the
  least value `Int64` holds. A `Float` number is expected to answer as the `double` of the
  same value does; the two `Float` rows show whether it does. Whether `uintValue` equals
  `uint64Value` for each is part of the answer. `int64Value` is expected to be the value
  itself (A5, A7) and `stringValue` its decimal form (S3); they are recorded so that the
  number read is known to be the number written.
  Answer (`a14_unsigned_of_negative_*`, oracle run of 2026-12-07): (a) for every row that run
  held, the
  `Float` rows as the `double` of the same value: `uint64Value` is 2^64 minus the magnitude
  (18446744073709551614 for -2.0, 18446744073709550591 for -1025.0, 18446744073709548544 for
  -3072.0, 18437736874454810625 for -9007199254740991.0, 9223372036854775808 for -2^63), and
  `uintValue` equals `uint64Value` in each. `int64Value` is the value itself, and
  `stringValue` its decimal form (`-9.223372036854776e+18` for -2^63, as S3 has it). The
  simulator contradicts the arithmetic [CFN] publishes, answer (b), for the seven rows where
  (a) and (b) differ: no row shows the rounding of "value plus 2^64" to a multiple of 2048.
  The rows -(2^53+2) and -(2^62+1024), added after that run (review of 2026-12-07), were
  answered by the oracle run of 2026-12-07 that followed, and they part: -(2^53+2) gives (a),
  `uint64Value` 18437736874454810622 (`a14_unsigned_of_negative_minus_two_pow53_plus_2`), but
  -(2^62+1024) gives (b), `uint64Value` 13835058055282163712, which is 2^64 - 2^62 and not
  the 13835058055282162688 of (a) (`a14_unsigned_of_negative_minus_two_pow62_plus_1024`);
  `uintValue` equals `uint64Value` in both, `int64Value` is the value itself in both, and
  `stringValue` is `-9007199254740994` and `-4.611686018427389e+18`. So answer (a) holds up
  to a magnitude of at least 2^53+2, and the arithmetic [CFN] publishes, answer (b), holds at
  2^62+1024. The binade probes that followed (oracle run of 2026-12-08), one magnitude per
  binade from 2^54 to 2^61, place the change at 2^55: -(2^54+4) gives (a), `uint64Value`
  18428729675200069628 (`a14_unsigned_of_negative_minus_two_pow54_plus_4`), and each of
  -(2^55+8), -(2^56+16), -(2^57+32), -(2^58+64), -(2^59+128), -(2^60+256), and -(2^61+512)
  gives (b), 2^64 minus the power of two (18410715276690587648 for -(2^55+8),
  `a14_unsigned_of_negative_minus_two_pow55_plus_8`, to 16140901064495857664 for
  -(2^61+512), `a14_unsigned_of_negative_minus_two_pow61_plus_512`); `uintValue` equals
  `uint64Value` in each. Two probes inside the binade of 2^54 that followed (oracle run of
  2026-12-08) give (a) there as well: -(2^54+2^53+4) gives `uint64Value`
  18419722475945328636 (`a14_unsigned_of_negative_minus_two_pow54_plus_two_pow53_plus_4`),
  and -(2^55-4), the greatest magnitude below 2^55 that is no multiple of 2048, gives
  18410715276690587652 (`a14_unsigned_of_negative_minus_two_pow55_minus_4`), each 2^64 minus
  the magnitude; `uintValue` equals `uint64Value`, `int64Value` is the value itself, and
  `stringValue` is `-2.702159776422298e+16` and `-3.602879701896396e+16`. Below 2^55 a
  `double` is a multiple of 4 and from 2^55 on of 8, and (a) and (b) agree at 2^55 itself, so
  -(2^55-4) and -(2^55+8) are the neighbours of the change on either side where (a) and (b)
  part: the change lies at 2^55. Nashi gives (a) below a magnitude of 2^55 and (b) from 2^55
  on.
  Review of 2026-12-08 (R68, R60): all binade probes above sit at most 1024 above the power
  of two, so "value plus 2^64" there always rounds up to 2^64 minus the power of two and the
  public set cannot tell round-to-nearest-even of the sum from a ceiling or from clearing
  everything below the leading power of two. Six public probes now cover the rounding down
  and the ties in the answer-(b) regime, `a14_unsigned_of_negative_minus_<m>` with `<m>`:
  `two_pow56_plus_1040` (remainder past 1024, rounds down by one multiple of 2048),
  `two_pow56_plus_4096_plus_16` (offset above 2048 in a low binade),
  `two_pow60_plus_two_pow59_plus_256` (a magnitude with two bits set), `two_pow61_plus_3584`
  (remainder 1536, rounds down), `two_pow62_plus_5120` (a tie, even neighbour above), and
  `two_pow62_plus_7168` (a tie, even neighbour below). Under (b) with ties to even they give
  2^64 - 2^56 - 2048, 2^64 - 2^56 - 4096, 2^64 - 2^60 - 2^59, 2^64 - 2^61 - 4096, 2^64 - 2^62
  - 4096, and 2^64 - 2^62 - 8192. Answer (oracle run of 2026-12-08): each gives exactly that,
  `uint64Value` 18374686479671621632 (`a14_unsigned_of_negative_minus_two_pow56_plus_1040`),
  18374686479671619584 (`..._two_pow56_plus_4096_plus_16`), 16717361816799281152
  (`..._two_pow60_plus_two_pow59_plus_256`), 16140901064495853568
  (`..._two_pow61_plus_3584`), 13835058055282159616 (`..._two_pow62_plus_5120`), and
  13835058055282155520 (`..._two_pow62_plus_7168`); `uintValue` equals `uint64Value` and
  `int64Value` is the value itself in each. So from 2^55 on the sum "value plus 2^64" is
  rounded to the nearest `double`, ties to the even one, and neither a ceiling nor a clearing
  of the low bits holds. The holdout twins
  (`..._two_pow61_plus_1536`, `..._two_pow62_plus_3072`, and the others) now each have a
  public probe of the same regime with other inputs. Each records the same four values.

### S: strings

"By the table" means: the result of the C format D11 names for the type of D2, applied to the
value. These expectations are derived from the format, not stated on the page.

- S1. `stringValue` of `NSNumber(value: true)` and of `NSNumber(value: false)`. D11 has no row
  for `BOOL`. Open: the digits 1 and 0 (the `char` row), the words `true` and `false`, or `YES`
  and `NO`.
  Answer (`s1_stringValue_bool_*`): the digits 1 and 0.
- S2. `stringValue` of the integer kinds: `NSNumber(value: Int8(65))` (open: the digits 6 and 5
  by the `%i` of the table, or the letter with that code), `NSNumber(value: Int8(-5))`,
  `NSNumber(value: UInt8(200))`, `NSNumber(value: Int16.min)`, `NSNumber(value: UInt16.max)`,
  `NSNumber(value: Int32.min)`, `NSNumber(value: UInt32.max)`, `NSNumber(value: Int(0))`,
  `NSNumber(value: Int.min)`, `NSNumber(value: Int64.max)`, `NSNumber(value: UInt64.max)`
  (open for the last: 18446744073709551615 by `%llu`, or -1 if the value is read as signed).
  Answer (`s2_stringValue_*`): the decimal digits of the value in every case (65,
  18446744073709551615).
- S3. `stringValue` of doubles, where `%0.16g` and the shortest string that reads back as the
  same value differ, or where the form changes: `0.1 + 0.2` (by the table 0.3; shortest
  0.30000000000000004), `Double(1) / 3` (16 threes by the table), `Double(2) / 3`, `Double.pi`,
  `1.0` (by the table without a fraction part), `100.0`, `-0.0` (by the table with a minus
  sign), `0.0001` and `0.00001` (by the table the second in exponent form with a two-digit
  exponent), `1e15` and `1e16` (by the table the second in exponent form), `1e21`,
  `123456789.125`, `Double.greatestFiniteMagnitude`, `Double.leastNonzeroMagnitude`,
  `5e-324`.
  Answer (`s3_stringValue_double_*`): by the table in every case.
- S4. `stringValue` of `NSNumber(value: Double.nan)`, `NSNumber(value: Double.infinity)`,
  `NSNumber(value: -Double.infinity)`. Open: the lower-case words of the C format, capitalized
  forms, or others.
  Answer (`s4_stringValue_*`): `nan`, `inf`, `-inf`.
- S5. `stringValue` of floats: `Float(0.1)` (by the `float` row 0.1; if the number is formatted
  as a `double`, the widened digits), `Float(1.5)`, `Float.pi` (seven significant digits by the
  table), `Float(1234567)`, `Float(16_777_216)` (by the table in exponent form),
  `Float.greatestFiniteMagnitude`, `Float.nan`.
  Answer (`s5_stringValue_float_*`): by the `float` row in every case.
- S6. Whether `description(withLocale: nil)` equals `stringValue` (D10) for one number of each
  kind: `Bool`, `Int`, `UInt64.max`, `Float(0.1)`, `Double(1234.5)`.
  Answer (`s6_description_nil_equals_stringValue`): equal for all five.
- S7. `description(withLocale:)` with a locale, for `NSNumber(value: Double(1234.5))`,
  `NSNumber(value: Int(1234567))`, `NSNumber(value: Double(-0.5))`, and `NSNumber(value:
  true)`, with `Locale(identifier: "en_US")`, `Locale(identifier: "fr_FR")`,
  `Locale(identifier: "de_DE")`, and `Locale(identifier: "ar_EG")`. Open for each: whether the
  decimal separator is the locale's, whether digits are grouped, whether the digits are the
  locale's own, whether the integer is touched at all. Record the strings, and their Unicode
  scalar values where a string is not ASCII.
  Answer (`s7_description_locale_*`): the `double` and the integer are written with the locale's
  decimal separator, grouping, and digits (`1,234.5` and `1,234,567` for `en_US`; U+202F between
  groups for `fr_FR`; Arabic-Indic digits and separators for `ar_EG`, whose negative number
  starts with U+061C before the minus sign); the Boolean number is `1` in every locale. What a
  locale does to a value printed with an exponent is N19.
- S8. Whether an `NSLocale` object (`NSLocale(localeIdentifier: "fr_FR")`) gives the same string
  as the `Locale` of the same identifier for `NSNumber(value: Double(1234.5))`.
  Answer (`s8_description_nslocale_fr_FR`): the same string.
- S9. `description`, `debugDescription`, `String(describing: n)`, and the interpolation
  `"\(n)"` against `stringValue`, for `NSNumber(value: Int(42))`, `NSNumber(value:
  Double(0.1) + 0.2)`, `NSNumber(value: true)`, `NSNumber(value: Float(0.1))`. [ODesc] says
  only that `description` describes the object. Record each string.
  Answer (`s9_description_forms_*`): all four equal `stringValue`.

### C: comparison, equality, hash

Record `compare` in both directions for every pair, as the strings of "Means of observation".

- C1. Within one kind: `Int` 1 and 2, 2 and 2, -1 and 1; `Double` 1.5 and 2.5; `UInt64.max` and
  `UInt64.max - 1`; `Int64.min` and `Int64.max`; `Bool` `false` and `true`, `true` and `true`.
  Answer (`c1_compare_*`): by value in every pair.
- C2. Integer against floating (D12): `Int(1)` and `Double(1.5)`, `Int(2)` and `Double(1.5)`,
  `Int(1)` and `Double(1.0)`, `Int(-1)` and `Double(-0.5)`.
  Answer (`c2_compare_int_vs_double`): by value, as D12 says.
- C3. Integer against floating where the conversion of D12 loses the difference:
  `Int64(9_007_199_254_740_993)` against `Double(9_007_199_254_740_992)`. Open: `.orderedSame`
  (the integer converted to `double` first, as D12 says) or `.orderedDescending` (compared
  exactly). Also `Int64.max` against `Double(9_223_372_036_854_775_807)` (which is 2^63 as a
  `double`), and `UInt64.max` against `Double(18_446_744_073_709_551_615)`.
  Answer (`c3_compare_*`): `.orderedSame` in all three: the integer is converted to `double`
  first. ([CFN] compares such a pair exactly; the simulator decides.)
- C4. Signed against unsigned: `Int64(-1)` against `UInt64.max`. Open: `.orderedSame` (C
  converts the signed operand to unsigned), or `.orderedAscending` (compared by value). Also
  `Int(-1)` against `UInt(1)`, `Int64.max` against `UInt64(Int64.max) + 1`, `Int8(-1)` against
  `UInt8(255)`, `Int32(-1)` against `UInt32.max`.
  Answer (`c4_compare_*`): `.orderedAscending` for every pair: two integers are compared by
  value, against the conversion rules of C that D12 names.
- C5. `Float` against `Double`: `Float(0.1)` against `Double(0.1)` (the widened float is the
  greater; equal if both are narrowed), `Float(0.5)` against `Double(0.5)`,
  `Float(16_777_216)` against `Int32(16_777_217)`.
  Answer (`c5_compare_*`): as doubles: the widened float is the greater, 0.5 equals 0.5, and the
  float 2^24 is below the integer 2^24 + 1.
- C6. `Bool` against the other kinds: `true` against `Int(1)`, `Int(2)`, `Double(1.0)`,
  `Double(0.5)`; `false` against `Int(0)`, `Double(-0.0)`.
  Answer (`c6_compare_bool_*`): `true` is 1 and `false` is 0 in every pair.
- C7. Zeros and infinities: `Double(0.0)` against `Double(-0.0)`; `Double.infinity` against
  `Double.greatestFiniteMagnitude`, against `Int64.max`, and against itself;
  `-Double.infinity` against `Int64.min`.
  Answer (`c7_compare_*`): the two zeros are the same; infinity is above every finite number and
  the same as itself; minus infinity is below `Int64.min`.
- C8. NaN: `NSNumber(value: Double.nan)` against `Double(1.0)`, `Int(1)`, `Double.infinity`,
  against a second number created from `Double.nan`, and against itself (the same object). In C
  every ordered comparison with a NaN is false, which fits none of the three results. Record
  each in both directions.
  Answer (`c8_compare_nan_*`): a NaN is `.orderedAscending` against 1.0, 1, and infinity, each of
  which is `.orderedDescending` against it, and `.orderedSame` against another NaN and against
  itself. A NaN against a negative number is N17.
- C9. `isEqual(to:)` (the `NSNumber` one) for every pair of C2 to C8, to be read against D13:
  it must be `true` exactly where `compare` gave `.orderedSame`, and for the same object. The
  NaN compared with itself, as the same object, separates the two halves of D13.
  Answer (`c9_isEqual_to_*`): `true` exactly where `compare` gave `.orderedSame`, two NaNs
  included.
- C10. `isEqual(_:)` (the root protocol's, argument `Any?`) of `NSNumber(value: Int(1))` with:
  `nil`; `NSNumber(value: Int(1))`; `NSNumber(value: Double(1.0))`; `NSNumber(value: true)`;
  `NSNumber(value: Int(2))`; the string `"1"`; the Swift `Int` 1 passed as `Any`; an `NSValue`
  created with `init(bytes:objCType:)` from an `Int` 1 and the number's own `objCType`. D14
  gives `false` for `nil` and nothing else.
  Answer (`c10_isEqual_root_*`): `false` for `nil`, the number 2, the string, and the `NSValue`
  of the same type and bytes; `true` for the numbers of value 1 of every kind and for the Swift
  `Int` 1.
- C11. The operator `==` between two `NSNumber` constants, and `!=`, for the pairs `Int(1)` and
  `Double(1.0)`, `Int(1)` and `Int(2)`, `true` and `Int(1)`, `Float(0.1)` and `Double(0.1)`, a
  NaN and itself; whether `==` agrees with `isEqual(_:)` in each.
  Answer (`c11_equality_operator_*`): `==` agrees with `isEqual(_:)` in every pair, and a NaN
  equals itself.
- C12. `hash` of numbers that are equal: record whether `hash` is the same for
  `NSNumber(value: Int(1))`, `NSNumber(value: Int8(1))`, `NSNumber(value: UInt64(1))`,
  `NSNumber(value: Double(1.0))`, `NSNumber(value: Float(1.0))`, `NSNumber(value: true)`. D14
  requires it for those that C10 found equal.
  Answer (`c12_hash_equal_numbers_one`): the same for all six.
- C13. The value of `hash`, as a string: for `Int` 0, 1, 2, 42, -1, `Int.max`; for `Double`
  0.5, 1.5, -0.0, a NaN; for `Bool` `false` and `true`. Open: the integer value itself, a mix
  of its bits, the bits of the `double`. Also whether `hashValue` (of `Hashable`) equals
  `hash`.
  Answer (`c13_hash*`): the hash [CFN] gives: the magnitude times 2654435761 for an integer value
  (0, 2654435761, 5308871522, 111486301962; 2654435761 for -1; 2^63 for `Int.max`, whose `double`
  is 2^63), that of the nearest integer plus the rest scaled by 2^64 for a fraction, and 0 for
  -0.0 and for a NaN; `false` is 0 and `true` 2654435761; `hashValue` equals `hash`.
- C14. In a `Set<NSNumber>`: the count after inserting `NSNumber(value: Int(1))`,
  `NSNumber(value: Double(1.0))`, `NSNumber(value: true)`, `NSNumber(value: Int(2))`; and
  whether a `[NSNumber: String]` dictionary filled under the key `NSNumber(value: Int(7))`
  answers for the key `NSNumber(value: Double(7.0))`.
  Answer (`c14_*`): the set holds 2 members, and the dictionary answers.

### B: bridging, and the initializers of Int, Double, Bool

- B1. To the reference type (D27): for `i: Int = 42`, `d: Double = 1.5`, `b: Bool = true`,
  record of `i as NSNumber`, `d as NSNumber`, `b as NSNumber`: `objCType`, `stringValue`, and
  `isEqual(to:)` against `NSNumber(value:)` of the same variable. Boundaries: `Int.min`,
  `Double.nan` (`doubleValue.isNaN`), `-0.0` (the sign of `doubleValue`), `false`.
  Answer (`b1_cast_to_nsnumber_*`): the number `NSNumber(value:)` makes, in every case.
- B2. `as? Int` (D28, D30): of numbers created from `Int(42)`, `Int8(-5)`, `UInt64(42)`,
  `UInt64.max` (does not fit), `UInt64(Int64.max)`, `Double(42.0)` (open: 42, or `nil` because
  the number is floating), `Double(42.5)`, `Double(1e30)`, `Double.nan`, `Double.infinity`,
  `Double(-0.0)`, `Float(3.0)`, `true` and `false` (open: 1 and 0, or `nil`). Record the value
  or the string `nil`.
  Answer (`b2_as_int_from_*`): the value where it is an integer `Int` holds, whatever the kind
  (42 for the `double` 42.0, 0 for -0.0, 3 for the `float`, 1 and 0 for the Boolean numbers), and
  `nil` for `UInt64.max`, 42.5, 1e30, a NaN, and infinity.
- B3. `as? Double` (D28, D30, D31): of numbers created from `Double(1.5)`, `Int(42)`,
  `Int64(9_007_199_254_740_993)` (not exact as a `double`: `nil` by D30),
  `Int64(9_007_199_254_740_992)`, `UInt64.max` (`nil` by D30), `UInt64(1) << 63`,
  `Int64.min`, `Float(0.1)` (open: the widened value, or `nil`), `Double.nan` (D31: a NaN, not
  `nil`), `Float.nan`, `Double.infinity`, `true`. Record `String(value)` or `nil`.
  Answer (`b3_as_double_from_*`): as D30 and D31: `nil` for 2^53 + 1 and `UInt64.max`, the
  widened value for the `float`, a NaN for both NaNs, infinity, and 1.0 for `true`.
- B4. `as? Bool` (D30): of numbers created from `true`, `false`, `Int(1)`, `Int(0)`, `Int(2)`,
  `Int(-1)`, `Double(1.0)`, `Double(0.0)`, `Double(-0.0)`, `Double(0.5)`, `Double.nan`,
  `UInt8(1)`, `Float(1.0)`. By D30 as [Ovl] writes it: the value for those equal to 0 or 1,
  `nil` for the others. Open besides: `true` for every nonzero value.
  Answer (`b4_as_bool_from_*`): as D30: the value for a number equal to 0 or 1 of any kind, and
  `nil` for the others.
- B5. `is`: `n is Int`, `n is Double`, `n is Bool` for one input of B2, B3, and B4 each where
  the cast succeeds and one where it fails; D28 says `is` answers as `as?` does.
  Answer (`b5_is_*`): `is` answers as `as?` does.
- B6. `init(exactly:)` of each of the three types, with the same inputs as B2, B3, and B4;
  whether each result equals the conditional cast's. D31 predicts one difference: for a NaN,
  `Double(exactly:)` (open: `nil`, since a NaN equals nothing, or a NaN) against `as? Double`.
  Answer (`b6_exactly_*`): equal to the conditional cast for every input but a NaN, where
  `Double(exactly:)` is `nil`.
- B7. `init(truncating:)` (D29): `Int(truncating:)` against `intValue`, `Double(truncating:)`
  against `doubleValue`, `Bool(truncating:)` against `boolValue`, for numbers created from
  `Int(42)`, `Double(3.99)`, `Double(-3.99)`, `UInt64.max`, `Double(1e30)`, `Double(0.5)`,
  `Int(256)`, `Float(0.1)`, `true`.
  Answer (`b7_truncating_*`): equal to the accessor for every input.
- B8. The deprecated `init(_:)` (D29): `Int(n)`, `Double(n)`, `Bool(n)` for numbers created
  from `Double(3.99)`, `UInt64.max`, `Int(2)`, against `init(truncating:)` of the same number.
  Answer (`b8_unlabelled_init_*`): equal to `init(truncating:)` for every input.
- B9. The dynamic forms: for `i: Int = 42`, `d: Double = 1.5`, `b: Bool = true`, whether
  `(i as Any) as? NSNumber`, `(d as Any) as? NSNumber`, `(b as Any) as? NSNumber`, and
  `(i as AnyObject) as? NSNumber` are non-nil, and their `objCType` and `stringValue`; and for
  `n = NSNumber(value: Int(42))`, `(n as Any) as? Int`, `(n as Any) as? Double`,
  `(n as Any) as? Bool`, `(n as Any) as? String` (`nil` expected: no bridge between a number
  and a string).
  Answer (`b9_dynamic_*`): all four are numbers of the type and string `NSNumber(value:)` gives;
  the number 42 comes back as the `Int` 42 and the `Double` 42.0, and as `nil` for `Bool` and
  `String`.
- B10. The round trip keeps the value and loses the type (D28): `(Int8(5) as NSNumber) as?
  Int`, `(UInt64(5) as NSNumber) as? Int`, `(Float(2.5) as NSNumber) as? Double`,
  `(Int(1) as NSNumber) as? Bool`, `(true as NSNumber) as? Int` with `true` held in a `Bool`
  variable, `(Double(1.0) as NSNumber) as? Int`.
  Answer (`b10_round_trip_*`): 5, 5, 2.5, `true`, 1, 1.
- B11. An optional operand: for `o: NSNumber? = nil` and for `o = NSNumber(value: Int(3))`,
  `o as? Int`; for `oi: Int? = 3`, whether `oi as NSNumber?` builds and what it holds.
  Answer (`b11_optional_*`): `nil` and 3; `oi as NSNumber?` builds and holds 3.

- B12. `init(truncating:)`, each type on values it holds (D29): `Int(truncating:)` of numbers
  created from `Int(42)`, `Int64(-7)`, `UInt8(200)`; `Double(truncating:)` of numbers created
  from `Double(1.5)`, `Int(42)`, `Float(2.5)`; `Bool(truncating:)` of numbers created from
  `true`, `false`, `Int(1)`, `Int(0)`. Record the value and whether it equals the accessor
  (`intValue`, `doubleValue`, `boolValue`) of the same number. The three types are three cases.
  Answer (`b12_truncating_*_held`): the value, equal to the accessor, for every input.
- B13. `init(truncating:)` at the edges, each type a case of its own. `Int(truncating:)` of
  numbers created from `UInt64.max`, `Double(1e30)`, `Double(-3.99)`, `Double.nan`
  (open as in A4, A5, A7; record as strings). `Double(truncating:)` of numbers created from
  `Int64(9_007_199_254_740_993)`, `UInt64.max`, `Int64.min`, `Float(0.1)` (open as in A9 and
  A10; record `String(value)`). `Bool(truncating:)` of numbers created from `Double(0.5)`,
  `Int(256)`, `Int64(1) << 32`, `Double(-0.0)`, `Double.nan` (open as in A5 and A6). For each,
  also whether it equals the accessor of the same number.
  Answer (`b13_truncating_*_edges`): equal to the accessor for every input (the values of A4, A5,
  A7, A9, A10, A6).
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
  Answer (`b14_truncating_*_with_other_ways`): as expected: 42; 5, 5.5, `true`; the rebuilt
  number is not equal for 3.99 and equal for 42.0; a value beside two `nil` for each type.
- B15. The deprecated `init(_:)` on values each type holds (D29): `Int(n)`, `Double(n)`,
  `Bool(n)` with the inputs of B12, type by type. Record the value and whether it equals
  `init(truncating:)` of the same number. Each use builds with a deprecation warning (K6).
  Answer (`b15_unlabelled_init_*_held`): equal to `init(truncating:)` for every input.
- B16. The deprecated `init(_:)` at the edges, with the inputs of B13, type by type. The result
  is not optional (K6). Open: the truncating value, as D29 has it from [Ovl], or another value;
  the one example of [SE170] that shows `nil` cannot hold for a result that is not optional.
  Record as in B13, and whether each equals `init(truncating:)` of the same number.
  Answer (`b16_unlabelled_init_*_edges`): the truncating value for every input.
- B17. The deprecated `init(_:)` together with the other ways, type by type: `Int(i as
  NSNumber)` for `i: Int = 42`; `Int(n)`, `Double(n)`, `Bool(n)` for `n: NSNumber = 5.5`;
  and, for the three numbers of B14 whose conditional cast fails, `Int(n)` beside `n as? Int`,
  `Bool(n)` beside `n as? Bool`, `Double(n)` beside `n as? Double`.
  Answer (`b17_unlabelled_init_*_with_other_ways`): the truncating value beside a `nil` cast for
  each type.

### V: raw values

- V1. Round trip of scalars: a value created with `init(bytes:objCType:)` from an `Int32`
  -123456 with `"i"`, from an `Int64.min` with `"q"`, from a `Double` 1.5 with `"d"`, from a
  `UInt8` 200 with `"C"`; read back with `getValue(_:size:)` into a variable of the same type,
  and `String(cString: objCType)` (D19: the encoding given).
  Answer (`v1_raw_round_trip_*`): each value reads back, and `objCType` is the encoding given.
- V2. A structure: two `Int32` fields 7 and -9 with the encoding `"{P=ii}"`, and an `Int32` 7
  followed by a `Double` 2.5 (16 bytes with padding in Swift's layout of that struct) with
  `"{Q=id}"`; read back the fields, and `objCType`. Open: whether `objCType` returns the
  string given, character for character.
  Answer (`v2_raw_struct_*`): the fields read back, and `objCType` returns the string given,
  character for character.
- V3. The value is a copy (D15, D16): change the source variable after creating the value, then
  read with `getValue(_:size:)`; the original bytes are expected.
  Answer (`v3_raw_copy_independent_int32`): the original bytes.
- V4. `init(_:withObjCType:)` against `init(bytes:objCType:)` with the same `Int32` and `"i"`
  (D17): `isEqual(to:)` between the two, and the same bytes and `objCType` from each.
  Answer (`v4_withObjCType_matches_bytes_int32`): equal, with the same bytes and encoding.
- V5. `getValue(_:)` (deprecated from 27.3) against `getValue(_:size:)` for the value of V2:
  the same bytes.
  Answer (`v5_getValue_deprecated_matches_size_struct`): the same bytes.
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
  Answer (`v7_raw_isEqual_*`): `true` for the same bytes and encoding, in the same or in other
  memory, and for the value itself; `false` for `"i"` against `"I"`, for other bytes, and for
  another tag: the encodings are compared as strings.
- V8. `isEqual(_:)`, `==`, and `hash` of two values that V7 found equal and of two it found
  different: D14 requires equal hashes for the equal pair. Also `isEqual(_:)` with `nil` and
  with a string.
  Answer (`v8_raw_root_equality_*`): `isEqual(_:)` and `==` agree with V7, the equal pair has one
  hash, and `nil` and a string are not equal. The value of the hash is N20.
- V9. A number as a value: for `NSNumber(value: Int32(7))`, `getValue(_:size:)` with the size
  of the Swift type passed to `init(value:)` (`MemoryLayout<Int32>.size`, a fixed input that
  does not depend on the answer; record the bytes and the `objCType` code), and for
  `NSNumber(value: Double(2.5))` the same. Open: whether the bytes are those of the type
  `objCType` names.
  Answer (`v9_number_getValue_*`): the bytes of the type `objCType` names.
- V10. A value against a number: `v` created with `init(bytes:objCType:)` from an `Int32` 7
  with `"i"`, and `n = NSNumber(value: Int32(7))`. Record `v is NSNumber`, `v.isEqual(to: n)`
  (the `NSValue` one), `n.isEqual(to: v)` (the `NSValue` one, K7), `v.isEqual(n)`,
  `n.isEqual(v)`, `v == n`, and whether the hashes are equal. Open: the cluster returns a
  number for a numeric encoding (D16 allows another object), or a plain value that is, or is
  not, equal to the number.
  Answer (`v10_raw_value_vs_number_int32`): a plain value that is no number. Both `isEqual(to:)`
  of `NSValue` are `true` (the same type `i` and the same bytes), `v.isEqual(n)` and `v == n` are
  `true`, `n.isEqual(v)` is `false` (a number equals only a number), and the hashes differ.
- V11. `value(of:)` (D24): for a value created from an `Int32` 7 with `"i"`:
  `value(of: Int32.self)` (expected 7), `value(of: UInt32.self)` (same size, another type:
  open 7 or `nil`), `value(of: Int64.self)` and `value(of: Int8.self)` (another size: open
  `nil` or a value), `value(of: Float.self)`. For the structure of V2 with a Swift struct of
  two `Int32`. For `NSNumber(value: Int(5))`: `value(of: Int.self)`, `value(of: Double.self)`,
  `value(of: Int32.self)`. May end the process when the size differs; the same-size cases and
  the other-size cases are separate.
  Answer (`v11_value_of_*`): the item for a type of the stored size, whatever the encoding says
  (7 as `UInt32`, the bits of 7 as `Float`, the bits of 5 as `Double` for the number); `nil` for
  a type of another size, without ending the process; the fields of the structure.
- V12. `copy()` of a value and of a number: whether the result is the same object (`===`,
  D15: immutable), and `isEqual(_:)` with the original.
  Answer (`v12_copy_*`): the same object in both.
- V13. `description` and `debugDescription` of a value created from an `Int32` 7 with `"i"`,
  and of the structure of V2. Record the strings (neither holds an address by construction;
  if a string turns out to hold one, the item is "Not probed").
  Answer (`v13_description_raw_*`): `{length = 4, bytes = 0x07000000}` and `{length = 8, bytes =
  0x07000000f7ffffff}`, the same from `debugDescription`. A longer item is N20.

- V14. `init(_:withObjCType:)` alone, on scalars (D17): a value created with it from an `Int32`
  -123456 with `"i"`, from an `Int64.min` with `"q"`, from a `Double` 1.5 with `"d"`, from a
  `UInt8` 200 with `"C"`; read back with `getValue(_:size:)` into a variable of the same type,
  and `String(cString: objCType)`. D17 expects what V1 finds for the other initializer.
  Answer (`v14_withObjCType_round_trip_*`): as V1.
- V15. `init(_:withObjCType:)` at the edges: the two structures of V2 (`"{P=ii}"`, and
  `"{Q=id}"` with its padding), read back field by field, with `objCType`; a one-byte value
  (an `Int8` -1 with `"c"`); and the copy of V3 (change the source variable after creating the
  value, then read).
  Answer (`v15_withObjCType_*`): as V2 and V3; the one byte reads back with `c`.
- V16. `init(_:withObjCType:)` together with the other members: created from the address of a
  variable that holds a pointer `p`, with `"^v"`: whether `pointerValue` equals `p` and whether
  it is `isEqual(to:)` `NSValue(pointer: p)` (D20); created from an `NSRange` with the
  `objCType` pointer of a living range value: `rangeValue`, and `isEqual(to:)` the value of
  `init(range:)`; created from an `Int32` 7 with `"i"`: `value(of: Int32.self)`, `isEqual(to:)`
  and equality of `hash` with the value `init(bytes:objCType:)` makes of the same variable, and
  the questions of V10 against `NSNumber(value: Int32(7))`.
  Answer (`v16_withObjCType_*`): equal to the value of `init(pointer:)`, of `init(range:)`, and
  of `init(bytes:objCType:)` with one hash, and against the number as V10.
- V17. `getValue(_:)` alone, on scalars (D18): the four values of V1, each read with
  `getValue(_:)` into a variable of exactly the stored type; record the value read.
  Answer (`v17_getValue_round_trip_*`): each value reads back.
- V18. `getValue(_:)` at the edges: a one-byte value (a `UInt8` 200 with `"C"`, an `Int8` -1
  with `"c"`); the 16-byte structure `"{Q=id}"` of V2, all 16 bytes recorded after the buffer
  was pre-filled with 0xFF (open: whether the four padding bytes are copied from the source,
  left as they were, or zero; the source's padding is set to 0 by creating the structure in
  memory the probe zeroed first); a value from an `Int32` 0x01020304 with `"i"` read into an
  8-byte buffer pre-filled with 0xFF (D18 asks only that the buffer be large enough; open:
  whether the four bytes beyond the value stay 0xFF).
  Answer (`v18_getValue_*`): the one byte reads back; all 16 bytes of the structure are copied,
  the padding as the source held it; the four bytes beyond the `Int32` stay 0xFF.
- V19. `getValue(_:)` on values the other initializers made: a range value `{4, 10}` read into
  an `NSRange`; a value of `init(pointer:)` read into a pointer variable (equality with the
  pointer, never the address); a value of `init(nonretainedObject:)` read into a pointer-sized
  variable, compared with `Unmanaged.passUnretained(object).toOpaque()`; a number created from
  `Double(2.5)` read into a `Double`; and, for each, whether `getValue(_:size:)` with the
  stored size gives the same bytes.
  Answer (`v19_getValue_*`): each item reads back, the same bytes as `getValue(_:size:)` gives.

### P: pointers, objects, ranges

- P1. `init(pointer:)` with the address of memory the probe allocated and keeps alive:
  `pointerValue` equals that pointer (record the equality, never the address), and
  `String(cString: objCType)` (D20: `^v`).
  Answer (`p1_pointer_round_trip`): the same pointer, and `^v`.
- P2. `init(pointer: nil)`: `pointerValue` is `nil`; `objCType`; and `isEqual(to:)` between two
  such values.
  Answer (`p2_pointer_nil`): `nil`, `^v`, and the two are equal.
- P3. Two values created from the same pointer: `isEqual(to:)`, `==`, equal hashes; two values
  from different pointers: not equal.
  Answer (`p3_pointer_equality`): equal with one hash for the same pointer, not equal for
  different ones.
- P4. A pointer value against a raw value of the same bytes: `init(pointer: p)` against
  `init(bytes:objCType:)` given the address of a variable holding `p` and `"^v"` (D20 says they
  are equivalent): `isEqual(to:)`, and `pointerValue` of the second equals `p`.
  Answer (`p4_pointer_vs_raw_bytes`): equal, and the pointer comes back.
- P5. `init(nonretainedObject:)` with an instance of a class the probe declares (a subclass of
  `NSObject`), kept alive by the probe: `nonretainedObjectValue` cast to that class is the
  same object (`===`); `String(cString: objCType)` (D21 gives the encoding of `void *`; open:
  `^v` or `@`).
  Answer (`p5_nonretained_*`): the same object, also from a copy of the value; `^v`.
- P6. `init(nonretainedObject: nil)`: whether `nonretainedObjectValue` is `nil`.
  Answer (`p6_nonretained_nil`): `nil`.
- P7. Two values from the same object, and from two objects: `isEqual(to:)`; and a value from
  an object against `init(pointer:)` with `Unmanaged.passUnretained(object).toOpaque()`
  (D20 and D21 give both the same encoding and the same bits): `isEqual(to:)`.
  Answer (`p7_nonretained_equality`): equal for one object, not for two, and equal to the pointer
  value of the same address.
- P8. `init(range:)` and `rangeValue` (D22): `NSRange(location: 4, length: 10)` gives back
  location 4 and length 10. Boundaries: location 0 and length 0; location `NSNotFound` and
  length 0; location `Int.max` and length `Int.max`.
  Answer (`p8_range_round_trip_*`): every range comes back.
- P9. `String(cString: objCType)` of a range value. Open: `{_NSRange=QQ}` (the structure's tag
  and two `unsigned long long` codes, by D25), the same with `L` codes, or the tag without the
  underscore.
  Answer (`p9_range_objCType`): `{_NSRange=QQ}`.
- P10. A range value as raw bytes: `getValue(_:size:)` with the size of `NSRange` gives the two
  words; a value created with `init(bytes:objCType:)` from an `NSRange` and the `objCType`
  pointer of a living range value is `isEqual(to:)` the one from `init(range:)` and gives the
  same `rangeValue` (D22, [Val]); `value(of: NSRange.self)` gives the range.
  Answer (`p10_range_*`): 16 bytes that are the two words; the value made from the bytes is
  equal; `value(of:)` gives the range.
- P11. Equality of range values: equal ranges are equal with equal hashes; `{4, 10}` against
  `{4, 11}` is not; a range value against a pointer value is not.
  Answer (`p11_range_equality`): equal ranges are equal with one hash; another length and a
  pointer value are not equal.
- P12. `description` of the range value `{4, 10}`.
  Answer (`p12_range_description`): `NSRange: {4, 10}`.

### X: together

- X1. A number as a format argument (`CVarArg`): `String(format: "%@", NSNumber(value:
  Int(42)))`, the same with `NSNumber(value: Double(0.1) + 0.2)` and with `NSNumber(value:
  true)`, against `stringValue` of each.
  Answer (`x1_format_object_*`): the `stringValue` of each.
- X2. Sorting with `compare`: the array of numbers created from `Double(2.5)`, `Int(1)`,
  `true`, `UInt64(3)`, `Float(-1.5)`, `Int(0)`, sorted with `sorted { $0.compare($1) ==
  .orderedAscending }`; record the `stringValue` of each in order. `Int(1)` and `true` compare
  as equal (C6), and both print as `1`, so the golden shows the order of the other four inputs
  around that tie but not which of the two tied numbers comes first.
  Answer (`x2_sort_by_compare`): -1.5, 0, 1, 1, 2.5, 3.
- X3. A number inside `AnyHashable` (D33): whether `AnyHashable(NSNumber(value: Int(1))) ==
  AnyHashable(Int(1))`, the same against `AnyHashable(Int64(1))`, `AnyHashable(Double(1.0))`,
  `AnyHashable(true)`, `AnyHashable(UInt8(1))`; for `NSNumber(value: true)` against
  `AnyHashable(true)` and `AnyHashable(Int(1))`; for `NSNumber(value: Double(1.5))` against
  `AnyHashable(Double(1.5))` and `AnyHashable(Float(1.5))`; and whether a `[AnyHashable:
  String]` dictionary filled under the key `Int(7)` answers for the key `NSNumber(value:
  Int(7))` and the reverse.
  Answer (`x3_anyhashable_*`): as D33: the number 1 equals the `Int`, `Int64`, `Double`, and
  `UInt8` and not the `Bool`; the Boolean number equals `true` and not the `Int` 1; 1.5 equals
  the `Double` and the `Float`; the dictionary answers both ways.
- X4. The accessors after a cast: `(Double(3.99) as NSNumber).intValue`, `(Int(300) as
  NSNumber).int8Value`, `(true as NSNumber).stringValue` with the operand a `Bool` variable,
  each against the same accessor of `NSNumber(value:)` (D27).
  Answer (`x4_accessors_after_cast`): the same as from `NSNumber(value:)`.
- X5. A number through `NSValue`'s interface: for `n = NSNumber(value: Int(5))` held in a
  constant of type `NSValue`, `String(cString: objCType)` against the number's own, and
  `isEqual(to:)` with a second number of the same value created as a `Double`
  (through the `NSValue` method, which D23 says compares type and contents, while D13 compares
  values).
  Answer (`x5_number_as_nsvalue`): `q` both ways, and not equal through the method of `NSValue`.
- X6. Numbers of one value and different kinds as dictionary keys and in equality with the
  literal forms: `(5 as NSNumber) == NSNumber(value: Int(5))` with the literal form,
  `(5.0 as NSNumber) == (5 as NSNumber)`, `(true as NSNumber) == (1 as NSNumber)`.
  Answer (`x6_literal_forms_equality`): all `true`.

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those above.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `NSNumber.init(value:)` (13) | D2, A2, T1 | A12 (extremes of each type), T2 | T3, C1 to C6, B1 |
| labelled initializers (13) | K3 (unavailable: they do not build, and nothing can call them) | none | none |
| literal initializers (3) | K4, T4 | T5 (`true` literal against the Boolean object) | X6 |
| integer accessors (10) | A1, A2 | A3, A4, A5, A7, A12, A14 | B7, X4 |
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

Each case is left unobserved on purpose; the inputs that would settle it are named
(`nashi-implementer.md` R62).

- N1. A forced cast that fails (`NSNumber(value: 1.5) as! Int`): D32 says the program stops.
  Nothing else can be recorded from it.
- N2. `pointerValue` and `nonretainedObjectValue` of a value that does not hold an item of
  pointer size (a range value, a value from an `Int32` with `"i"`), and of a number: D20 and
  D21 call the result undefined. Nashi takes the size of a pointer as the precondition the two
  pages state: it reads an item of that size, whatever its encoding, and ends the process on
  any other. Inputs that would settle it: `pointerValue` of a number created from an `Int`.
- N3. `rangeValue` of a value that was not created from a range (a number, a pointer value, a
  16-byte structure with another encoding): the pages do not say, and the first two would read
  more bytes than the value holds. Nashi reads an item of the size of a range, whatever its
  encoding, and ends the process on any other size.
- N4. Whether `init(nonretainedObject:)` really does not retain: it would be seen by a `weak`
  reference to an object whose only other reference is dropped while the value lives. When the
  object is released depends on autorelease pools the probe does not control, so the answer is
  not stable; and `nonretainedObjectValue` must never be read after the object is gone.
- N5. `init(nonretainedObject:)` with a value that is not an object (an `Int` or a struct
  passed as `Any`): the value would be boxed in a temporary object that nothing keeps alive.
- N6. `init(bytes:objCType:)` and `init(_:withObjCType:)` with an encoding that is not one: an
  empty string, an unknown code, an unterminated structure, a C string (`*`), a bit field, a
  variable-length type. D16 and [Val] make a valid, constant-length encoding a precondition;
  Nashi ends the process in the initializer when the string is not one type made of the codes
  of [Enc] with a constant length (`v`, a bit field, a structure named without its fields, and
  a code [Enc] does not list, `D` among them, have none).
- N7. Whether the value copies the encoding string or keeps the caller's pointer: it would be
  seen by reading `objCType` after the memory of the string given has been overwritten, which
  reads freed or changed memory if the pointer was kept. Nashi copies the string, which
  assumes the least of the caller.
- N8. `getValue` into a buffer smaller than the value: D18 makes the size a precondition.
  (`getValue(_:size:)` with a size other than the stored size was probed and ended the process:
  see "Ended the process".)
- N9. `description(withLocale:)` with an object that holds no locale information (a string, a
  number, a dictionary): D11 names the parameter as locale information; inputs that would
  settle it are `"fr_FR" as NSString` and a `[String: Any]` dictionary with a decimal-separator
  key. The dictionary is settled elsewhere: the golden of `Foundation/NSSet/t5_locale_dictionary`
  records `1234,5` for `NSNumber(value: 1234.5)` in a set described with
  `["NSDecimalSeparator": ","]`, so Nashi puts a dictionary's `NSDecimalSeparator` string in
  place of the point of `stringValue` and changes nothing else. It reads a `Locale` and an
  `NSLocale` as locales and treats every other object as `nil`; a string is unsettled.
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
- N16. Where `objCType` of a number created from a `UInt` or a `UInt64` changes from `q` to `Q`
  (T2 shows 1 and `UInt64.max`), and the type of a `Float` that is a NaN or infinite. Nashi
  follows [CFN]: an unsigned value is `Q` only above `Int64.max`, and a `Float` that is not
  finite becomes the `double` constant for it (`d`). Inputs that would settle it: `objCType` of
  `NSNumber(value: UInt64(Int64.max))`, of that value plus 1, and of
  `NSNumber(value: Float.nan)`.
- N17. `compare(_:)` of a NaN against a negative number, a negative infinity, and a negative
  integer. C8 shows a NaN below 1.0, 1, and infinity; Nashi puts it below every number, the one
  rule that covers what C8 shows ([CFN] puts it above the negative ones, and C3 and C7 show that
  the simulator does not compare as [CFN] does). Inputs: a NaN against `Double(-1.0)`,
  `-Double.infinity`, and `Int(-5)`, in both directions.
- N18. The accessors of the unsigned types narrower than 64 bits for a floating-point value
  that is negative or above `Int64.max`. A7 shows `int32Value` and `int8Value` as the low bits
  of `int64Value`; Nashi takes all six narrow accessors from it. Inputs: `uint8Value`,
  `uint16Value`, and `uint32Value` of `NSNumber(value: -3.99)` (253 if taken from `int64Value`,
  255 if taken from `uint64Value`) and of `NSNumber(value: 1e19)`.
- N19. `description(withLocale:)` with a locale for a number created from an `Int8` (S7 shows
  that a Boolean number, which has the same `objCType`, is not localized), and for a
  floating-point value that `stringValue` prints with an exponent or that is not finite. Nashi
  writes every integer but the Boolean numbers as the locale does, gives a floating-point value
  the digits `stringValue` has (the result of the format of D11, never the value rounded a
  second time), and leaves a value with an exponent, a NaN, and an infinity as `stringValue`
  has them. Inputs: `NSNumber(value: Int8(5))`, `NSNumber(value: 1e20)`, `NSNumber(value:
  Double.nan)`, and `NSNumber(value: 1.0 / 3.0)` with `ar_EG` and `de_DE`; and, for the digits,
  a `double` whose shortest decimal form has 17 significant digits and ends in 5, such as
  `NSNumber(value: 3.2956212316547955)` with `en_US`, beside its `stringValue`.
- N20. The value of `hash` of an `NSValue` that is no number (V8 and P3 show only that equal
  values have one hash, and V10 that it is not the number's), `description` of an item longer
  than 8 bytes or of a pointer, and `hash` of numbers beyond C13. Nashi makes the hash of a
  value of its bytes, prints every item that is no range as its length and all of its bytes,
  and computes the hash of a number as [CFN] does. Inputs: `description` of a value of 32
  bytes; `hash` of `NSNumber(value: 0.75)`, of `NSNumber(value: -0.25)`, and of
  `NSNumber(value: Int32.min)`.
- N21. `decimalValue` of a floating-point value outside what `Decimal` holds
  (`Double.greatestFiniteMagnitude`, `Double.leastNonzeroMagnitude`): A11 shows that the
  digits are those of `stringValue`; Nashi gives what `Decimal` reads from that string, and
  its NaN where it reads nothing.
- N22. `value(of:)` with a type that is not plain data (a class reference, a `String`, an
  array) of the stored size: the bytes of an item are not a valid instance of such a type.
  Nashi answers `nil`. And `getValue(_:size:)` of a number with a size that is not the size of
  the type `objCType` names: Nashi ends the process as for any value ("Ended the process"
  holds the precondition for a value that is no number).
- N23. The bridge of the numeric types other than `Int`, `Double`, and `Bool`, beyond the
  casts B10 holds, and the unconditional bridge of D32: written from [Ovl] for all thirteen
  types. Inputs: `NSNumber(value: Int(300)) as? Int8`, `NSNumber(value: Double(0.1)) as?
  Float`, `NSNumber(value: Int(-1)) as? UInt`.
## First app inventory follow-up: CGRect getter

Apple's [NSValue.cgRectValue reference](https://developer.apple.com/documentation/foundation/nsvalue/cgrectvalue), fetched 2026-12-19, lists a read-only CGRect property on NSValue and the Objective-C name CGRectValue. The inventory records the declaration and availability from that page. The previous compile witnesses establish access with Foundation alone and with UIKit.

The oracle's public `Foundation/KVC/g6_rect_bytes` records the encoding `{CGRect={CGPoint=dd}{CGSize=dd}}`. The new `nsvalue_cgrectvalue_rect` probe boxes fractional coordinates using that encoding and records each of the getter's four coordinates. `compile_nsvalue_cgRectValue` checks the property type, and `nsvalue_cgrectvalue_selector` records the public getter selector.

Unspecified: whether the getter requires the rectangle encoding, the rectangle storage size, or both. Separate getter probes boxed a three-double structure, a five-double structure, and two four-double structures (flat and nested, with different names from CGRect). Each has a storage probe stopping after a correctly sized byte read to establish that boxing itself succeeds.

Observed: `compile_nsvalue_cgRectValue` compiled, and `nsvalue_cgrectvalue_selector` records `CGRectValue`. The three getter probes `nsvalue_cgrectvalue_rect`, `nsvalue_cgrectvalue_same_size_flat`, and `nsvalue_cgrectvalue_same_size_nested` each returned x = -7.25, y = -3.5, width = 12.75, height = 4.5. Both non-rectangle encodings have 32 bytes of storage. The size-mismatch calls ended the process, as recorded below. The observed getter accepts the two non-rectangle encodings of the correct size.

The implementation reads a `CGRect` through `getValue(_:size:)` using the rectangle
storage size and exposes the recorded Objective-C getter selector. The existing
byte-read precondition applies independently of the encoded type name. The filtered
target judge reports `472/472 PASS`, including all nine retained public follow-up
probes for the rectangle getter and sized storage reads.

## Ended the process

Source: the oracle's first run of this area (cycle 44). Each public probe below ended the oracle
host's process during the call named; the probe was removed and the probes named beside the
case bound it (`nashi-probe-author.md` R64).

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

- `cgRectValue` on an `NSValue` created with `init(bytes:objCType:)` using a three-double structure
  encoded as `{NashiTriple=ddd}` with values (-7.25, -3.5, 12.75), or a five-double structure
  encoded as `{NashiFive=ddddd}` with values (-7.25, -3.5, 12.75, 4.5, 8.25). The first-app
  inventory oracle run terminated with `NSInvalidArgumentException` in both cases, reporting
  that the requested 32-byte read differed from the encoded sizes of 24 and 40 bytes, respectively.
  Precondition: the encoded storage size equals `MemoryLayout<CGRect>.size`. The two calls
  were discarded after the oracle observed these terminations. The probes
  `nsvalue_cgrectvalue_smaller_storage` and `nsvalue_cgrectvalue_larger_storage` stop one step
  earlier and establish that the values can be boxed and their exact-size bytes recovered.
  The two same-size non-rectangle getter probes above exercise the nearest tested input size
  and return the four coordinates, so the observations do not require the CGRect encoding.

## Probes

The original collection was recorded before the first-app rectangle getter follow-up.
Of the probes first written, those that call a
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
- A14 (cycle of 2026-12-07; 12 public and 6 holdout probes, counted in the totals above): one
  public probe per row of its table, `a14_unsigned_of_negative_<input>` with `<input>` one of
  `minus_2`, `minus_5`, `float_minus_1000`, `minus_1024`, `minus_1025`, `minus_3072`,
  `minus_two_pow53_minus_1`, `minus_two_pow53_plus_2`, `minus_two_pow62_plus_1024`,
  `minus_2048`, `float_minus_65536`, and `minus_two_pow63`, each
  recording `uint64Value`, `uintValue`, `int64Value`, and `stringValue` as strings. The holdout
  repeats the item with other numbers, each beside a public probe that observes the same
  behavior: another magnitude up to 1024 (beside -5.0), another magnitude between 1024 and
  2^53 that is no multiple of 2048 (beside -1025.0), another `Float` below 1024 (beside
  `Float(-1000)`), another multiple of 2048 (beside -2048.0), and two other magnitudes
  between 2^53 and 2^63 that are no multiple of 2048 (beside -(2^53+2) and -(2^62+1024)). For
  the place of the change (cycle of 2026-12-08, not counted in the totals above) 8 public
  probes, one per binade from 2^54 to 2^61,
  `a14_unsigned_of_negative_minus_two_pow<k>_plus_<2^(k-52)>`, record the same four values,
  each with holdout twins of other magnitudes of the same binade, and 2 more public probes,
  `a14_unsigned_of_negative_minus_two_pow55_minus_4` and
  `a14_unsigned_of_negative_minus_two_pow54_plus_two_pow53_plus_4`, record them inside the
  binade of 2^54. For the rounding of answer (b) (review of 2026-12-08, not counted in the
  totals above) 6 more public probes, `a14_unsigned_of_negative_minus_two_pow56_plus_1040`,
  `..._two_pow56_plus_4096_plus_16`, `..._two_pow60_plus_two_pow59_plus_256`,
  `..._two_pow61_plus_3584`, `..._two_pow62_plus_5120`, and `..._two_pow62_plus_7168`, record
  the same four values. No probe of A14 passes a value with a fraction (A5) or one beyond `Int64`
  (A7).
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
