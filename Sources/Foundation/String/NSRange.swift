// SPDX-License-Identifier: Apache-2.0
// The six functions on ranges and the conformances of NSRange, declared from
// https://developer.apple.com/documentation/foundation/nsrange-swift.typealias and the pages
// of the functions (docs/spec/Foundation/NSString.md, "What Nashi declares"). The structure,
// its two fields and NSNotFound come from <Foundation/NSRange.h>. The conformances are written as
// the overlay Apple published states them (stdlib/public/Darwin/Foundation/NSRange.swift of
// swiftlang/swift at swift-5.4-RELEASE).

import ObjectiveC
import FoundationEssentials

public func NSMakeRange(_ loc: Int, _ len: Int) -> NSRange {
    NSRange(location: loc, length: len)
}

/// The sum wraps where it does not fit, as the oracle recorded.
public func NSMaxRange(_ range: NSRange) -> Int {
    range.location &+ range.length
}

public func NSLocationInRange(_ loc: Int, _ range: NSRange) -> Bool {
    UInt(bitPattern: loc) &- UInt(bitPattern: range.location) < UInt(bitPattern: range.length)
}

public func NSEqualRanges(_ range1: NSRange, _ range2: NSRange) -> Bool {
    range1.location == range2.location && range1.length == range2.length
}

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
