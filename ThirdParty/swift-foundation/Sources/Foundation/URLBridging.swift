// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2024 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Adapted from swiftlang/swift-foundation, tag swift-6.4.3-RELEASE,
// Sources/FoundationEssentials/URL/URL.swift. Changed by Nashi to use the cached
// reference and the value held by NSURL in the Foundation module.
// See docs/spec/Foundation/NSURL.md [SF], S1-S2, B1-B12.

import FoundationEssentials

extension URL: ReferenceConvertible {
    public typealias ReferenceType = NSURL

    public func _bridgeToObjectiveC() -> NSURL {
        referenceObject { NSURL(value: $0) }
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSURL, result: inout URL?) {
        result = source.bridgedValue
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSURL, result: inout URL?) -> Bool {
        result = source.bridgedValue
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSURL?) -> URL {
        source!.bridgedValue
    }
}

extension NSURL: _HasCustomAnyHashableRepresentation {
    @nonobjc
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(bridgedValue)
    }
}
