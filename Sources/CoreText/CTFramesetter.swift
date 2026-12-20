// SPDX-License-Identifier: Apache-2.0

// Lines of a string in a width (docs/spec/CoreText/LineMeasure.md).
import CoreGraphics
import Foundation
internal import NashiRuntime

public class CTFramesetter {}

extension CTFramesetter: Equatable {
    public static func == (lhs: CTFramesetter, rhs: CTFramesetter) -> Bool {
        nashiUnimplemented("CTFramesetter.==(_:_:)")
    }
}

extension CTFramesetter: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CTFramesetter.hash(into:)")
    }
}

public func CTFramesetterCreateWithAttributedString(
    _ attrString: CFAttributedString
) -> CTFramesetter {
    nashiUnimplemented("CTFramesetterCreateWithAttributedString(_:)")
}

public func CTFramesetterSuggestFrameSizeWithConstraints(
    _ framesetter: CTFramesetter,
    _ stringRange: CFRange,
    _ frameAttributes: CFDictionary?,
    _ constraints: CGSize,
    _ fitRange: UnsafeMutablePointer<CFRange>?
) -> CGSize {
    nashiUnimplemented("CTFramesetterSuggestFrameSizeWithConstraints(_:_:_:_:_:)")
}

public func CTFramesetterCreateFrame(
    _ framesetter: CTFramesetter,
    _ stringRange: CFRange,
    _ path: CGPath,
    _ frameAttributes: CFDictionary?
) -> CTFrame {
    nashiUnimplemented("CTFramesetterCreateFrame(_:_:_:_:)")
}

public class CTFrame {}

extension CTFrame: Equatable {
    public static func == (lhs: CTFrame, rhs: CTFrame) -> Bool {
        nashiUnimplemented("CTFrame.==(_:_:)")
    }
}

extension CTFrame: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CTFrame.hash(into:)")
    }
}

public func CTFrameGetLines(_ frame: CTFrame) -> CFArray {
    nashiUnimplemented("CTFrameGetLines(_:)")
}

public func CTFrameGetLineOrigins(
    _ frame: CTFrame,
    _ range: CFRange,
    _ origins: UnsafeMutablePointer<CGPoint>
) {
    nashiUnimplemented("CTFrameGetLineOrigins(_:_:_:)")
}

public func CTFrameGetStringRange(_ frame: CTFrame) -> CFRange {
    nashiUnimplemented("CTFrameGetStringRange(_:)")
}

public func CTFrameGetVisibleStringRange(_ frame: CTFrame) -> CFRange {
    nashiUnimplemented("CTFrameGetVisibleStringRange(_:)")
}
