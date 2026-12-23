// SPDX-License-Identifier: Apache-2.0

// String attributes of lines and frames: docs/spec/CoreText/StringAttributes.md.
import CoreGraphics
import Foundation
internal import NashiRuntime

public var kCTKernAttributeName: CFString { nashiUnimplemented("kCTKernAttributeName") }
public var kCTLigatureAttributeName: CFString { nashiUnimplemented("kCTLigatureAttributeName") }
public var kCTTrackingAttributeName: CFString { nashiUnimplemented("kCTTrackingAttributeName") }
public var kCTBaselineOffsetAttributeName: CFString { nashiUnimplemented("kCTBaselineOffsetAttributeName") }
public var kCTSuperscriptAttributeName: CFString { nashiUnimplemented("kCTSuperscriptAttributeName") }
public var kCTStrokeColorAttributeName: CFString { nashiUnimplemented("kCTStrokeColorAttributeName") }
public var kCTStrokeWidthAttributeName: CFString { nashiUnimplemented("kCTStrokeWidthAttributeName") }
public var kCTUnderlineStyleAttributeName: CFString { nashiUnimplemented("kCTUnderlineStyleAttributeName") }
public var kCTUnderlineColorAttributeName: CFString { nashiUnimplemented("kCTUnderlineColorAttributeName") }

@frozen public struct CTUnderlineStyle: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: Int32

    public init(rawValue: Int32) { nashiUnimplemented("CTUnderlineStyle.init(rawValue:)") }

    public static var single: CTUnderlineStyle { nashiUnimplemented("CTUnderlineStyle.single") }
    public static var thick: CTUnderlineStyle { nashiUnimplemented("CTUnderlineStyle.thick") }
    public static var double: CTUnderlineStyle { nashiUnimplemented("CTUnderlineStyle.double") }
}

@frozen public struct CTUnderlineStyleModifiers: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: Int32

    public init(rawValue: Int32) { nashiUnimplemented("CTUnderlineStyleModifiers.init(rawValue:)") }

    public static var patternSolid: CTUnderlineStyleModifiers { nashiUnimplemented("CTUnderlineStyleModifiers.patternSolid") }
    public static var patternDot: CTUnderlineStyleModifiers { nashiUnimplemented("CTUnderlineStyleModifiers.patternDot") }
    public static var patternDash: CTUnderlineStyleModifiers { nashiUnimplemented("CTUnderlineStyleModifiers.patternDash") }
    public static var patternDashDot: CTUnderlineStyleModifiers { nashiUnimplemented("CTUnderlineStyleModifiers.patternDashDot") }
    public static var patternDashDotDot: CTUnderlineStyleModifiers { nashiUnimplemented("CTUnderlineStyleModifiers.patternDashDotDot") }
}
