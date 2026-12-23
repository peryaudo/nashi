// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime

public typealias CFSet = NSSet
public typealias CFCharacterSet = NSCharacterSet

public class CTFontDescriptor: Hashable {
    public static func == (lhs: CTFontDescriptor, rhs: CTFontDescriptor) -> Bool {
        nashiUnimplemented("CTFontDescriptor.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CTFontDescriptor.hash(into:)")
    }
}

public func CTFontDescriptorCreateWithNameAndSize(_ name: CFString, _ size: CGFloat) -> CTFontDescriptor {
    nashiUnimplemented("CTFontDescriptorCreateWithNameAndSize(_:_:)")
}

public func CTFontDescriptorCreateWithAttributes(_ attributes: CFDictionary) -> CTFontDescriptor {
    nashiUnimplemented("CTFontDescriptorCreateWithAttributes(_:)")
}

public func CTFontDescriptorCreateCopyWithAttributes(
    _ original: CTFontDescriptor, _ attributes: CFDictionary
) -> CTFontDescriptor {
    nashiUnimplemented("CTFontDescriptorCreateCopyWithAttributes(_:_:)")
}

public func CTFontDescriptorCreateCopyWithFamily(
    _ original: CTFontDescriptor, _ family: CFString
) -> CTFontDescriptor? {
    nashiUnimplemented("CTFontDescriptorCreateCopyWithFamily(_:_:)")
}

public func CTFontDescriptorCreateCopyWithSymbolicTraits(
    _ original: CTFontDescriptor, _ symTraitValue: CTFontSymbolicTraits, _ symTraitMask: CTFontSymbolicTraits
) -> CTFontDescriptor? {
    nashiUnimplemented("CTFontDescriptorCreateCopyWithSymbolicTraits(_:_:_:)")
}

public func CTFontDescriptorCreateMatchingFontDescriptors(
    _ descriptor: CTFontDescriptor, _ mandatoryAttributes: CFSet?
) -> CFArray? {
    nashiUnimplemented("CTFontDescriptorCreateMatchingFontDescriptors(_:_:)")
}

public func CTFontDescriptorCreateMatchingFontDescriptor(
    _ descriptor: CTFontDescriptor, _ mandatoryAttributes: CFSet?
) -> CTFontDescriptor? {
    nashiUnimplemented("CTFontDescriptorCreateMatchingFontDescriptor(_:_:)")
}

public func CTFontDescriptorCopyAttributes(_ descriptor: CTFontDescriptor) -> CFDictionary {
    nashiUnimplemented("CTFontDescriptorCopyAttributes(_:)")
}

public func CTFontDescriptorCopyAttribute(
    _ descriptor: CTFontDescriptor, _ attribute: CFString
) -> CFTypeRef? {
    nashiUnimplemented("CTFontDescriptorCopyAttribute(_:_:)")
}

public func CTFontDescriptorGetTypeID() -> CFTypeID {
    nashiUnimplemented("CTFontDescriptorGetTypeID()")
}

public func CTFontCreateWithFontDescriptor(
    _ descriptor: CTFontDescriptor, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?
) -> CTFont {
    nashiUnimplemented("CTFontCreateWithFontDescriptor(_:_:_:)")
}

public func CTFontCopyFontDescriptor(_ font: CTFont) -> CTFontDescriptor {
    nashiUnimplemented("CTFontCopyFontDescriptor(_:)")
}

public func CTFontGetSymbolicTraits(_ font: CTFont) -> CTFontSymbolicTraits {
    nashiUnimplemented("CTFontGetSymbolicTraits(_:)")
}

public func CTFontCopyTraits(_ font: CTFont) -> CFDictionary {
    nashiUnimplemented("CTFontCopyTraits(_:)")
}

public func CTFontCreateCopyWithSymbolicTraits(
    _ font: CTFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ symTraitValue: CTFontSymbolicTraits, _ symTraitMask: CTFontSymbolicTraits
) -> CTFont? {
    nashiUnimplemented("CTFontCreateCopyWithSymbolicTraits(_:_:_:_:_:)")
}

public func CTFontCreateCopyWithFamily(
    _ font: CTFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ family: CFString
) -> CTFont? {
    nashiUnimplemented("CTFontCreateCopyWithFamily(_:_:_:_:)")
}

public func CTFontGetGlyphCount(_ font: CTFont) -> CFIndex {
    nashiUnimplemented("CTFontGetGlyphCount(_:)")
}

public func CTFontCopyCharacterSet(_ font: CTFont) -> CFCharacterSet {
    nashiUnimplemented("CTFontCopyCharacterSet(_:)")
}

public func CTFontCopyTable(
    _ font: CTFont, _ table: CTFontTableTag, _ options: CTFontTableOptions
) -> CFData? {
    nashiUnimplemented("CTFontCopyTable(_:_:_:)")
}
