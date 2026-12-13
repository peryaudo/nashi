// SPDX-License-Identifier: Apache-2.0
// The reference form and Swift bridge described in docs/spec/Foundation/IndexPath.md.

import ObjectiveC
import FoundationEssentials
internal import Synchronization
internal import NashiRuntime

@objc(NSIndexPath)
open class NSIndexPath: NSObject, NSCopying, NSSecureCoding, SharedInstanceInitializable, @unchecked Sendable {
    private let path: IndexPath

    private final class WeakPath {
        weak var object: NSIndexPath?

        init(_ object: NSIndexPath) {
            self.object = object
        }
    }

    private static let sharedPaths = Mutex<[IndexPath: WeakPath]>([:])

    // Subclasses in other modules need this initializer to inherit the convenience initializers.
    @usableFromInline
    // Optimized super.init dispatch can reenter the convenience initializer on a subclass.
    @_optimize(none)
    internal init(storage path: IndexPath) {
        self.path = path
        super.init()
    }

    public override convenience init() {
        self.init(path: IndexPath())
    }

    @objc(initWithIndexes:length:)
    public init(indexes: UnsafePointer<Int>?, length: Int) {
        precondition(length >= 0 && (length == 0 || indexes != nil), "Invalid index buffer")
        path = IndexPath(indexes: UnsafeBufferPointer(start: indexes, count: length))
        super.init()
    }

    fileprivate convenience init(path: IndexPath) {
        if Self.self == NSIndexPath.self {
            let shared = NSIndexPath.sharedPaths.withLock { paths in
                if let existing = paths[path]?.object { return existing }
                if paths.count == paths.capacity {
                    paths = paths.filter { $0.value.object != nil }
                }
                let object = NSIndexPath(storage: path)
                paths[path] = WeakPath(object)
                return object
            }
            self.init(shared: unsafeDowncast(shared, to: Self.self))
        } else {
            self.init(storage: path)
        }
    }

    @objc(initWithIndex:)
    public convenience init(index: Int) {
        self.init(path: IndexPath(index: index))
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        guard Self.self == NSIndexPath.self, coder.allowsKeyedCoding,
              let decoded = Self.decodePath(with: coder), coder.error == nil else {
            if coder.error == nil { coder.failWithError(codingError()) }
            return nil
        }
        path = decoded
        super.init()
    }

    private static func decodePath(with coder: NSCoder) -> IndexPath? {
        // Read archives written by Nashi before it adopted the oracle layout.
        if !coder.containsValue(forKey: "NSIndexPathLength") {
            guard let data = coder.decodeObject(of: NSData.self, forKey: "NS.indexes"),
                  data.length.isMultiple(of: MemoryLayout<Int64>.size) else { return nil }
            let bytes = UnsafeRawBufferPointer(start: data.bytes, count: data.length)
            let indexes = stride(from: 0, to: bytes.count, by: MemoryLayout<Int64>.size).lazy.map { offset in
                Int(Int64(littleEndian: bytes.loadUnaligned(fromByteOffset: offset, as: Int64.self)))
            }
            return IndexPath(indexes: indexes)
        }

        let count = coder.decodeInteger(forKey: "NSIndexPathLength")
        guard coder.error == nil, count >= 0 else { return nil }
        switch count {
        case 0:
            return IndexPath()
        case 1:
            guard coder.containsValue(forKey: "NSIndexPathValue") else { return nil }
            return IndexPath(index: coder.decodeInteger(forKey: "NSIndexPathValue"))
        default:
            guard let data = coder.decodeObject(of: NSData.self, forKey: "NSIndexPathData"),
                  count <= data.length else { return nil }
            let bytes = UnsafeRawBufferPointer(start: data.bytes, count: data.length)
            var indexes = [Int]()
            var offset = 0
            for _ in 0..<count {
                var value: UInt = 0
                for shift in stride(from: 0, to: UInt.bitWidth, by: 7) {
                    guard offset < bytes.count else { return nil }
                    let byte = bytes[offset]
                    offset += 1
                    let payload = UInt(byte & 0x7f)
                    guard payload <= UInt.max >> shift else { return nil }
                    value |= payload << shift
                    if byte & 0x80 == 0 {
                        indexes.append(Int(bitPattern: value))
                        break
                    }
                    guard shift + 7 < UInt.bitWidth else { return nil }
                }
            }
            guard offset == bytes.count else { return nil }
            return IndexPath(indexes: indexes)
        }
    }

