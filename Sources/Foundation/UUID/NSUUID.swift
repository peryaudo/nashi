// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsuuid and its member pages
// (docs/spec/Foundation/UUID.md); `_toCustomAnyHashable()` as
// https://github.com/apple/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/UUID.swift
// declares it.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSUUID)
open class NSUUID: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    public override init() {
        nashiUnimplemented("NSUUID.init()")
    }

    @objc(initWithUUIDString:)
    public convenience init?(uuidString string: String) {
        nashiUnimplemented("NSUUID.init(uuidString:)")
    }

    @objc(initWithUUIDBytes:)
    public convenience init(uuidBytes bytes: UnsafePointer<UInt8>?) {
        nashiUnimplemented("NSUUID.init(uuidBytes:)")
    }

    @objc(getUUIDBytes:)
    open func getBytes(_ uuid: UnsafeMutablePointer<UInt8>) {
        nashiUnimplemented("NSUUID.getBytes(_:)")
    }

    @objc(UUIDString)
    open var uuidString: String {
        nashiUnimplemented("NSUUID.uuidString")
    }

    open func compare(_ otherUUID: UUID) -> ComparisonResult {
        nashiUnimplemented("NSUUID.compare(_:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("NSUUID.supportsSecureCoding")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSUUID.init(coder:)")
    }

    @objc(encodeWithCoder:)
    open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSUUID.encode(with:)")
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSUUID.copy(with:)")
    }

    open override func isEqual(_ object: Any?) -> Bool {
        nashiUnimplemented("NSUUID.isEqual(_:)")
    }

    open override var hash: Int {
        nashiUnimplemented("NSUUID.hash")
    }

    open override var description: String {
        nashiUnimplemented("NSUUID.description")
    }
}

extension NSUUID: _HasCustomAnyHashableRepresentation {
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        nashiUnimplemented("NSUUID._toCustomAnyHashable()")
    }
}
