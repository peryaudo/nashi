// SPDX-License-Identifier: Apache-2.0

// Single lines and their typographic bounds (docs/spec/CoreText/LineMeasure.md).
import CoreGraphics
import Foundation
internal import NashiRuntime

public class CTLine {}

extension CTLine: Equatable {
    public static func == (lhs: CTLine, rhs: CTLine) -> Bool {
        nashiUnimplemented("CTLine.==(_:_:)")
    }
}

extension CTLine: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CTLine.hash(into:)")
    }
}

public func CTLineCreateWithAttributedString(_ attrString: CFAttributedString) -> CTLine {
    nashiUnimplemented("CTLineCreateWithAttributedString(_:)")
}

public func CTLineGetTypographicBounds(
    _ line: CTLine,
    _ ascent: UnsafeMutablePointer<CGFloat>?,
    _ descent: UnsafeMutablePointer<CGFloat>?,
    _ leading: UnsafeMutablePointer<CGFloat>?
) -> Double {
    nashiUnimplemented("CTLineGetTypographicBounds(_:_:_:_:)")
}

public func CTLineGetTrailingWhitespaceWidth(_ line: CTLine) -> Double {
    nashiUnimplemented("CTLineGetTrailingWhitespaceWidth(_:)")
}

public func CTLineGetStringRange(_ line: CTLine) -> CFRange {
    nashiUnimplemented("CTLineGetStringRange(_:)")
}

public func CTLineGetGlyphCount(_ line: CTLine) -> CFIndex {
    nashiUnimplemented("CTLineGetGlyphCount(_:)")
}
