// SPDX-License-Identifier: Apache-2.0
// The value class, from https://developer.apple.com/documentation/foundation/nsvalue and the
// pages of its members, with the answers of the oracle (docs/spec/Foundation/NSNumber.md): a
// copy of the bytes of one item and of the encoding of its type. The selectors are those of the
// Objective-C side of the same pages; the four initializers that Objective-C spells as class
// methods have none because an initializer cannot carry such a selector, and the generic method
// has none because Objective-C cannot express it. `description` is added in NumberSupport.m,
// since Swift cannot override the root class's.

import ObjectiveC
import FoundationEssentials
import CoreGraphics
internal import NashiRuntime

@objc(NSValue)
open class NSValue: NSObject, NSCopying, NSSecureCoding {
    /// The bytes of the item, in memory of this object's own.
    internal let storage: UnsafeMutableRawPointer
    internal let size: Int
    /// The encoding of the item's type: a copy that lives as long as this object, or, for a
    /// number, a string of the program that outlives it.
    internal let encoding: UnsafePointer<CChar>
    private let ownsEncoding: Bool

    private static let storageAlignment = 16
    private static let rangeEncoding = "{_NSRange=QQ}"

    // docs/spec/Foundation/NSCoding.md K5, R5, Y5.
    open class var supportsSecureCoding: Bool { true }

    public required convenience init?(coder: NSCoder) {
        // NSRegularExpression.md R6 records the keyed representation of a boxed range.
        if coder.allowsKeyedCoding && coder.containsValue(forKey: "NS.special") {
            guard coder.decodeInteger(forKey: "NS.special") == 4,
                  let length = coder.decodeObject(of: NSNumber.self, forKey: "NS.rangeval.length"),
                  let location = coder.decodeObject(of: NSNumber.self, forKey: "NS.rangeval.location") else { return nil }
            self.init(range: NSRange(location: location.intValue, length: length.intValue))
            return
        }
        guard let type = coder.decodeObject(of: NSString.self, forKey: "NS.type") as String?,
              let layout = TypeEncoding.layout(of: type), !layout.containsPointer,
              let bytes = coder.decodeObject(of: NSData.self, forKey: "NS.bytes"),
              layout.size == bytes.length, bytes.length > 0 else { return nil }
        self.init(bytes: bytes.bytes, objCType: type)
    }

    open func encode(with coder: NSCoder) {
        // NSRegularExpression.md R6 and NSCoding.md Y10, Y10a.
        if coder.allowsKeyedCoding && strcmp(encoding, NSValue.rangeEncoding) == 0 {
            let range = rangeValue
            coder.encode(4, forKey: "NS.special")
            let length = UInt(bitPattern: range.length)
            let location = UInt(bitPattern: range.location)
            if let archive = coder as? NSKeyedArchiver {
                archive.encodeRangeComponent(length, forKey: "NS.rangeval.length")
                archive.encodeRangeComponent(location, forKey: "NS.rangeval.location")
            } else {
                coder.encode(NSNumber(value: range.length), forKey: "NS.rangeval.length")
                coder.encode(NSNumber(value: range.location), forKey: "NS.rangeval.location")
            }
            return
        }
        let length = TypeEncoding.codingSize(of: encoding)
        coder.encode(String(cString: encoding), forKey: "NS.type")
        coder.encode(NSData(bytes: storage, length: length), forKey: "NS.bytes")
    }

    @objc(initWithBytes:objCType:)
    public init(bytes value: UnsafeRawPointer, objCType type: UnsafePointer<CChar>) {
        guard let layout = TypeEncoding.layout(of: type) else {
            fatalError("NSValue.init(bytes:objCType:): the encoding must be one of a type of constant length")
        }
        size = layout.size
        storage = UnsafeMutableRawPointer.allocate(byteCount: Swift.max(layout.size, 1), alignment: NSValue.storageAlignment)
        storage.copyMemory(from: value, byteCount: layout.size)
        guard let copied = strdup(type) else {
            fatalError("NSValue.init(bytes:objCType:): out of memory")
        }
        encoding = UnsafePointer(copied)
        ownsEncoding = true
        super.init()
    }

    /// A number: the `size` bytes of a scalar and the one character that encodes its type.
    internal init(scalar value: UnsafeRawPointer, size: Int, encoding: StaticString) {
        self.size = size
        storage = UnsafeMutableRawPointer.allocate(byteCount: size, alignment: NSValue.storageAlignment)
        storage.copyMemory(from: value, byteCount: size)
        self.encoding = UnsafeRawPointer(encoding.utf8Start).assumingMemoryBound(to: CChar.self)
        ownsEncoding = false
        super.init()
    }

