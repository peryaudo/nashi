// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The conversion between Date and NSDate, and what an NSDate is inside AnyHashable. Adapted from
// swiftlang/swift-foundation, tag swift-6.4.3-RELEASE: the conformances of Date to
// ReferenceConvertible and _ObjectiveCBridgeable and that of NSDate to
// _HasCustomAnyHashableRepresentation in `Sources/FoundationEssentials/Date.swift`, which upstream
// compiles in Apple's framework build only. Changed by Nashi: it is compiled into the module
// Foundation, where the class NSDate is, and reads the value that class holds. The declarations are
// in docs/spec/Foundation/Date.md, "Declarations".

import ObjectiveC
import FoundationEssentials

extension Date: ReferenceConvertible {
    public typealias ReferenceType = NSDate

    public func _bridgeToObjectiveC() -> NSDate {
        NSDate(timeIntervalSinceReferenceDate: timeIntervalSinceReferenceDate)
    }

    public static func _forceBridgeFromObjectiveC(_ x: NSDate, result: inout Date?) {
        result = x.value
    }

    public static func _conditionallyBridgeFromObjectiveC(_ x: NSDate, result: inout Date?) -> Bool {
        result = x.value
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSDate?) -> Date {
        source!.value
    }
}

extension NSDate: _HasCustomAnyHashableRepresentation {
    /// An NSDate as a key is the Date it bridges to (docs/spec/Foundation/ValueClasses.md, D50).
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(value)
    }
}
