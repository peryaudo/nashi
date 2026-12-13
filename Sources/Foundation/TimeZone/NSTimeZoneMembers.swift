// SPDX-License-Identifier: Apache-2.0
// Bridging conformances from Apple's swift-foundation (docs/spec/Foundation/TimeZone.md).

import ObjectiveC
import FoundationEssentials

extension NSTimeZone: _HasCustomAnyHashableRepresentation {
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(value)
    }
}

extension TimeZone: ReferenceConvertible {
    public typealias ReferenceType = NSTimeZone
}

extension TimeZone: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSTimeZone

    public func _bridgeToObjectiveC() -> NSTimeZone {
        NSTimeZone.archiveObject(for: self)
    }

    public static func _forceBridgeFromObjectiveC(_ input: NSTimeZone, result: inout TimeZone?) {
        result = input.value
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSTimeZone, result: inout TimeZone?) -> Bool {
        result = input.value
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSTimeZone?) -> TimeZone {
        source!.value
    }
}
