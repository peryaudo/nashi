// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/CoreText/LineDrawing.md.
internal import NashiRuntime

public typealias CGFontIndex = UInt16
public typealias CGGlyph = CGFontIndex

// An open raw-value type, as the other enumerations of the C interface are (CoreGraphics.swift).
@frozen
public struct CGTextDrawingMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int32
    public init?(rawValue: Int32) { nashiUnimplemented("CGTextDrawingMode.init(rawValue:)") }

    public static var fill: Self { nashiUnimplemented("CGTextDrawingMode.fill") }
    public static var stroke: Self { nashiUnimplemented("CGTextDrawingMode.stroke") }
    public static var fillStroke: Self { nashiUnimplemented("CGTextDrawingMode.fillStroke") }
    public static var invisible: Self { nashiUnimplemented("CGTextDrawingMode.invisible") }
    public static var fillClip: Self { nashiUnimplemented("CGTextDrawingMode.fillClip") }
    public static var strokeClip: Self { nashiUnimplemented("CGTextDrawingMode.strokeClip") }
    public static var fillStrokeClip: Self { nashiUnimplemented("CGTextDrawingMode.fillStrokeClip") }
    public static var clip: Self { nashiUnimplemented("CGTextDrawingMode.clip") }
}
