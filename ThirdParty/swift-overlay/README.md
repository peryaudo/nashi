# The Foundation overlay of Swift in Nashi

Code adapted from the Foundation overlay of Apple's Swift repository, `stdlib/public/Darwin/Foundation/`
of https://github.com/swiftlang/swift at the tag `VERSION` names, swift-5.4-RELEASE, one of the
releases that still hold it. Nothing here is a copy of an upstream file: each source is written from
the declarations it names, says what Nashi changed, and is under the license of the project. `LICENSE`
is the file `LICENSE.txt` of that tag, unchanged: the Apache License, Version 2.0, with the Runtime
Library Exception. `THIRD_PARTY_NOTICES.md` records each file and its upstream file under the row
swift (Foundation overlay).

`Sources/ObjCRuntime/build-frameworks` compiles `Sources/<Module>/` into the module of that name,
together with Nashi's own sources of it.

## What was taken

It is in `Sources/Foundation/`, from `stdlib/public/Darwin/Foundation/` of upstream:

- `NumberBridging.swift`, from `NSNumber.swift`: the conformances of `Int8` to `UInt64`, `Int`,
  `UInt`, `Float`, `Double` and `Bool` to `_ObjectiveCBridgeable`; whether a type holds the value of
  a number exactly; `init(truncating:)`, `init(exactly:)` and `init(_:)` of `Int`, `Double` and
  `Bool`; and what a number is inside `AnyHashable`;
- `Notification.swift`, from `Notification.swift`: the structure `Notification` with its equality,
  hash, descriptions and mirror, its conformance to `_ObjectiveCBridgeable`, and what an
  `NSNotification` is inside `AnyHashable`;
- `StringCodeUnits.swift`, from `NSStringAPI.swift`: `String.init(utf16CodeUnits:count:)`;
- `DataBridging.swift`, from `Data.swift`: the conformances of `Data` to `ReferenceConvertible` and
  `_ObjectiveCBridgeable`, `Data.init(referencing:)`, and what an `NSData` is inside `AnyHashable`;
- `Bridging.swift`, from `String.swift`, `NSArray.swift`, `NSDictionary.swift`, `NSSet.swift` and
  `Foundation.swift`: the conformances of `String`, `Substring`, `Array`, `Dictionary`, `Set` and
  `AnyHashable` to `_ObjectiveCBridgeable`;
- `CollectionMembers.swift`, from `NSArray.swift`, `NSDictionary.swift`, `NSSet.swift`,
  `NSFastEnumeration.swift`, `NSString.swift` and `String.swift`: the literals and the variadic
  initializers of `NSArray`, `NSDictionary` and `NSSet`, the subscripts with a key of type `Any`,
  these classes and `NSEnumerator` as sequences, their mirrors, what each and an `NSString` is inside
  `AnyHashable`, and the `String` of an `NSString`;
- `IndexSetMembers.swift`, from `IndexSet.swift` and `NSIndexSet.swift`: `IndexSet.Index` with the
  members that make a position and move it, the union, the coding, the conformances of `IndexSet` to
  `ReferenceConvertible` and `_ObjectiveCBridgeable`, what an `NSIndexSet` is inside `AnyHashable`,
  and `NSIndexSetIterator`;
- `NSRange.swift`, from `NSRange.swift`: the conformances of `NSRange`, and `NSUnionRange` and
  `NSIntersectionRange` from its `union(_:)` and `intersection(_:)`;
- `Measurement.swift`, from `Measurement.swift`: the structure `Measurement` with its conversion,
  operators, comparisons, hash, descriptions, coding and bridging;
- `NSDateQuickLook.swift`, from `NSDate.swift`: `NSDate.customPlaygroundQuickLook`;
- `ErrorBridging.swift`, from `NSError.swift`: the two functions the compiler calls, the default user
  info of an error with the provider it sets, the recovery attempter, the conformances of `NSError`
  and `CFError` to `Error`, the protocols `CustomNSError` and `RecoverableError` with their default
  members, and the localized description of an `Error`;
- `ErrorCodes.swift`, from `NSError.swift`: the protocols `_BridgedStoredNSError` and
  `_ErrorCodeProtocol` with the operator that matches an error against a code.

## What is Nashi's own

In `Sources/Foundation/Number/NSNumber.swift`, the class `NSNumber`, whose stored value and two
Boolean instances `NumberBridging.swift` reads.

In `Sources/Foundation/Notification/`, `NSNotification.swift`: the protocol `ReferenceConvertible`
and the class `NSNotification`; and `ObjectIdentity.swift`, whose `isSameObject` compares the objects
of two notifications.

In `Sources/Foundation/Data/NSData.swift`, the classes `NSData` and `NSMutableData`. The object a
`Data` converts to and the value taken back from it, which `DataBridging.swift` uses, are adapted
from swift-foundation, not from the overlay, and are in
`ThirdParty/swift-foundation/Sources/Foundation/DataReference.swift`.

In `Sources/Foundation/`: the classes themselves (`Bridge/NSString.m`, `Array/`, `Dictionary/`,
`Set/`, `IndexSets/`, `Date/NSDate.swift`, `Error/`) with the members that take a block, an index set
or a comparator; `Dictionary/Enumeration.swift`, the iterator `NSFastEnumerationIterator`; `ValueTypes/IndexSet.swift`,
the structure `IndexSet` over its list of ranges; `String/RangeFunctions.swift`, the other four
functions on ranges; `Measurement/Units.swift` and `Measurement/NSMeasurement.swift`, the units and
the class `Measurement` bridges to; and in `Error/NSError.swift` the object a user info is held in
and the table of providers, which `ErrorBridging.swift` uses.

### `decimal-anyhashable`

`Sources/Foundation/NumberBridging.swift` uses `NSDecimalNumber.decimalValue`
as the AnyHashable representation for decimal number objects. The Decimal
memo (U11) records equality of the value and reference forms.
