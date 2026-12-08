// SPDX-License-Identifier: Apache-2.0
// What the area Foundation/Data lacks on the Nashi target beside the value type of
// swift-foundation: the two reference classes with the members the area uses, the names of the
// five option sets below `NSData`, the deallocator `virtualMemory`, `Data.init(referencing:)`
// and the conversion between the value and its class. Declared from
// https://developer.apple.com/documentation/foundation/nsdata,
// https://developer.apple.com/documentation/foundation/nsmutabledata,
// https://developer.apple.com/documentation/foundation/data and the pages of the members
// (docs/spec/Foundation/Data.md, "What Nashi declares"). The selectors are those of the
// Objective-C side of the same pages. The members of _ObjectiveCBridgeable have no page: their
// names and types are those of the Foundation overlay as Apple published it (swiftlang/swift,
// swift-5.4-RELEASE, stdlib/public/Darwin/Foundation/Data.swift).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSData)
open class NSData: NSObject, NSCopying, NSMutableCopying {
    @objc(initWithBytes:length:)
    public convenience init(bytes: UnsafeRawPointer?, length: Int) {
        nashiUnimplemented("NSData.init(bytes:length:)")
    }

    @objc(length)
    open var length: Int {
        nashiUnimplemented("NSData.length")
    }

    @objc(bytes)
    open var bytes: UnsafeRawPointer {
        nashiUnimplemented("NSData.bytes")
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSCopying.copy(with:)")
    }

    @objc(mutableCopyWithZone:)
    open func mutableCopy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSMutableCopying.mutableCopy(with:)")
    }
}

extension NSData {
    public typealias ReadingOptions = Data.ReadingOptions
    public typealias WritingOptions = Data.WritingOptions
    public typealias Base64EncodingOptions = Data.Base64EncodingOptions
    public typealias Base64DecodingOptions = Data.Base64DecodingOptions
    public typealias SearchOptions = Data.SearchOptions
}

@objc(NSMutableData)
open class NSMutableData: NSData {
    @objc(replaceBytesInRange:withBytes:)
    open func replaceBytes(in range: NSRange, withBytes bytes: UnsafeRawPointer) {
        nashiUnimplemented("NSMutableData.replaceBytes(in:withBytes:)")
    }

    @objc(appendBytes:length:)
    open func append(_ bytes: UnsafeRawPointer, length: Int) {
        nashiUnimplemented("NSMutableData.append(_:length:)")
    }
}

extension Data.Deallocator {
    public static var virtualMemory: Data.Deallocator {
        nashiUnimplemented("Data.Deallocator.virtualMemory")
    }
}

extension Data: ReferenceConvertible {
    public typealias ReferenceType = NSData

    public init(referencing reference: __shared NSData) {
        nashiUnimplemented("Data.init(referencing:)")
    }
}

extension Data: _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSData {
        nashiUnimplemented("Data._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ input: NSData, result: inout Data?) {
        nashiUnimplemented("Data._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSData, result: inout Data?) -> Bool {
        nashiUnimplemented("Data._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSData?) -> Data {
        nashiUnimplemented("Data._unconditionallyBridgeFromObjectiveC(_:)")
    }
}
