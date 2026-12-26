// SPDX-License-Identifier: Apache-2.0

// docs/spec/CoreText/ParagraphStyles.md.

import CoreGraphics
import Foundation
internal import NashiFontBackend
internal import NashiRuntime

public let kCTParagraphStyleAttributeName: CFString = "NSParagraphStyle"

@frozen public struct CTTextAlignment: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: UInt8

    public init?(rawValue: UInt8) { self.rawValue = rawValue }
    private init(_ value: UInt8) { rawValue = value }

    public static var left: CTTextAlignment { .init(0) }
    public static var right: CTTextAlignment { .init(1) }
    public static var center: CTTextAlignment { .init(2) }
    public static var justified: CTTextAlignment { .init(3) }
    public static var natural: CTTextAlignment { .init(4) }

    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTLeftTextAlignment: CTTextAlignment { .left }
    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTRightTextAlignment: CTTextAlignment { .right }
    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTCenterTextAlignment: CTTextAlignment { .center }
    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTJustifiedTextAlignment: CTTextAlignment { .justified }
    @available(iOS, introduced: 3.2, deprecated: 9.0)
    public static var kCTNaturalTextAlignment: CTTextAlignment { .natural }
}

@frozen public struct CTLineBreakMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: UInt8

    public init?(rawValue: UInt8) { self.rawValue = rawValue }
    private init(_ value: UInt8) { rawValue = value }

    public static var byWordWrapping: CTLineBreakMode { .init(0) }
    public static var byCharWrapping: CTLineBreakMode { .init(1) }
    public static var byClipping: CTLineBreakMode { .init(2) }
    public static var byTruncatingHead: CTLineBreakMode { .init(3) }
    public static var byTruncatingTail: CTLineBreakMode { .init(4) }
    public static var byTruncatingMiddle: CTLineBreakMode { .init(5) }
}

@frozen public struct CTWritingDirection: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int8

    public init?(rawValue: Int8) { self.rawValue = rawValue }
    private init(_ value: Int8) { rawValue = value }

    public static var natural: CTWritingDirection { .init(-1) }
    public static var leftToRight: CTWritingDirection { .init(0) }
    public static var rightToLeft: CTWritingDirection { .init(1) }
}

@frozen public struct CTParagraphStyleSpecifier: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init?(rawValue: UInt32) { self.rawValue = rawValue }
    private init(_ value: UInt32) { rawValue = value }

    public static var alignment: CTParagraphStyleSpecifier { .init(0) }
    public static var firstLineHeadIndent: CTParagraphStyleSpecifier { .init(1) }
    public static var headIndent: CTParagraphStyleSpecifier { .init(2) }
    public static var tailIndent: CTParagraphStyleSpecifier { .init(3) }
    public static var tabStops: CTParagraphStyleSpecifier { .init(4) }
    public static var defaultTabInterval: CTParagraphStyleSpecifier { .init(5) }
    public static var lineBreakMode: CTParagraphStyleSpecifier { .init(6) }
    public static var lineHeightMultiple: CTParagraphStyleSpecifier { .init(7) }
    public static var maximumLineHeight: CTParagraphStyleSpecifier { .init(8) }
    public static var minimumLineHeight: CTParagraphStyleSpecifier { .init(9) }
    @available(*, unavailable)
    public static var lineSpacing: CTParagraphStyleSpecifier { .init(10) }
    public static var paragraphSpacing: CTParagraphStyleSpecifier { .init(11) }
    public static var paragraphSpacingBefore: CTParagraphStyleSpecifier { .init(12) }
    public static var baseWritingDirection: CTParagraphStyleSpecifier { .init(13) }
    public static var maximumLineSpacing: CTParagraphStyleSpecifier { .init(14) }
    public static var minimumLineSpacing: CTParagraphStyleSpecifier { .init(15) }
    public static var lineSpacingAdjustment: CTParagraphStyleSpecifier { .init(16) }
    public static var lineBoundsOptions: CTParagraphStyleSpecifier { .init(17) }
    public static var count: CTParagraphStyleSpecifier { .init(18) }
}

@frozen public struct CTParagraphStyleSetting: BitwiseCopyable {
    public var spec: CTParagraphStyleSpecifier
    public var valueSize: Int
    public var value: UnsafeRawPointer

    public init(spec: CTParagraphStyleSpecifier, valueSize: Int, value: UnsafeRawPointer) {
        self.spec = spec
        self.valueSize = valueSize
        self.value = value
    }
}

/// The value of one specifier, as a style keeps it and as a read gives it back.
private enum SettingValue: Equatable {
    case byte(UInt8)
    case number(CGFloat)
    case options(UInt)
    case tabs(NSArray)

    var size: Int {
        switch self {
        case .byte: return 1
        default: return 8
        }
    }

    static func == (lhs: SettingValue, rhs: SettingValue) -> Bool {
        switch (lhs, rhs) {
        case let (.byte(a), .byte(b)): return a == b
        case let (.number(a), .number(b)): return a == b
        case let (.options(a), .options(b)): return a == b
        case let (.tabs(a), .tabs(b)): return stops(a) == stops(b)
        default: return false
        }
    }
}

private func stops(_ array: NSArray) -> [CTTextTab] {
    array.map {
        guard let tab = $0 as? CTTextTab else { nashiUnimplemented("CTParagraphStyleCreate(_:_:)") }
        return tab
    }
}

