// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/CoreText/LineDrawing.md.
internal import NashiRuntime

public typealias CGFontIndex = UInt16
public typealias CGGlyph = CGFontIndex

// An open raw-value type, as the other enumerations of the C interface are (CoreGraphics.swift).
@frozen
public struct CGTextDrawingMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int32
    public init?(rawValue: Int32) { self.rawValue = rawValue }
    private init(_ rawValue: Int32) { self.rawValue = rawValue }

    public static var fill: Self { Self(0) }
    public static var stroke: Self { Self(1) }
    public static var fillStroke: Self { Self(2) }
    public static var invisible: Self { Self(3) }
    public static var fillClip: Self { Self(4) }
    public static var strokeClip: Self { Self(5) }
    public static var fillStrokeClip: Self { Self(6) }
    public static var clip: Self { Self(7) }
}
