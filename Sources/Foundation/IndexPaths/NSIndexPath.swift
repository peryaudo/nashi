// SPDX-License-Identifier: Apache-2.0
// The reference form and Swift bridge described in docs/spec/Foundation/IndexPath.md.

import ObjectiveC
import FoundationEssentials
internal import Synchronization
internal import NashiRuntime

@objc(NSIndexPath)
open class NSIndexPath: NSObject, NSCopying, NSSecureCoding, SharedInstanceInitializable {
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
        self.init(indexes: nil, length: 0)
    }

    @objc(initWithIndexes:length:)
    public convenience init(indexes: UnsafePointer<Int>?, length: Int) {
        precondition(length >= 0 && (length == 0 || indexes != nil), "Invalid index buffer")
        self.init(path: IndexPath(indexes: UnsafeBufferPointer(start: indexes, count: length)))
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
        guard coder.allowsKeyedCoding,
              let data = coder.decodeObject(of: NSData.self, forKey: "NS.indexes"),
              coder.error == nil,
              data.length.isMultiple(of: MemoryLayout<Int64>.size) else {
            if coder.error == nil { coder.failWithError(codingError()) }
            return nil
        }
        let bytes = UnsafeRawBufferPointer(start: data.bytes, count: data.length)
        let indexes = stride(from: 0, to: bytes.count, by: MemoryLayout<Int64>.size).lazy.map { offset in
            Int(Int64(littleEndian: bytes.loadUnaligned(fromByteOffset: offset, as: Int64.self)))
        }
        path = IndexPath(indexes: indexes)
        super.init()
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

    open override var hash: Int { path.hashValue }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    @objc(encodeWithCoder:)
    open func encode(with coder: NSCoder) {
        guard coder.allowsKeyedCoding else { nashiUnimplemented("NSIndexPath.encode(with:)") }
        let indexes = path.map { Int64($0).littleEndian }
        let data = indexes.withUnsafeBytes { NSMutableData(data: Data($0)) }
        coder.encode(data, forKey: "NS.indexes")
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
