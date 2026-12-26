// SPDX-License-Identifier: Apache-2.0

// docs/spec/CoreText/ParagraphStyles.md.

import Foundation
internal import NashiRuntime

public var kCTParagraphStyleAttributeName: CFString { nashiUnimplemented("kCTParagraphStyleAttributeName") }

@frozen public struct CTTextAlignment: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: UInt8

    public init?(rawValue: UInt8) {
        nashiUnimplemented("CTTextAlignment.init(rawValue:)")
    }

    public static var left: CTTextAlignment { nashiUnimplemented("CTTextAlignment.left") }
    public static var right: CTTextAlignment { nashiUnimplemented("CTTextAlignment.right") }
    public static var center: CTTextAlignment { nashiUnimplemented("CTTextAlignment.center") }
    public static var justified: CTTextAlignment { nashiUnimplemented("CTTextAlignment.justified") }
    public static var natural: CTTextAlignment { nashiUnimplemented("CTTextAlignment.natural") }

    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTLeftTextAlignment: CTTextAlignment { nashiUnimplemented("CTTextAlignment.kCTLeftTextAlignment") }
    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTRightTextAlignment: CTTextAlignment { nashiUnimplemented("CTTextAlignment.kCTRightTextAlignment") }
    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTCenterTextAlignment: CTTextAlignment { nashiUnimplemented("CTTextAlignment.kCTCenterTextAlignment") }
    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTJustifiedTextAlignment: CTTextAlignment { nashiUnimplemented("CTTextAlignment.kCTJustifiedTextAlignment") }
    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTNaturalTextAlignment: CTTextAlignment { nashiUnimplemented("CTTextAlignment.kCTNaturalTextAlignment") }
}

@frozen public struct CTLineBreakMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: UInt8

    public init?(rawValue: UInt8) {
        nashiUnimplemented("CTLineBreakMode.init(rawValue:)")
    }

    public static var byWordWrapping: CTLineBreakMode { nashiUnimplemented("CTLineBreakMode.byWordWrapping") }
    public static var byCharWrapping: CTLineBreakMode { nashiUnimplemented("CTLineBreakMode.byCharWrapping") }
    public static var byClipping: CTLineBreakMode { nashiUnimplemented("CTLineBreakMode.byClipping") }
    public static var byTruncatingHead: CTLineBreakMode { nashiUnimplemented("CTLineBreakMode.byTruncatingHead") }
    public static var byTruncatingTail: CTLineBreakMode { nashiUnimplemented("CTLineBreakMode.byTruncatingTail") }
    public static var byTruncatingMiddle: CTLineBreakMode { nashiUnimplemented("CTLineBreakMode.byTruncatingMiddle") }
}

@frozen public struct CTWritingDirection: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int8

    public init?(rawValue: Int8) {
        nashiUnimplemented("CTWritingDirection.init(rawValue:)")
    }

    public static var natural: CTWritingDirection { nashiUnimplemented("CTWritingDirection.natural") }
    public static var leftToRight: CTWritingDirection { nashiUnimplemented("CTWritingDirection.leftToRight") }
    public static var rightToLeft: CTWritingDirection { nashiUnimplemented("CTWritingDirection.rightToLeft") }
}

@frozen public struct CTParagraphStyleSpecifier: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init?(rawValue: UInt32) {
        nashiUnimplemented("CTParagraphStyleSpecifier.init(rawValue:)")
    }

    public static var alignment: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.alignment") }
    public static var firstLineHeadIndent: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.firstLineHeadIndent") }
    public static var headIndent: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.headIndent") }
    public static var tailIndent: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.tailIndent") }
    public static var tabStops: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.tabStops") }
    public static var defaultTabInterval: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.defaultTabInterval") }
    public static var lineBreakMode: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.lineBreakMode") }
    public static var lineHeightMultiple: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.lineHeightMultiple") }
    public static var maximumLineHeight: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.maximumLineHeight") }
    public static var minimumLineHeight: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.minimumLineHeight") }
    @available(iOS, introduced: 3.2, deprecated: 6.0)
    public static var lineSpacing: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.lineSpacing") }
    public static var paragraphSpacing: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.paragraphSpacing") }
    public static var paragraphSpacingBefore: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.paragraphSpacingBefore") }
    public static var baseWritingDirection: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.baseWritingDirection") }
    public static var maximumLineSpacing: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.maximumLineSpacing") }
    public static var minimumLineSpacing: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.minimumLineSpacing") }
    public static var lineSpacingAdjustment: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.lineSpacingAdjustment") }
    public static var lineBoundsOptions: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.lineBoundsOptions") }
    public static var count: CTParagraphStyleSpecifier { nashiUnimplemented("CTParagraphStyleSpecifier.count") }
}

@frozen public struct CTParagraphStyleSetting: BitwiseCopyable {
    public var spec: CTParagraphStyleSpecifier
    public var valueSize: Int
    public var value: UnsafeRawPointer

    public init(spec: CTParagraphStyleSpecifier, valueSize: Int, value: UnsafeRawPointer) {
        nashiUnimplemented("CTParagraphStyleSetting.init(spec:valueSize:value:)")
    }
}

public class CTParagraphStyle: Hashable {
    public static func == (lhs: CTParagraphStyle, rhs: CTParagraphStyle) -> Bool {
        nashiUnimplemented("CTParagraphStyle.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CTParagraphStyle.hash(into:)")
    }
}

public func CTParagraphStyleCreate(
    _ settings: UnsafePointer<CTParagraphStyleSetting>?, _ settingCount: Int
) -> CTParagraphStyle {
    nashiUnimplemented("CTParagraphStyleCreate(_:_:)")
}

public func CTParagraphStyleCreateCopy(_ paragraphStyle: CTParagraphStyle) -> CTParagraphStyle {
    nashiUnimplemented("CTParagraphStyleCreateCopy(_:)")
}

public func CTParagraphStyleGetValueForSpecifier(
    _ paragraphStyle: CTParagraphStyle, _ spec: CTParagraphStyleSpecifier, _ valueBufferSize: Int,
    _ valueBuffer: UnsafeMutableRawPointer
) -> Bool {
    nashiUnimplemented("CTParagraphStyleGetValueForSpecifier(_:_:_:_:)")
}

public func CTParagraphStyleGetTypeID() -> CFTypeID {
    nashiUnimplemented("CTParagraphStyleGetTypeID()")
}
