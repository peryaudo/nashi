// SPDX-License-Identifier: Apache-2.0

// Fonts by name and their metrics (docs/spec/CoreText/LineMeasure.md).
import CoreGraphics
import Foundation
internal import NashiRuntime

public class CTFont {}

extension CTFont: Equatable {
    public static func == (lhs: CTFont, rhs: CTFont) -> Bool {
        nashiUnimplemented("CTFont.==(_:_:)")
    }
}

extension CTFont: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CTFont.hash(into:)")
    }
}

public func CTFontCreateWithName(
    _ name: CFString,
    _ size: CGFloat,
    _ matrix: UnsafePointer<CGAffineTransform>?
) -> CTFont {
    nashiUnimplemented("CTFontCreateWithName(_:_:_:)")
}

public func CTFontGetSize(_ font: CTFont) -> CGFloat {
    nashiUnimplemented("CTFontGetSize(_:)")
}

public func CTFontGetAscent(_ font: CTFont) -> CGFloat {
    nashiUnimplemented("CTFontGetAscent(_:)")
}

public func CTFontGetDescent(_ font: CTFont) -> CGFloat {
    nashiUnimplemented("CTFontGetDescent(_:)")
}

public func CTFontGetLeading(_ font: CTFont) -> CGFloat {
    nashiUnimplemented("CTFontGetLeading(_:)")
}

public func CTFontGetUnitsPerEm(_ font: CTFont) -> UInt32 {
    nashiUnimplemented("CTFontGetUnitsPerEm(_:)")
}

public func CTFontGetCapHeight(_ font: CTFont) -> CGFloat {
    nashiUnimplemented("CTFontGetCapHeight(_:)")
}

public func CTFontGetXHeight(_ font: CTFont) -> CGFloat {
    nashiUnimplemented("CTFontGetXHeight(_:)")
}

public func CTFontCopyPostScriptName(_ font: CTFont) -> CFString {
    nashiUnimplemented("CTFontCopyPostScriptName(_:)")
}

public func CTFontCopyFamilyName(_ font: CTFont) -> CFString {
    nashiUnimplemented("CTFontCopyFamilyName(_:)")
}

public var kCTFontAttributeName: CFString {
    nashiUnimplemented("kCTFontAttributeName")
}
