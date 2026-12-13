// SPDX-License-Identifier: Apache-2.0
// The reference form and Swift bridge described in docs/spec/Foundation/IndexPath.md.

import ObjectiveC
import FoundationEssentials
internal import Synchronization
internal import NashiRuntime

private final class WeakIndexPath {
    weak var object: NSIndexPath?

    init(_ object: NSIndexPath) {
        self.object = object
    }
}

private let sharedIndexPaths = Mutex<[IndexPath: WeakIndexPath]>([:])

@_cdecl("_NashiShareIndexPath")
internal func shareIndexPath(_ object: NSIndexPath, _ indexes: UnsafePointer<Int>?, _ length: Int) -> NSIndexPath {
    let path = IndexPath(indexes: UnsafeBufferPointer(start: indexes, count: length))
    return sharedIndexPaths.withLock { paths in
        if let existing = paths[path]?.object { return existing }
        if paths.count == paths.capacity {
            paths = paths.filter { $0.value.object != nil }
        }
        paths[path] = WeakIndexPath(object)
        return object
    }
}

@_cdecl("_NashiDecodeIndexPath")
internal func decodeIndexPath(
    _ object: NSIndexPath,
    _ coder: NSCoder,
    _ store: @convention(c) (NSIndexPath, UnsafePointer<Int>?, Int) -> Void
) -> Bool {
    guard type(of: object) == NSIndexPath.self, coder.allowsKeyedCoding,
          let decoded = decodePath(with: coder), coder.error == nil else {
        if coder.error == nil { coder.failWithError(codingError()) }
        return false
    }
    Array(decoded).withUnsafeBufferPointer { buffer in
        store(object, buffer.baseAddress, buffer.count)
    }
    return true
}

private func decodePath(with coder: NSCoder) -> IndexPath? {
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

extension NSIndexPath: @unchecked Sendable {}

@_cdecl("_NashiIndexPathDescription")
internal func indexPathDescription(
    _ prefix: NSString, _ indexes: UnsafePointer<Int>?, _ length: Int
) -> NSString {
    let path = UnsafeBufferPointer(start: indexes, count: length)
    let nodes = path.lazy.map { String($0) }.joined(separator: " - ")
    return "\(prefix as String) {length = \(length), path = \(nodes)}"._bridgeToObjectiveC()
}

extension NSIndexPath {
    private var path: IndexPath {
        IndexPath._unconditionallyBridgeFromObjectiveC(self)
    }

    @objc(indexPathByAddingIndex:) open func adding(_ index: Int) -> IndexPath {
        path.appending(index)
    }

    @objc(indexPathByRemovingLastIndex) open func removingLastIndex() -> IndexPath {
        path.dropLast()
    }

    @objc(compare:) open func compare(_ otherObject: IndexPath) -> ComparisonResult {
        let path = self.path
        // U20 observes the unsigned ordering of the Objective-C indexes.
        for (left, right) in zip(path, otherObject) where left != right {
            return UInt(bitPattern: left) < UInt(bitPattern: right) ? .orderedAscending : .orderedDescending
        }
        if path.count == otherObject.count { return .orderedSame }
        return path.count < otherObject.count ? .orderedAscending : .orderedDescending
    }
}

@_cdecl("_NashiIndexPathHash")
internal func indexPathHash(_ indexes: UnsafePointer<Int>?, _ length: Int) -> Int {
    let path = UnsafeBufferPointer(start: indexes, count: length)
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

extension NSIndexPath: NSSecureCoding {}

@_cdecl("_NashiEncodeIndexPath")
internal func encodeIndexPath(_ object: NSIndexPath, _ coder: NSCoder, _ indexes: UnsafePointer<Int>?, _ length: Int) {
    guard coder.allowsKeyedCoding else { nashiUnimplemented("NSIndexPath.encode(with:)") }
    // U29: inherited encoding rejects secure keyed archives of subclasses.
    if let archiver = coder as? NSKeyedArchiver, archiver.requiresSecureCoding,
       type(of: object) != NSIndexPath.self {
        archiver.rejectInvalidCodingValue()
        return
    }
    let path = UnsafeBufferPointer(start: indexes, count: length)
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
        Array(self).withUnsafeBufferPointer { buffer in
            NSIndexPath(indexes: buffer.baseAddress, length: buffer.count)
        }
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