    @objc open var length: Int {
        path.count
    }

    open func adding(_ index: Int) -> IndexPath {
        path.appending(index)
    }

    open func removingLastIndex() -> IndexPath {
        path.dropLast()
    }

    open func compare(_ otherObject: IndexPath) -> ComparisonResult {
        // U20 observes the unsigned ordering of the Objective-C indexes.
        for (left, right) in zip(path, otherObject) where left != right {
            return UInt(bitPattern: left) < UInt(bitPattern: right) ? .orderedAscending : .orderedDescending
        }
        if path.count == otherObject.count { return .orderedSame }
        return path.count < otherObject.count ? .orderedAscending : .orderedDescending
    }

    @objc(indexAtPosition:)
    open func index(atPosition position: Int) -> Int {
        position >= 0 && position < path.count ? path[position] : NSNotFound
    }

    open func getIndexes(_ indexes: UnsafeMutablePointer<Int>, range positionRange: NSRange) {
        let start = positionRange.location
        let count = positionRange.length
        precondition(start >= 0 && start <= path.count && count >= 0 && count <= path.count - start,
                     "Index path range out of bounds")
        for offset in 0..<count {
            indexes[offset] = path[start + offset]
        }
    }

    @available(iOS, introduced: 2.0, deprecated: 27.3)
    @objc(getIndexes:)
    open func getIndexes(_ indexes: UnsafeMutablePointer<Int>) {
        getIndexes(indexes, range: NSRange(location: 0, length: length))
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSIndexPath else { return false }
        return path == other.path
    }

    open override var hash: Int {
        // The compact hash packs the length tag and consecutive 13-bit indexes.
        let lengthBits = 8
        let indexBits = 13
        let indexLimit = 1 << indexBits
        if path.count <= (Int.bitWidth - lengthBits) / indexBits,
           path.allSatisfy({ (0..<indexLimit).contains($0) }) {
            var result = (path.count << 3) | 6
            for (position, index) in path.enumerated() {
                result |= index << (lengthBits + position * indexBits)
            }
            return result
        }

        return path.count &+ ((path.first ?? 0) << 8) &+ ((path.last ?? 0) << 36)
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    @objc(encodeWithCoder:)
    open func encode(with coder: NSCoder) {
        guard coder.allowsKeyedCoding else { nashiUnimplemented("NSIndexPath.encode(with:)") }
        // U29: inherited encoding rejects secure keyed archives of subclasses.
        if let archiver = coder as? NSKeyedArchiver, archiver.requiresSecureCoding,
           type(of: self) != NSIndexPath.self {
            archiver.rejectInvalidCodingValue()
            return
        }
        coder.encode(path.count, forKey: "NSIndexPathLength")
        switch path.count {
        case 0:
            break
        case 1:
            coder.encode(path[0], forKey: "NSIndexPathValue")
        default:
            var bytes = Data()
            for index in path {
                var value = UInt(bitPattern: index)
                while value >= 0x80 {
                    bytes.append(UInt8(truncatingIfNeeded: value) | 0x80)
                    value >>= 7
                }
                bytes.append(UInt8(value))
            }
            coder.encode(NSMutableData(data: bytes), forKey: "NSIndexPathData")
        }
    }

    open class var supportsSecureCoding: Bool { true }
}

extension NSIndexPath: _HasCustomAnyHashableRepresentation {
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(IndexPath._unconditionallyBridgeFromObjectiveC(self))
    }
}

extension IndexPath: ReferenceConvertible {
    public typealias ReferenceType = NSIndexPath
}

extension IndexPath: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSIndexPath

    public func _bridgeToObjectiveC() -> NSIndexPath {
        NSIndexPath(path: self)
    }

    public static func _forceBridgeFromObjectiveC(_ x: NSIndexPath, result: inout IndexPath?) {
        result = _unconditionallyBridgeFromObjectiveC(x)
    }

    public static func _conditionallyBridgeFromObjectiveC(_ x: NSIndexPath, result: inout IndexPath?) -> Bool {
        _forceBridgeFromObjectiveC(x, result: &result)
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSIndexPath?) -> IndexPath {
        guard let source else { return IndexPath() }
        return IndexPath(indexes: (0..<source.length).lazy.map { source.index(atPosition: $0) })
    }
}
