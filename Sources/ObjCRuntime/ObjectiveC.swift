// SPDX-License-Identifier: Apache-2.0
// The Swift half of the module ObjectiveC: the Swift types that stand for Objective-C's
// selector, boolean and zone, the autorelease pool, and the conformances of the root class.
// Declared from
// https://developer.apple.com/documentation/objectivec/selector,
// https://developer.apple.com/documentation/objectivec/objcbool,
// https://developer.apple.com/documentation/objectivec/nszone,
// https://developer.apple.com/documentation/objectivec/autoreleasepool(invoking:) and
// https://developer.apple.com/documentation/objectivec/nsobject-swift.class.

@_exported import ObjectiveC
@_spi(Foundation) import Swift
internal import NashiRuntime

// MARK: - ObjCBool

/// The Objective-C `BOOL` where Swift cannot use `Bool` for it: behind a pointer and in the
/// type of a C function pointer. It is one byte that is zero for false, which reads a `BOOL`
/// of either C type the header may give it (<objc/objc.h>).
@frozen
public struct ObjCBool: ExpressibleByBooleanLiteral, Sendable {
    @usableFromInline
    var _value: Int8

    @_transparent
    public init(_ value: Bool) {
        self._value = value ? 1 : 0
    }

    @_transparent
    public init(booleanLiteral value: Bool) {
        self._value = value ? 1 : 0
    }

    public var boolValue: Bool {
        @_transparent get { _value != 0 }
    }
}

extension ObjCBool: CustomReflectable {
    public var customMirror: Mirror {
        Mirror(reflecting: boolValue)
    }
}

extension ObjCBool: CustomStringConvertible {
    public var description: String {
        boolValue.description
    }
}

// The compiler calls these two by name where a `Bool` crosses into Objective-C as `BOOL`
// and back.
@_transparent
public func _convertBoolToObjCBool(_ value: Bool) -> ObjCBool {
    ObjCBool(value)
}

@_transparent
public func _convertObjCBoolToBool(_ value: ObjCBool) -> Bool {
    value.boolValue
}

// MARK: - Selector

/// The Objective-C `SEL`. The compiler makes `#selector` values by storing the registered
/// selector into the one stored property.
@frozen
public struct Selector: ExpressibleByStringLiteral, @unchecked Sendable {
    var ptr: OpaquePointer

    public init(_ str: String) {
        self = str.withCString { sel_registerName($0) }
    }

    public init(stringLiteral value: String) {
        self = value.withCString { sel_registerName($0) }
    }
}

extension Selector: Equatable, Hashable {
    public static func == (lhs: Selector, rhs: Selector) -> Bool {
        sel_isEqual(lhs, rhs)
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ptr)
    }
}

extension Selector: CustomStringConvertible {
    public var description: String {
        String(cString: sel_getName(self))
    }
}

extension Selector: CustomReflectable {
    public var customMirror: Mirror {
        Mirror(reflecting: String(describing: self))
    }
}

// MARK: - NSZone

/// The Objective-C `NSZone *`: an opaque reference with no documented member.
@frozen
public struct NSZone {
    var pointer: OpaquePointer
}

// MARK: - Autorelease pools

@_silgen_name("objc_autoreleasePoolPush")
internal func _autoreleasePoolPush() -> UnsafeMutableRawPointer?

@_silgen_name("objc_autoreleasePoolPop")
internal func _autoreleasePoolPop(_ pool: UnsafeMutableRawPointer?)

public func autoreleasepool<E, Result: ~Copyable>(invoking body: () throws(E) -> Result) throws(E) -> Result where E: Error {
    let pool = _autoreleasePoolPush()
    defer { _autoreleasePoolPop(pool) }
    return try body()
}

// MARK: - NSObject

extension NSObject: Equatable, Hashable {
    public static func == (lhs: NSObject, rhs: NSObject) -> Bool {
        lhs.isEqual(rhs)
    }

    public var hashValue: Int {
        hash
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(hash)
    }
}

extension NSObject: CVarArg {
    public var _cVarArgEncoding: [Int] {
        _encodeBitsAsWords(self)
    }
}

// Default witnesses live on the protocol so that Swift subclasses can override the imported
// Objective-C properties once Foundation supplies NSString (Foundation/NSObject, S3–S4). Each
// sends the Objective-C message of its name, so that a class answers with its own method, and
// reads the string that comes back with the standard library's own reader of an NSString
// (swiftlang/swift, stdlib/public/core/StringBridge.swift). The root class's methods need
// Foundation (NSObject.m).
extension NSObject: CustomStringConvertible, CustomDebugStringConvertible {}

extension NSObjectProtocol where Self: NSObject {
    @nonobjc
    public var description: String {
        text(answeredTo: "description")
    }

    @nonobjc
    public var debugDescription: String {
        text(answeredTo: "debugDescription")
    }

    private func text(answeredTo name: String) -> String {
        guard let answer = perform(Selector(name)) else { return "" }
        return String(_cocoaString: answer.takeUnretainedValue())
    }
}

@_cdecl("_NashiBundleMetadata_swiftObjectiveC")
@usableFromInline
func nashiObjectiveCBundleMetadata() -> UnsafePointer<UInt8> {
    let metadata: StaticString = "ObjectiveC"
    return metadata.utf8Start
}
