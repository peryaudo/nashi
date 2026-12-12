// SPDX-License-Identifier: Apache-2.0
// Four of the six functions on ranges, declared from the pages of the functions
// (docs/spec/Foundation/NSString.md, "What Nashi declares"). The structure, its two fields and
// NSNotFound come from <Foundation/NSRange.h>; NSUnionRange, NSIntersectionRange and the
// conformances of NSRange are in ThirdParty/swift-overlay/Sources/Foundation/NSRange.swift.

import ObjectiveC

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
