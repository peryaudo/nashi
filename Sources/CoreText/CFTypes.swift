// SPDX-License-Identifier: Apache-2.0

// The Core Foundation types that the signatures of Core Text name
// (docs/spec/CoreText/LineMeasure.md, "Core Foundation types").
import Foundation
internal import NashiRuntime

public typealias CFIndex = Int
public typealias CFArray = NSArray
public typealias CFAttributedString = NSAttributedString
public typealias CFURL = NSURL

public struct CFRange: Sendable, BitwiseCopyable {
    public var location: CFIndex
    public var length: CFIndex

    public init() {
        nashiUnimplemented("CFRange.init()")
    }

    public init(location: CFIndex, length: CFIndex) {
        nashiUnimplemented("CFRange.init(location:length:)")
    }
}

public func CFRangeMake(_ loc: CFIndex, _ len: CFIndex) -> CFRange {
    nashiUnimplemented("CFRangeMake(_:_:)")
}
