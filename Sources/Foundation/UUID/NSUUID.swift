// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsuuid and its member pages
// (docs/spec/Foundation/UUID.md); `_toCustomAnyHashable()` as
// https://github.com/apple/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/UUID.swift
// declares it.

import ObjectiveC
import FoundationEssentials

@objc(NSUUID)
open class NSUUID: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    private static let byteCount = MemoryLayout<FoundationEssentials.uuid_t>.size
    private static let archiveKey = "NS.uuidbytes"
    private static let zero = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0))
    private let storage: UUID

    public override init() {
        storage = UUID()
        super.init()
        selectConcreteClass()
    }

    internal init(value: UUID) {
        storage = value
        super.init()
        selectConcreteClass()
    }

    // O6 and C3 in the UUID memo.
    private func selectConcreteClass() {
        if type(of: self) == NSUUID.self {
            object_setClass(self, ConcreteUUID.self)
        }
    }

    @objc(initWithUUIDString:)
    public init?(uuidString string: String) {
        guard let value = UUID(uuidString: string) else { return nil }
        storage = value
        super.init()
        // X5 records that the inherited string initializer returns nil for a subclass.
        guard type(of: self) == NSUUID.self else { return nil }
        selectConcreteClass()
    }

    private static func value(at bytes: UnsafePointer<UInt8>) -> UUID {
        UUID(uuid: UnsafeRawPointer(bytes).loadUnaligned(as: FoundationEssentials.uuid_t.self))
    }

    @objc(initWithUUIDBytes:)
    public convenience init(uuidBytes bytes: UnsafePointer<UInt8>?) {
        self.init(value: bytes.map(NSUUID.value(at:)) ?? NSUUID.zero)
    }

    @objc(getUUIDBytes:)
    open func getBytes(_ uuid: UnsafeMutablePointer<UInt8>) {
        withUnsafeBytes(of: storage.uuid) { bytes in
            UnsafeMutableRawPointer(uuid).copyMemory(from: bytes.baseAddress!, byteCount: bytes.count)
        }
    }

    @objc(UUIDString)
    open var uuidString: String { storage.uuidString }

    internal var bridgedValue: UUID {
        var bytes = NSUUID.zero.uuid
        withUnsafeMutableBytes(of: &bytes) { buffer in
            getBytes(buffer.baseAddress!.assumingMemoryBound(to: UInt8.self))
        }
        return UUID(uuid: bytes)
    }

    open func compare(_ otherUUID: UUID) -> ComparisonResult {
        let value = bridgedValue
        let ascending = value < otherUUID
        let descending = otherUUID < value
        return ComparisonResult(rawValue: (descending ? 1 : 0) - (ascending ? 1 : 0))!
    }

    open class var supportsSecureCoding: Bool { true }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        var count = 0
        let allowsKeyedCoding = coder.allowsKeyedCoding
        let decodedBytes = coder.decodeBytes(forKey: NSUUID.archiveKey, returnedLength: &count)
        // The UUID memo records process termination for a non-keyed coder with no bytes.
        if !allowsKeyedCoding && decodedBytes == nil {
            fatalError("NSInvalidUnarchiveOperationException: NSUUID requires keyed coding")
        }
        guard allowsKeyedCoding, let bytes = decodedBytes,
              count == NSUUID.byteCount else { return nil }
        storage = NSUUID.value(at: bytes)
        super.init()
        // X5 records that the inherited coder initializer returns nil for a subclass.
        guard type(of: self) == NSUUID.self else { return nil }
        selectConcreteClass()
    }

    @objc(encodeWithCoder:)
    open func encode(with coder: NSCoder) {
        withUnsafeBytes(of: storage.uuid) { bytes in
            let buffer = bytes.bindMemory(to: UInt8.self)
            coder.encodeBytes(buffer.baseAddress, length: buffer.count, forKey: NSUUID.archiveKey)
        }
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any { self }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UUID else { return false }
        return bridgedValue == other
    }

    open override var hash: Int { bridgedValue.hashValue }

    open override var description: String { uuidString }

    open override var debugDescription: String {
        let address = UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque())
        return "<\(NSStringFromClass(type(of: self))) 0x\(String(address, radix: 16))> \(uuidString)"
    }
}

@objc(__NSConcreteUUID)
internal final class ConcreteUUID: NSUUID, @unchecked Sendable {}

extension NSUUID: _HasCustomAnyHashableRepresentation {
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(bridgedValue)
    }
}
