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
  `_ObjectiveCBridgeable`, `Data.init(referencing:)`, and what an `NSData` is inside `AnyHashable`.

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