/// What a read gives for a specifier that was not set.
private nonisolated(unsafe) let defaultTabs = HostParagraphStyle.defaultTabStops.map {
    CTTextTab(alignment: .left, location: Double($0.location), options: nil)
} as NSArray

private func defaultValue(_ spec: UInt32) -> SettingValue {
    switch spec {
    case 0: return .byte(CTTextAlignment.natural.rawValue)
    case 4: return .tabs(defaultTabs)
    case 6: return .byte(0)
    case 13: return .byte(UInt8(bitPattern: -1))
    case 14: return .number(HostParagraphStyle().maximumLineSpacing)
    case 17: return .options(0)
    default: return .number(0)
    }
}

/// The deprecated line spacing is the minimum line spacing.
private func storage(_ spec: UInt32) -> UInt32 {
    spec == 10 ? CTParagraphStyleSpecifier.minimumLineSpacing.rawValue : spec
}

public class CTParagraphStyle: Hashable {
    private let values: [UInt32: SettingValue]
    internal let settings: HostParagraphStyle

    fileprivate init(_ values: [UInt32: SettingValue]) {
        self.values = values
        var settings = HostParagraphStyle()
        for (spec, value) in values {
            switch (spec, value) {
            case (0, .byte(let byte)): settings.alignment = byte
            case (1, .number(let number)): settings.firstLineHeadIndent = number
            case (2, .number(let number)): settings.headIndent = number
            case (3, .number(let number)): settings.tailIndent = number
            case (4, .tabs(let array)): settings.tabStops = stops(array).map(\.stop)
            case (5, .number(let number)): settings.defaultTabInterval = number
            case (6, .byte(let byte)): settings.lineBreakMode = byte
            case (7, .number(let number)): settings.lineHeightMultiple = number
            case (8, .number(let number)): settings.maximumLineHeight = number
            case (9, .number(let number)): settings.minimumLineHeight = number
            case (11, .number(let number)): settings.paragraphSpacing = number
            case (12, .number(let number)): settings.paragraphSpacingBefore = number
            case (13, .byte(let byte)): settings.baseWritingDirection = Int8(bitPattern: byte)
            case (14, .number(let number)): settings.maximumLineSpacing = number
            case (15, .number(let number)): settings.minimumLineSpacing = number
            case (16, .number(let number)): settings.lineSpacingAdjustment = number
            case (17, .options(let options)): settings.lineBoundsOptions = options
            default: break
            }
        }
        self.settings = settings
    }

    fileprivate func copy() -> CTParagraphStyle { CTParagraphStyle(values) }

    fileprivate func value(_ spec: UInt32) -> SettingValue { values[spec] ?? defaultValue(spec) }

    // A style that sets a specifier to its default differs from one that leaves it unset.
    public static func == (lhs: CTParagraphStyle, rhs: CTParagraphStyle) -> Bool {
        lhs === rhs || lhs.values == rhs.values
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(values.keys.sorted())
    }
}

public func CTParagraphStyleCreate(
    _ settings: UnsafePointer<CTParagraphStyleSetting>?, _ settingCount: Int
) -> CTParagraphStyle {
    var values: [UInt32: SettingValue] = [:]
    for index in 0..<(settings == nil && settingCount == 0 ? 0 : settingCount) {
        let setting = settings![index]
        let spec = storage(setting.spec.rawValue)
        guard spec < CTParagraphStyleSpecifier.count.rawValue else { continue }
        // A value of another size than the specifier's is ignored.
        let size = defaultValue(spec).size
        guard setting.valueSize == size else { continue }
        switch defaultValue(spec) {
        case .byte: values[spec] = .byte(setting.value.load(as: UInt8.self))
        case .number:
            values[spec] = .number(setting.value.loadUnaligned(as: CGFloat.self))
        case .options: values[spec] = .options(setting.value.loadUnaligned(as: UInt.self))
        case .tabs: values[spec] = .tabs(setting.value.load(as: NSArray.self))
        }
    }
    return CTParagraphStyle(values)
}

public func CTParagraphStyleCreateCopy(_ paragraphStyle: CTParagraphStyle) -> CTParagraphStyle {
    paragraphStyle.copy()
}

public func CTParagraphStyleGetValueForSpecifier(
    _ paragraphStyle: CTParagraphStyle, _ spec: CTParagraphStyleSpecifier, _ valueBufferSize: Int,
    _ valueBuffer: UnsafeMutableRawPointer
) -> Bool {
    let spec = storage(spec.rawValue)
    guard spec < CTParagraphStyleSpecifier.count.rawValue else { return false }
    let value = paragraphStyle.value(spec)
    guard valueBufferSize >= value.size else { return false }
    switch value {
    case .byte(var byte): valueBuffer.copyMemory(from: &byte, byteCount: 1)
    case .number(var number): valueBuffer.copyMemory(from: &number, byteCount: 8)
    case .options(var options): valueBuffer.copyMemory(from: &options, byteCount: 8)
    case .tabs(let array):
        // The array is the style's own, which the caller does not release.
        var reference = Unmanaged.passUnretained(array).toOpaque()
        valueBuffer.copyMemory(from: &reference, byteCount: 8)
    }
    return true
}

public func CTParagraphStyleGetTypeID() -> CFTypeID {
    UInt(bitPattern: ObjectIdentifier(CTParagraphStyle.self))
}
