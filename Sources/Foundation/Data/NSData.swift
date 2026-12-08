// SPDX-License-Identifier: Apache-2.0
// What the area Foundation/Data needs on the Nashi target beside the value type of
// swift-foundation: the two reference classes with the members the area uses, the names of the
// five option sets below `NSData`, the deallocator `virtualMemory`, `Data.init(referencing:)`
// and the conversion between the value and its class. Declared from
// https://developer.apple.com/documentation/foundation/nsdata,
// https://developer.apple.com/documentation/foundation/nsmutabledata,
// https://developer.apple.com/documentation/foundation/data and the pages of the members
// (docs/spec/Foundation/Data.md, "What Nashi declares"). The selectors are those of the
// Objective-C side of the same pages. The conversion and `init(referencing:)` are adapted from
// swiftlang/swift-foundation, Sources/FoundationEssentials/Data/Data+Bridging.swift (the vendored
// release), and from the Foundation overlay as Apple published it (swiftlang/swift,
// swift-5.4-RELEASE, stdlib/public/Darwin/Foundation/Data.swift); the members of
// _ObjectiveCBridgeable have no page and take their names and types from the overlay.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSData)
open class NSData: NSObject, NSCopying, NSMutableCopying {
    /// The bytes an instance of the two classes owns, allocated with malloc; nil while it has none.
    fileprivate var contents: UnsafeMutableRawPointer?
    fileprivate var count = 0

    public override init() {
        super.init()
    }

    @objc(initWithBytes:length:)
    public init(bytes: UnsafeRawPointer?, length: Int) {
        precondition(length >= 0, "NSData.init(bytes:length:): the length is negative")
        precondition(bytes != nil || length == 0, "NSData.init(bytes:length:): no bytes for a length above 0")
        super.init()
        replace(at: 0, removing: count, with: bytes, count: length)
    }

    deinit {
        free(contents)
    }

    @objc(length)
    open var length: Int {
        count
    }

    /// The page says the pointer is nil for an empty object, under a declaration that is not
    /// optional; an object that holds no bytes answers the null address (memo, N1).
    @objc(bytes)
    open var bytes: UnsafeRawPointer {
        unsafeBitCast(UnsafeRawPointer(contents), to: UnsafeRawPointer.self)
    }

    /// An immutable object is its own copy.
    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    @objc(mutableCopyWithZone:)
    open func mutableCopy(with zone: NSZone? = nil) -> Any {
        NSMutableData(bytes: length == 0 ? nil : bytes, length: length)
    }

    /// Equal to any NSData, of either class, or Data with the same bytes (memo, N16).
    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSData else {
            return false
        }
        if other === self {
            return true
        }
        let length = self.length
        return other.length == length && (length == 0 || memcmp(bytes, other.bytes, length) == 0)
    }

    /// The ELF hash of at most the first 80 bytes, without the length (memo, N17).
    open override var hash: Int {
        var hash: UInt32 = 0
        for byte in UnsafeRawBufferPointer(start: length == 0 ? nil : bytes, count: Swift.min(length, 80)) {
            hash = (hash << 4) &+ UInt32(byte)
            let high = hash & 0xF000_0000
            hash ^= high >> 24
            hash &= ~high
        }
        return Int(hash)
    }

    /// Puts `newCount` bytes from `source` in place of the `removed` bytes at `location`, which
    /// the callers keep inside the contents. A mutable object always has an allocation.
    fileprivate func replace(at location: Int, removing removed: Int, with source: UnsafeRawPointer?, count newCount: Int) {
        let (total, overflow) = (count - removed).addingReportingOverflow(newCount)
        precondition(!overflow, "the length of an NSData is too large")
        var staged: UnsafeMutableRawPointer?
        if let source, let contents, newCount > 0, source >= UnsafeRawPointer(contents), source < UnsafeRawPointer(contents + count) {
            staged = malloc(newCount)
            staged!.copyMemory(from: source, byteCount: newCount)
        }
        defer { free(staged) }
        let from = staged.map { UnsafeRawPointer($0) } ?? source
        let tail = count - location - removed
        let keepsAllocation = self is NSMutableData
        if total > count || (contents == nil && keepsAllocation) {
            guard let grown = realloc(contents, Swift.max(total, 1)) else {
                fatalError("NSData: out of memory for \(total) bytes")
            }
            contents = grown
        }
        if let contents {
            if tail > 0 {
                memmove(contents + location + newCount, contents + location + removed, tail)
            }
            if newCount > 0 {
                (contents + location).copyMemory(from: from!, byteCount: newCount)
            }
        }
        count = total
    }
}

extension NSData {
    public typealias ReadingOptions = Data.ReadingOptions
    public typealias WritingOptions = Data.WritingOptions
    public typealias Base64EncodingOptions = Data.Base64EncodingOptions
    public typealias Base64DecodingOptions = Data.Base64DecodingOptions
    public typealias SearchOptions = Data.SearchOptions
}

