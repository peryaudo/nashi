// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime

public typealias CFOptionFlags = UInt

@frozen public struct CTLineBoundsOptions: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: CFOptionFlags

    public init(rawValue: CFOptionFlags) {
        nashiUnimplemented("CTLineBoundsOptions.init(rawValue:)")
    }

    public static var excludeTypographicLeading: CTLineBoundsOptions {
        nashiUnimplemented("CTLineBoundsOptions.excludeTypographicLeading")
    }

    public static var excludeTypographicShifts: CTLineBoundsOptions {
        nashiUnimplemented("CTLineBoundsOptions.excludeTypographicShifts")
    }

    public static var useHangingPunctuation: CTLineBoundsOptions {
        nashiUnimplemented("CTLineBoundsOptions.useHangingPunctuation")
    }

    public static var useGlyphPathBounds: CTLineBoundsOptions {
        nashiUnimplemented("CTLineBoundsOptions.useGlyphPathBounds")
    }

    public static var useOpticalBounds: CTLineBoundsOptions {
        nashiUnimplemented("CTLineBoundsOptions.useOpticalBounds")
    }

    public static var includeLanguageExtents: CTLineBoundsOptions {
        nashiUnimplemented("CTLineBoundsOptions.includeLanguageExtents")
    }
}

public func CTLineGetOffsetForStringIndex(
    _ line: CTLine, _ charIndex: CFIndex, _ secondaryOffset: UnsafeMutablePointer<CGFloat>?
) -> CGFloat {
    nashiUnimplemented("CTLineGetOffsetForStringIndex(_:_:_:)")
}

public func CTLineGetStringIndexForPosition(_ line: CTLine, _ position: CGPoint) -> CFIndex {
    nashiUnimplemented("CTLineGetStringIndexForPosition(_:_:)")
}

public func CTLineEnumerateCaretOffsets(
    _ line: CTLine, _ block: @escaping (Double, CFIndex, Bool, UnsafeMutablePointer<Bool>) -> Void
) {
    nashiUnimplemented("CTLineEnumerateCaretOffsets(_:_:)")
}

public func CTLineGetBoundsWithOptions(_ line: CTLine, _ options: CTLineBoundsOptions) -> CGRect {
    nashiUnimplemented("CTLineGetBoundsWithOptions(_:_:)")
}

public func CTLineGetPenOffsetForFlush(_ line: CTLine, _ flushFactor: CGFloat, _ flushWidth: Double) -> Double {
    nashiUnimplemented("CTLineGetPenOffsetForFlush(_:_:_:)")
}
