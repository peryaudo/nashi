// SPDX-License-Identifier: Apache-2.0

// String attributes of lines and frames: docs/spec/CoreText/StringAttributes.md.
import CoreGraphics
import Foundation

public let kCTKernAttributeName: CFString = "NSKern"
public let kCTLigatureAttributeName: CFString = "NSLigature"
public let kCTTrackingAttributeName: CFString = "CTTracking"
public let kCTBaselineOffsetAttributeName: CFString = "CTBaselineOffset"
public let kCTSuperscriptAttributeName: CFString = "CTSuperscript"
public let kCTStrokeColorAttributeName: CFString = "CTStrokeColor"
public let kCTStrokeWidthAttributeName: CFString = "NSStrokeWidth"
public let kCTUnderlineStyleAttributeName: CFString = "NSUnderline"
public let kCTUnderlineColorAttributeName: CFString = "CTUnderlineColor"

@frozen public struct CTUnderlineStyle: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: Int32

    public init(rawValue: Int32) { self.rawValue = rawValue }

    public static var single: CTUnderlineStyle { .init(rawValue: 1) }
    public static var thick: CTUnderlineStyle { .init(rawValue: 2) }
    public static var double: CTUnderlineStyle { .init(rawValue: 9) }
}

@frozen public struct CTUnderlineStyleModifiers: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: Int32

    public init(rawValue: Int32) { self.rawValue = rawValue }

    public static var patternSolid: CTUnderlineStyleModifiers { .init(rawValue: 0) }
    public static var patternDot: CTUnderlineStyleModifiers { .init(rawValue: 256) }
    public static var patternDash: CTUnderlineStyleModifiers { .init(rawValue: 512) }
    public static var patternDashDot: CTUnderlineStyleModifiers { .init(rawValue: 768) }
    public static var patternDashDotDot: CTUnderlineStyleModifiers { .init(rawValue: 1024) }
}
