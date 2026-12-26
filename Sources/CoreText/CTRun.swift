// SPDX-License-Identifier: Apache-2.0

// Glyph runs of a line: docs/spec/CoreText/Runs.md.
import CoreGraphics
import Foundation
internal import NashiRuntime

public class CTRun: Hashable {
    public static func == (lhs: CTRun, rhs: CTRun) -> Bool {
        nashiUnimplemented("CTRun.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CTRun.hash(into:)")
    }
}

@frozen public struct CTRunStatus: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init(rawValue: UInt32) { nashiUnimplemented("CTRunStatus.init(rawValue:)") }

    public static var rightToLeft: CTRunStatus { nashiUnimplemented("CTRunStatus.rightToLeft") }
    public static var nonMonotonic: CTRunStatus { nashiUnimplemented("CTRunStatus.nonMonotonic") }
    public static var hasNonIdentityMatrix: CTRunStatus { nashiUnimplemented("CTRunStatus.hasNonIdentityMatrix") }
}

public func CTLineGetGlyphRuns(_ line: CTLine) -> CFArray {
    nashiUnimplemented("CTLineGetGlyphRuns(_:)")
}

public func CTRunGetTypeID() -> CFTypeID {
    nashiUnimplemented("CTRunGetTypeID()")
}

public func CTRunGetGlyphCount(_ run: CTRun) -> CFIndex {
    nashiUnimplemented("CTRunGetGlyphCount(_:)")
}

public func CTRunGetAttributes(_ run: CTRun) -> CFDictionary {
    nashiUnimplemented("CTRunGetAttributes(_:)")
}

public func CTRunGetStatus(_ run: CTRun) -> CTRunStatus {
    nashiUnimplemented("CTRunGetStatus(_:)")
}

public func CTRunGetGlyphsPtr(_ run: CTRun) -> UnsafePointer<CGGlyph>? {
    nashiUnimplemented("CTRunGetGlyphsPtr(_:)")
}

public func CTRunGetGlyphs(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGGlyph>) {
    nashiUnimplemented("CTRunGetGlyphs(_:_:_:)")
}

public func CTRunGetPositionsPtr(_ run: CTRun) -> UnsafePointer<CGPoint>? {
    nashiUnimplemented("CTRunGetPositionsPtr(_:)")
}

public func CTRunGetPositions(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGPoint>) {
    nashiUnimplemented("CTRunGetPositions(_:_:_:)")
}

public func CTRunGetAdvancesPtr(_ run: CTRun) -> UnsafePointer<CGSize>? {
    nashiUnimplemented("CTRunGetAdvancesPtr(_:)")
}

public func CTRunGetAdvances(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGSize>) {
    nashiUnimplemented("CTRunGetAdvances(_:_:_:)")
}

public func CTRunGetStringIndicesPtr(_ run: CTRun) -> UnsafePointer<CFIndex>? {
    nashiUnimplemented("CTRunGetStringIndicesPtr(_:)")
}

public func CTRunGetStringIndices(_ run: CTRun, _ range: CFRange, _ buffer: UnsafeMutablePointer<CFIndex>) {
    nashiUnimplemented("CTRunGetStringIndices(_:_:_:)")
}

public func CTRunGetStringRange(_ run: CTRun) -> CFRange {
    nashiUnimplemented("CTRunGetStringRange(_:)")
}

public func CTRunGetTypographicBounds(
    _ run: CTRun, _ range: CFRange, _ ascent: UnsafeMutablePointer<CGFloat>?,
    _ descent: UnsafeMutablePointer<CGFloat>?, _ leading: UnsafeMutablePointer<CGFloat>?
) -> Double {
    nashiUnimplemented("CTRunGetTypographicBounds(_:_:_:_:_:)")
}

public func CTRunGetImageBounds(_ run: CTRun, _ context: CGContext?, _ range: CFRange) -> CGRect {
    nashiUnimplemented("CTRunGetImageBounds(_:_:_:)")
}

public func CTRunGetBaseAdvancesAndOrigins(
    _ runRef: CTRun, _ range: CFRange, _ advancesBuffer: UnsafeMutablePointer<CGSize>?,
    _ originsBuffer: UnsafeMutablePointer<CGPoint>?
) {
    nashiUnimplemented("CTRunGetBaseAdvancesAndOrigins(_:_:_:_:)")
}

public func CTRunDraw(_ run: CTRun, _ context: CGContext, _ range: CFRange) {
    nashiUnimplemented("CTRunDraw(_:_:_:)")
}

public func CTRunGetTextMatrix(_ run: CTRun) -> CGAffineTransform {
    nashiUnimplemented("CTRunGetTextMatrix(_:)")
}
