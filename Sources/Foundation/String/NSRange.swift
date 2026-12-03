// SPDX-License-Identifier: Apache-2.0
// The six functions on ranges and the conformances of NSRange, declared from
// https://developer.apple.com/documentation/foundation/nsrange-swift.typealias and the pages
// of the functions (docs/spec/Foundation/NSString.md, "What Nashi declares"). The structure,
// its two fields and NSNotFound come from <Foundation/NSRange.h>.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public func NSMakeRange(_ loc: Int, _ len: Int) -> NSRange {
    nashiUnimplemented("NSMakeRange(_:_:)")
}

public func NSMaxRange(_ range: NSRange) -> Int {
    nashiUnimplemented("NSMaxRange(_:)")
}

public func NSLocationInRange(_ loc: Int, _ range: NSRange) -> Bool {
    nashiUnimplemented("NSLocationInRange(_:_:)")
}

public func NSEqualRanges(_ range1: NSRange, _ range2: NSRange) -> Bool {
    nashiUnimplemented("NSEqualRanges(_:_:)")
}

public func NSUnionRange(_ range1: NSRange, _ range2: NSRange) -> NSRange {
    nashiUnimplemented("NSUnionRange(_:_:)")
}

public func NSIntersectionRange(_ range1: NSRange, _ range2: NSRange) -> NSRange {
    nashiUnimplemented("NSIntersectionRange(_:_:)")
}

extension NSRange: Equatable {
    public static func == (lhs: NSRange, rhs: NSRange) -> Bool {
        nashiUnimplemented("NSRange:Equatable")
    }
}

extension NSRange: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("NSRange:Hashable")
    }
}

extension NSRange: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String { nashiUnimplemented("NSRange:CustomStringConvertible") }

    public var debugDescription: String { nashiUnimplemented("NSRange:CustomDebugStringConvertible") }
}

extension NSRange: CustomReflectable {
    public var customMirror: Mirror { nashiUnimplemented("NSRange:CustomReflectable") }
}

extension NSRange: Codable {
    public init(from decoder: Decoder) throws {
        nashiUnimplemented("NSRange:Decodable")
    }

    public func encode(to encoder: Encoder) throws {
        nashiUnimplemented("NSRange:Encodable")
    }
}
