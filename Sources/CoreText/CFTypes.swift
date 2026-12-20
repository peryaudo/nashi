// SPDX-License-Identifier: Apache-2.0

import Foundation

public typealias CFIndex = Int
public typealias CFArray = NSArray
public typealias CFAttributedString = NSAttributedString
public typealias CFURL = NSURL

@frozen
public struct CFRange: Sendable, BitwiseCopyable {
    public var location: CFIndex
    public var length: CFIndex

    public init() {
        self.init(location: 0, length: 0)
    }

    public init(location: CFIndex, length: CFIndex) {
        self.location = location
        self.length = length
    }
}

public func CFRangeMake(_ loc: CFIndex, _ len: CFIndex) -> CFRange {
    CFRange(location: loc, length: len)
}
