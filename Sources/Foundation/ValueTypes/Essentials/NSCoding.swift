// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSCoding.md D1-D12 and X1-X7. Formatter needs these declarations
// below Foundation. The members using Foundation classes are in Coding/NSCoder.swift.

import ObjectiveC

@objc public protocol NSCoding {
    @objc(initWithCoder:) init?(coder: NSCoder)
    @objc(encodeWithCoder:) func encode(with coder: NSCoder)
}

@objc public protocol NSSecureCoding: NSCoding {
    static var supportsSecureCoding: Bool { get }
}

@available(*, unavailable)
extension NSCoder: @unchecked Sendable {}

@objc(NSCoder)
open class NSCoder: NSObject {
    package var recordedFailure: (any Error)?
    package var returningErrors = false
    private var buffers: [UnsafeMutableRawPointer] = []

    deinit {
        for buffer in buffers { buffer.deallocate() }
    }

    // docs/spec/Foundation/NSCoding.md D4, X1.
    open var allowsKeyedCoding: Bool { false }
    // docs/spec/Foundation/NSCoding.md X7.
    open var requiresSecureCoding: Bool { false }
    // docs/spec/Foundation/NSCoding.md X7.
    open var allowedClasses: Set<AnyHashable>? { nil }
    // docs/spec/Foundation/NSCoding.md X7.
    open var systemVersion: UInt32 { 1000 }
    open var error: (any Error)? { recordedFailure }

    open func version(forClassName className: String) -> Int {
        abstract()
    }

    // D5. A concrete coder must supply its format's primitives.
    private func abstract(_ member: StaticString = #function) -> Never {
        fatalError("NSCoder.\(member) must be overridden by a concrete coder")
    }

    open func encodeRootObject(_ rootObject: Any) { encode(rootObject) }
    open func encodeConditionalObject(_ object: Any?) { encode(object) }
    open func encodeBycopyObject(_ anObject: Any?) { encode(anObject) }
    open func encodeByrefObject(_ anObject: Any?) { encode(anObject) }

    open func encode(_ object: Any?) {
        let bridged = object.map { $0 as AnyObject }
        var reference = bridged.map { Unmanaged.passUnretained($0) }
        withExtendedLifetime(bridged) {
            encodeValue(ofObjCType: "@", at: &reference)
        }
    }

    open func decodeObject() -> Any? {
        var reference: Unmanaged<AnyObject>?
        decodeValue(ofObjCType: "@", at: &reference)
        return reference?.takeUnretainedValue()
    }

    open func encode(_ data: Data) { abstract() }
    open func decodeData() -> Data? { abstract() }

    open func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) { abstract() }

    @available(iOS, introduced: 2.0, deprecated: 27.3)
    open func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) { abstract() }

    open func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer, size: Int) {
        decodeValue(ofObjCType: type, at: data)
    }

    open func encodeArray(ofObjCType type: UnsafePointer<CChar>, count: Int, at array: UnsafeRawPointer) {
        precondition(count > 0)
        encodeValue(ofObjCType: "[\(count)\(String(cString: type))]", at: array)
    }

    open func decodeArray(ofObjCType itemType: UnsafePointer<CChar>, count: Int, at array: UnsafeMutableRawPointer) {
        precondition(count > 0)
        decodeValue(ofObjCType: "[\(count)\(String(cString: itemType))]", at: array)
    }

    open func encodeBytes(_ byteaddr: UnsafeRawPointer?, length: Int) {
        var count = UInt32(length)
        encodeValue(ofObjCType: "I", at: &count)
        if length > 0 { encodeArray(ofObjCType: "c", count: length, at: byteaddr!) }
    }

    open func decodeBytes(withReturnedLength lengthp: UnsafeMutablePointer<Int>) -> UnsafeMutableRawPointer? {
        var count: UInt32 = 0
        decodeValue(ofObjCType: "I", at: &count)
        lengthp.pointee = Int(count)
        guard count != 0 else { return nil }
        let bytes = UnsafeMutableRawPointer.allocate(byteCount: Int(count), alignment: 1)
        buffers.append(bytes)
        decodeArray(ofObjCType: "c", count: Int(count), at: bytes)
        return bytes
    }

    open func containsValue(forKey key: String) -> Bool { abstract() }
    open func encode(_ object: Any?, forKey key: String) { abstract() }
    open func encodeConditionalObject(_ object: Any?, forKey key: String) { abstract() }
    open func encode(_ value: Bool, forKey key: String) { abstract() }
    open func encode(_ value: Double, forKey key: String) { abstract() }
    open func encode(_ value: Float, forKey key: String) { abstract() }
    open func encode(_ value: Int32, forKey key: String) { abstract() }
    open func encode(_ value: Int64, forKey key: String) { abstract() }
    open func encode(_ value: Int, forKey key: String) { encode(Int64(value), forKey: key) }
    open func encodeCInt(_ value: Int32, forKey key: String) { encode(value, forKey: key) }
    open func encodeBytes(_ bytes: UnsafePointer<UInt8>?, length: Int, forKey key: String) { abstract() }

    open func decodeBool(forKey key: String) -> Bool { abstract() }
    open func decodeDouble(forKey key: String) -> Double { abstract() }
    open func decodeFloat(forKey key: String) -> Float { abstract() }
    open func decodeInt32(forKey key: String) -> Int32 { abstract() }
    open func decodeInt64(forKey key: String) -> Int64 { abstract() }
    open func decodeInteger(forKey key: String) -> Int { Int(decodeInt64(forKey: key)) }
    open func decodeCInt(forKey key: String) -> Int32 { decodeInt32(forKey: key) }
    open func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? { abstract() }
    open func decodeObject(forKey key: String) -> Any? { abstract() }

    @nonobjc open func decodeObject(of classes: [AnyClass]?, forKey key: String) -> Any? {
        if requiresSecureCoding { abstract() }
        return decodeObject(forKey: key)
    }

    open func decodeObject<T: NSObject & NSCoding>(of cls: T.Type, forKey key: String) -> T? {
        decodeObject(of: [cls], forKey: key) as? T
    }
}

// Foundation's keyed coders supply the reference types for Essentials' archived attributes.
package protocol KeyedCodingAttributeEncoder {
    func encodedAttributes(_ attributes: [String: Any]) -> Any
}

package protocol KeyedCodingAttributeDecoder {
    func decodedAttributes(_ object: Any?) -> [String: Any]?
}
