// SPDX-License-Identifier: Apache-2.0
// NSIndexPath, and the conformance of swift-foundation's IndexPath to ReferenceConvertible with its
// bridge (docs/spec/Foundation/IndexPath.md).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSIndexPath)
open class NSIndexPath: NSObject, NSCopying, NSSecureCoding {
    public override init() {
        nashiUnimplemented("NSIndexPath.init()")
    }

    @objc(initWithIndexes:length:)
    public init(indexes: UnsafePointer<Int>?, length: Int) {
        nashiUnimplemented("NSIndexPath.init(indexes:length:)")
    }

    @objc(initWithIndex:)
    public convenience init(index: Int) {
        nashiUnimplemented("NSIndexPath.init(index:)")
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSIndexPath.init(coder:)")
    }

    @objc open var length: Int {
        nashiUnimplemented("NSIndexPath.length")
    }

    open func adding(_ index: Int) -> IndexPath {
        nashiUnimplemented("NSIndexPath.adding(_:)")
    }

    open func removingLastIndex() -> IndexPath {
        nashiUnimplemented("NSIndexPath.removingLastIndex()")
    }

    open func compare(_ otherObject: IndexPath) -> ComparisonResult {
        nashiUnimplemented("NSIndexPath.compare(_:)")
    }

    @objc(indexAtPosition:)
    open func index(atPosition position: Int) -> Int {
        nashiUnimplemented("NSIndexPath.index(atPosition:)")
    }

    open func getIndexes(_ indexes: UnsafeMutablePointer<Int>, range positionRange: NSRange) {
        nashiUnimplemented("NSIndexPath.getIndexes(_:range:)")
    }

    @available(iOS, introduced: 2.0, deprecated: 27.3)
    @objc(getIndexes:)
    open func getIndexes(_ indexes: UnsafeMutablePointer<Int>) {
        nashiUnimplemented("NSIndexPath.getIndexes(_:)")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSIndexPath.copy(with:)")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSIndexPath.encode(with:)")
    }

    public class var supportsSecureCoding: Bool {
        nashiUnimplemented("NSIndexPath.supportsSecureCoding")
    }
}

extension NSIndexPath: _HasCustomAnyHashableRepresentation {
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        nashiUnimplemented("NSIndexPath._toCustomAnyHashable()")
    }
}

extension IndexPath: ReferenceConvertible {
    public typealias ReferenceType = NSIndexPath
}

extension IndexPath: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSIndexPath

    public func _bridgeToObjectiveC() -> NSIndexPath {
        nashiUnimplemented("IndexPath._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ x: NSIndexPath, result: inout IndexPath?) {
        nashiUnimplemented("IndexPath._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ x: NSIndexPath, result: inout IndexPath?) -> Bool {
        nashiUnimplemented("IndexPath._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSIndexPath?) -> IndexPath {
        nashiUnimplemented("IndexPath._unconditionallyBridgeFromObjectiveC(_:)")
    }
}
