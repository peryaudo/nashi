// SPDX-License-Identifier: Apache-2.0
// The conversions between IndexSet and NSIndexSet in both directions and the AnyHashable form
// of an NSIndexSet (docs/spec/Foundation/NSIndexSet.md, D29, D30, B1 to B11). The requirements
// of _ObjectiveCBridgeable have no page: their names and types are those of the Foundation
// overlay as Apple published it (swiftlang/swift, swift-5.4-RELEASE,
// stdlib/public/Darwin/Foundation/IndexSet.swift). An IndexSet holds an immutable NSIndexSet
// (ValueTypes/IndexSet.swift), which is the object it bridges to (B2, B4, B9); from Objective-C
// it keeps a copy, which a mutable set makes as a new immutable one (B5).

import ObjectiveC

extension IndexSet: ReferenceConvertible {
    public typealias ReferenceType = NSIndexSet
}

extension IndexSet: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSIndexSet

    public func _bridgeToObjectiveC() -> NSIndexSet {
        storage
    }

    public static func _forceBridgeFromObjectiveC(_ x: NSIndexSet, result: inout IndexSet?) {
        result = IndexSet(storage: x.copy() as! NSIndexSet)
    }

    /// Every NSIndexSet is an IndexSet, so the conversion never fails.
    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ x: NSIndexSet, result: inout IndexSet?) -> Bool {
        result = IndexSet(storage: x.copy() as! NSIndexSet)
        return true
    }

    /// `source` is nil only where Objective-C returned nil against its declaration; the empty
    /// set is the value for it, as the overlay has it.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSIndexSet?) -> IndexSet {
        guard let source else {
            return IndexSet()
        }
        return IndexSet(storage: source.copy() as! NSIndexSet)
    }
}

extension NSIndexSet: _HasCustomAnyHashableRepresentation {
    /// B7: an index set is one key with the IndexSet it bridges to.
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(IndexSet._unconditionallyBridgeFromObjectiveC(self))
    }
}
