// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Adapted from Sources/FoundationEssentials/TimeZone/TimeZone.swift in this
// vendored release for Nashi's NSTimeZone storage and archive classes. See
// docs/spec/Foundation/TimeZone.md.

import ObjectiveC
import FoundationEssentials

extension NSTimeZone: _HasCustomAnyHashableRepresentation {
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(value)
    }
}

extension TimeZone: ReferenceConvertible, _ObjectiveCBridgeable {
    public typealias ReferenceType = NSTimeZone
    public typealias _ObjectiveCType = NSTimeZone

    public func _bridgeToObjectiveC() -> NSTimeZone {
        NSTimeZone.archiveObject(for: self)
    }

    public static func _forceBridgeFromObjectiveC(_ input: NSTimeZone, result: inout TimeZone?) {
        if !_conditionallyBridgeFromObjectiveC(input, result: &result) {
            fatalError("Unable to bridge \(_ObjectiveCType.self) to \(self)")
        }
    }

    public static func _conditionallyBridgeFromObjectiveC(_ input: NSTimeZone, result: inout TimeZone?) -> Bool {
        result = input.value
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSTimeZone?) -> TimeZone {
        var result: TimeZone?
        _forceBridgeFromObjectiveC(source!, result: &result)
        return result!
    }
}