extension NSData: _HasCustomAnyHashableRepresentation {
    /// An NSData as a key is the Data it converts to, as in the overlay.
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(Data._unconditionallyBridgeFromObjectiveC(self))
    }
}

@objc(NSMutableData)
open class NSMutableData: NSData {
    /// An empty mutable object has an allocation, so its `bytes` is not null (memo, N1).
    public override init() {
        super.init()
        replace(at: 0, removing: 0, with: nil, count: 0)
    }

    @objc(initWithBytes:length:)
    public override init(bytes: UnsafeRawPointer?, length: Int) {
        super.init(bytes: bytes, length: length)
    }

    /// The bytes of the range are replaced by as many from `bytes`; a range that ends past the
    /// end lengthens the object, and one that starts past the end is the exception the page names.
    @objc(replaceBytesInRange:withBytes:)
    open func replaceBytes(in range: NSRange, withBytes bytes: UnsafeRawPointer) {
        let location = range.location, length = range.length
        guard location >= 0, length >= 0, location <= count else {
            fatalError("NSRangeException: -[NSMutableData replaceBytesInRange:withBytes:]: range {\(location), \(length)} exceeds data length \(count)")
        }
        replace(at: location, removing: Swift.min(length, count - location), with: bytes, count: length)
    }

    @objc(appendBytes:length:)
    open func append(_ bytes: UnsafeRawPointer, length: Int) {
        precondition(length >= 0, "NSMutableData.append(_:length:): the length is negative")
        replace(at: count, removing: 0, with: bytes, count: length)
    }

    /// A copy of a mutable object is an immutable one with its own bytes.
    @objc(copyWithZone:)
    open override func copy(with zone: NSZone? = nil) -> Any {
        NSData(bytes: count == 0 ? nil : bytes, length: count)
    }
}

/// The object a Data that is not held inline converts to: it holds the value, and with it the
/// value's storage, and answers with the bytes of the value's range (Data+Bridging.swift).
internal final class __NSSwiftData: NSData {
    let value: Data
    let storage: Data._BridgedStorage

    init(value: Data, storage: Data._BridgedStorage) {
        self.value = value
        self.storage = storage
        super.init()
    }

    override var length: Int {
        storage.range.count
    }

    override var bytes: UnsafeRawPointer {
        storage.base!.advanced(by: storage.range.lowerBound)
    }

    /// Itself, unless the storage was made with the deallocator `.none`.
    override func copy(with zone: NSZone? = nil) -> Any {
        storage.copyWillRetain ? self : NSData(bytes: bytes, length: length)
    }
}

extension Data.Deallocator {
    /// The memory of the Mach virtual-memory calls, which the target does not have: the value
    /// exists, and giving memory back with it is not implemented.
    public static var virtualMemory: Data.Deallocator {
        .custom { _, _ in
            nashiUnimplemented("Data.Deallocator.virtualMemory")
        }
    }
}

extension Data: ReferenceConvertible {
    public typealias ReferenceType = NSData

    /// Holds a copy of the reference (its `copy()`), whose bytes the value reads until a change
    /// copies them.
    public init(referencing reference: __shared NSData) {
        let length = reference.length
        guard length > 0 else {
            self.init()
            return
        }
        let held = reference.copy() as! NSData
        self.init(_referencing: held.bytes, count: length, owner: held)
    }
}

extension Data: _ObjectiveCBridgeable {
    /// Shared by every empty value, as the framework's empty NSData is.
    private static let emptyReference = NSData()

    public func _bridgeToObjectiveC() -> NSData {
        if isEmpty {
            return Data.emptyReference
        }
        if let storage = _bridgedStorage {
            return __NSSwiftData(value: self, storage: storage)
        }
        return withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
    }

    /// The object of a value takes the value back when its range starts at 0 and a copy of the
    /// bytes otherwise, so that the result starts at index 0; any other object is referenced.
    public static func _forceBridgeFromObjectiveC(_ input: NSData, result: inout Data?) {
        if let swift = input as? __NSSwiftData {
            result = swift.storage.range.lowerBound == 0 ? swift.value : Data(swift.value)
        } else {
            result = Data(referencing: input)
        }
    }

    /// Every NSData is a Data, so the conversion never fails.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ input: NSData, result: inout Data?) -> Bool {
        _forceBridgeFromObjectiveC(input, result: &result)
        return true
    }

    /// `source` is nil only where Objective-C returned nil against its declaration; the overlay
    /// answers with the empty value.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSData?) -> Data {
        guard let source else {
            return Data()
        }
        var result: Data?
        _forceBridgeFromObjectiveC(source, result: &result)
        return result!
    }
}
