// SPDX-License-Identifier: Apache-2.0
// The reference form and Swift bridge described in docs/spec/Foundation/IndexPath.md.
// The non-public bridge and custom AnyHashable members come from Apple's
// swift-foundation repository, Sources/FoundationEssentials/IndexPath.swift.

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

private let sharedIndexPaths = Mutex<[Int: WeakIndexPath]>([:])

@_cdecl("_NashiShareIndexPath")
internal func shareIndexPath(_ object: NSIndexPath, _ indexes: UnsafePointer<Int>?, _ length: Int) -> NSIndexPath {
    let path = UnsafeBufferPointer(start: indexes, count: length)
    guard let key = compactIndexPathHash(path) else { return object }
    return sharedIndexPaths.withLock { paths in
        if let existing = paths[key]?.object { return existing }
        if paths.count == paths.capacity {
            paths = paths.filter { $0.value.object != nil }
        }
        paths[key] = WeakIndexPath(object)
        return object
    }
}

@_cdecl("_NashiDecodeIndexPath")
internal func decodeIndexPath(
    _ object: NSIndexPath,
    _ coder: NSCoder,
    _ permitsCoding: Bool,
    _ store: @convention(c) (NSIndexPath, UnsafePointer<Int>?, Int) -> Void
) -> Bool {
    guard coder.allowsKeyedCoding else { nashiUnimplemented("NSIndexPath.init(coder:)") }
    guard !coder.requiresSecureCoding || permitsCoding,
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
    guard coder.containsValue(forKey: "NSIndexPathLength") else { return nil }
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
        var value: UInt = 0
        var shift = 0
        for byte in bytes {
            value |= UInt(byte & 0x7f) << shift
            if byte & 0x80 == 0 {
                guard indexes.count < count else { return nil }
                indexes.append(Int(bitPattern: value))
                value = 0
                shift = 0
            } else {
                shift = min(shift + 7, UInt.bitWidth)
            }
        }
        guard indexes.count == count else { return nil }
        return IndexPath(indexes: indexes)
    }
}

extension NSIndexPath: @unchecked Sendable {}

@_cdecl("_NashiIndexPathDescription")
internal func indexPathDescription(
    _ prefix: NSString, _ indexes: UnsafePointer<Int>?, _ length: Int
) -> NSString {
    let path = UnsafeBufferPointer(start: indexes, count: length)
    let nodes = path.lazy.map { String(UInt(bitPattern: $0)) }.joined(separator: " - ")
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
    return compactIndexPathHash(path) ?? (path.count &+ ((path.first ?? 0) << 8) &+ ((path.last ?? 0) << 36))
}

private func compactIndexPathHash(_ path: UnsafeBufferPointer<Int>) -> Int? {
    // The compact hash packs the length tag and consecutive 13-bit indexes.
    let lengthBits = 8
    let indexBits = 13
    let indexLimit = 1 << indexBits
    guard path.count <= (Int.bitWidth - lengthBits) / indexBits,
          path.allSatisfy({ (0..<indexLimit).contains($0) }) else { return nil }
    var result = (path.count << 3) | 6
    for (position, index) in path.enumerated() {
        result |= index << (lengthBits + position * indexBits)
    }
    return result
}

extension NSIndexPath: NSSecureCoding {}

@_cdecl("_NashiEncodeIndexPath")
internal func encodeIndexPath(
    _ coder: NSCoder, _ permitsCoding: Bool, _ indexes: UnsafePointer<Int>?, _ length: Int
) {
    guard coder.allowsKeyedCoding else { nashiUnimplemented("NSIndexPath.encode(with:)") }
    // U29 and U38 distinguish inherited support from an explicit override.
    if let archiver = coder as? NSKeyedArchiver, archiver.requiresSecureCoding, !permitsCoding {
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
