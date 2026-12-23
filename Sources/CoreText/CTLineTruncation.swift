// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
internal import NashiRuntime

@frozen public struct CTLineTruncationType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init?(rawValue: UInt32) {
        nashiUnimplemented("CTLineTruncationType.init(rawValue:)")
    }

    public static var start: CTLineTruncationType {
        nashiUnimplemented("CTLineTruncationType.start")
    }

    public static var end: CTLineTruncationType {
        nashiUnimplemented("CTLineTruncationType.end")
    }

    public static var middle: CTLineTruncationType {
        nashiUnimplemented("CTLineTruncationType.middle")
    }
}

public func CTLineCreateTruncatedLine(
    _ line: CTLine, _ width: Double, _ truncationType: CTLineTruncationType, _ truncationToken: CTLine?
) -> CTLine? {
    nashiUnimplemented("CTLineCreateTruncatedLine(_:_:_:_:)")
}

public func CTLineCreateJustifiedLine(
    _ line: CTLine, _ justificationFactor: CGFloat, _ justificationWidth: Double
) -> CTLine? {
    nashiUnimplemented("CTLineCreateJustifiedLine(_:_:_:)")
}