    deinit {
        storage.deallocate()
        if ownsEncoding {
            free(UnsafeMutablePointer(mutating: encoding))
        }
    }

    public convenience init(_ value: UnsafeRawPointer, withObjCType type: UnsafePointer<CChar>) {
        self.init(bytes: value, objCType: type)
    }

    public convenience init(pointer: UnsafeRawPointer?) {
        var held = pointer
        self.init(bytes: &held, objCType: "^v")
    }

    public convenience init(nonretainedObject anObject: Any?) {
        var held = anObject.map { UnsafeRawPointer(Unmanaged.passUnretained($0 as AnyObject).toOpaque()) }
        self.init(bytes: &held, objCType: "^v")
    }

    public convenience init(range: NSRange) {
        var held = range
        self.init(bytes: &held, objCType: NSValue.rangeEncoding)
    }

    @objc(getValue:)
    open func getValue(_ value: UnsafeMutableRawPointer) {
        value.copyMemory(from: storage, byteCount: size)
    }

    @objc(getValue:size:)
    open func getValue(_ value: UnsafeMutableRawPointer, size: Int) {
        guard size == self.size else {
            fatalError("NSValue.getValue(_:size:): the size must be the size of the type the value holds")
        }
        value.copyMemory(from: storage, byteCount: size)
    }

    @objc
    open var objCType: UnsafePointer<CChar> { encoding }

    @objc
    open var pointerValue: UnsafeMutableRawPointer? {
        guard size == MemoryLayout<UnsafeMutableRawPointer?>.size else {
            fatalError("NSValue.pointerValue: the value must hold an item of the size of a pointer")
        }
        return storage.load(as: UnsafeMutableRawPointer?.self)
    }

    @objc
    open var nonretainedObjectValue: Any? {
        guard size == MemoryLayout<UnsafeMutableRawPointer?>.size else {
            fatalError("NSValue.nonretainedObjectValue: the value must hold an item of the size of a pointer")
        }
        return storage.load(as: UnsafeMutableRawPointer?.self).map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
    }

    @objc
    open var rangeValue: NSRange {
        guard size == MemoryLayout<NSRange>.size else {
            fatalError("NSValue.rangeValue: the value must hold an item of the size of a range")
        }
        return storage.load(as: NSRange.self)
    }

    // The getter reads the rectangle-sized bytes, regardless of the encoding name.
    // docs/spec/Foundation/NSNumber.md, First app inventory follow-up.
    @objc(CGRectValue)
    open var cgRectValue: CGRect {
        var rect = CGRect.zero
        getValue(&rect, size: MemoryLayout<CGRect>.size)
        return rect
    }

    /// The type and the contents are compared, as the page says: the two encodings character
    /// for character, and the bytes.
    @objc(isEqualToValue:)
    @discardableResult
    open func isEqual(to value: NSValue) -> Bool {
        size == value.size && strcmp(encoding, value.encoding) == 0 && memcmp(storage, value.storage, size) == 0
    }

    /// The item as a `StoredType` when that type has the size of the item, whatever type the
    /// encoding names.
    public func value<StoredType>(of type: StoredType.Type) -> StoredType? {
        guard MemoryLayout<StoredType>.size == size, MemoryLayout<StoredType>.alignment <= NSValue.storageAlignment, _isPOD(StoredType.self) else {
            return nil
        }
        return storage.load(as: StoredType.self)
    }

    /// A value is immutable, and its copy is the value itself.
    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let value = object as? NSValue else {
            return false
        }
        return isEqual(to: value)
    }

    /// Made of the bytes alone, so that two values that are equal have one hash.
    open override var hash: Int {
        var hash: UInt = 14_695_981_039_346_656_037
        for byte in UnsafeRawBufferPointer(start: storage, count: size) {
            hash = (hash ^ UInt(byte)) &* 1_099_511_628_211
        }
        return Int(bitPattern: hash)
    }

    /// The text of `description`: a range as its two numbers, any other item as its length
    /// and its bytes in base 16.
    internal func describe() -> String {
        if strcmp(encoding, NSValue.rangeEncoding) == 0 {
            let range = storage.load(as: NSRange.self)
            return "NSRange: {\(range.location), \(range.length)}"
        }
        var digits = ""
        for byte in UnsafeRawBufferPointer(start: storage, count: size) {
            digits += byte < 16 ? "0" + String(byte, radix: 16) : String(byte, radix: 16)
        }
        return "{length = \(size), bytes = 0x\(digits)}"
    }
}

@_cdecl("_NashiValueDescription")
internal func valueDescription(_ value: NSValue) -> NSString {
    value.describe()._bridgeToObjectiveC()
}
