// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The conversion between Data and NSData, `Data.init(referencing:)`
// (https://developer.apple.com/documentation/foundation/data/init(referencing:)) and what an NSData
// is inside AnyHashable. Adapted from swiftlang/swift, tag swift-5.4-RELEASE: the conformances of
// Data to ReferenceConvertible and _ObjectiveCBridgeable, `init(referencing:)` and the extension of
// NSData in `stdlib/public/Darwin/Foundation/Data.swift`. Changed by Nashi: a value that references
// an object is the vendored Data over the bytes of the object's copy, which it holds; the object a
// value converts to, and taking the value back from it, are `bridgedReference()` and
// `init(adoptingStorageOf:)` of ThirdParty/swift-foundation/Sources/Foundation/DataReference.swift.
// What the conversions answer is in docs/spec/Foundation/Data.md and
// docs/spec/Foundation/ValueClasses.md.

import FoundationEssentials

extension Data: ReferenceConvertible {
    public typealias ReferenceType = NSData

    /// Holds a copy of the reference (its `copy()`), whose bytes the value reads until a change
    /// copies them.
    public init(referencing reference: __shared NSData) {
        let held = reference.copy() as! NSData
        let length = held.length
        guard length > 0 else {
            self.init()
            return
        }
        self.init(_referencing: held.bytes, count: length, owner: held)
    }
}

extension Data: _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSData {
        bridgedReference()
    }

    /// The object of a value gives the value back, and any other object is referenced.
    public static func _forceBridgeFromObjectiveC(_ input: NSData, result: inout Data?) {
        result = Data(adoptingStorageOf: input) ?? Data(referencing: input)
    }

    /// Every NSData is a Data, so the conversion never fails.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ input: NSData, result: inout Data?) -> Bool {
        _forceBridgeFromObjectiveC(input, result: &result)
        return true
    }

    /// `source` is nil only where Objective-C returned nil against its declaration; the value
    /// for it is empty.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSData?) -> Data {
        guard let source else {
            return Data()
        }
        var result: Data?
        _forceBridgeFromObjectiveC(source, result: &result)
        return result!
    }
}

extension NSData: _HasCustomAnyHashableRepresentation {
    /// An NSData as a key is the Data it converts to.
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(Data._unconditionallyBridgeFromObjectiveC(self))
    }
}
