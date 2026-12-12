// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2018 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The conformances of NSRange
// (https://developer.apple.com/documentation/foundation/nsrange-swift.typealias), the range two
// ranges cover and the one they share. Adapted from swiftlang/swift, tag swift-5.4-RELEASE: the
// conformances and the members `union(_:)` and `intersection(_:)` of NSRange in
// `stdlib/public/Darwin/Foundation/NSRange.swift`. Changed by Nashi: the two members are the
// functions NSUnionRange and NSIntersectionRange, whose sums wrap where they do not fit, and two
// ranges that share nothing give `{0, 0}`. What they answer is in docs/spec/Foundation/NSString.md.

import ObjectiveC
import FoundationEssentials

/// From the lower location to the higher end; an empty range counts with its location.
public func NSUnionRange(_ range1: NSRange, _ range2: NSRange) -> NSRange {
    let location = min(range1.location, range2.location)
    return NSRange(location: location, length: max(NSMaxRange(range1), NSMaxRange(range2)) &- location)
}

/// From the location of the range that begins inside the other one to the lower end, and
/// `{0, 0}` where neither begins inside the other.
public func NSIntersectionRange(_ range1: NSRange, _ range2: NSRange) -> NSRange {
    let end = min(NSMaxRange(range1), NSMaxRange(range2))
    if range2.location <= range1.location && range1.location < NSMaxRange(range2) {
        return NSRange(location: range1.location, length: end &- range1.location)
    }
    if range1.location <= range2.location && range2.location < NSMaxRange(range1) {
        return NSRange(location: range2.location, length: end &- range2.location)
    }
    return NSRange(location: 0, length: 0)
}

extension NSRange: Equatable {
    public static func == (lhs: NSRange, rhs: NSRange) -> Bool {
        lhs.location == rhs.location && lhs.length == rhs.length
    }
}

extension NSRange: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(location)
        hasher.combine(length)
    }
}

extension NSRange: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String { "{\(location), \(length)}" }

    public var debugDescription: String {
        location == NSNotFound ? "{NSNotFound, \(length)}" : "{\(location), \(length)}"
    }
}

extension NSRange: CustomReflectable {
    public var customMirror: Mirror { Mirror(self, children: ["location": location, "length": length]) }
}

extension NSRange: Codable {
    public init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()
        let location = try container.decode(Int.self)
        let length = try container.decode(Int.self)
        self.init(location: location, length: length)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(location)
        try container.encode(length)
    }
}
