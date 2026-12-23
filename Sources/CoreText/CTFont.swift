// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime
internal import NashiFontBackend

// The app's own fonts (docs/spec/UIKit/AppFonts.md), whose paths Foundation reads.
@_silgen_name("_NashiAppFontPaths")
private func nashiAppFontPaths() -> [String]
internal var fontRegistry: FontRegistry { .shared(appFonts: nashiAppFontPaths) }

public class CTFont: Hashable {
    internal let face: FontFace
    internal let isSystem: Bool
    internal let size: CGFloat
    internal let matrix: CGAffineTransform
    internal var scale: CGFloat { size / CGFloat(face.units) }

    internal init(face: FontFace, size: CGFloat, matrix: CGAffineTransform, isSystem: Bool = false) {
        self.face = face
        self.isSystem = isSystem
        self.size = size
        self.matrix = matrix
    }

    public static func == (lhs: CTFont, rhs: CTFont) -> Bool {
        lhs.isSystem == rhs.isSystem && lhs.face.postScript == rhs.face.postScript && lhs.size == rhs.size && lhs.matrix == rhs.matrix
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(isSystem)
        hasher.combine(face.postScript)
        hasher.combine(size)
    }

    // Only the system font cascades: docs/spec/UIKit/system-font-fallback.md.
    internal func runs(_ text: String) -> [(face: FontFace, text: String)]? {
        face.runs(text, then: isSystem ? SystemFontFaces.cascade(bold: false) : []) {
            [$0.precomposedStringWithCanonicalMapping, $0.decomposedStringWithCanonicalMapping]
        }
    }

    internal func measure(_ text: String, following: String = "", member: String) -> (CGFloat, Int) {
        guard let runs = runs(text) else { nashiUnimplemented(member) }
        // The text that follows is context for the last run only, and only as far as the same face draws it.
        let next = self.runs(following)?.first
        return runs.enumerated().reduce((0, 0)) { total, item in
            let (index, run) = item
            let joins = index == runs.count - 1 && next?.face.postScript == run.face.postScript
            let (width, count) = run.face.measure(run.text, following: joins ? next?.text ?? "" : "", member: member)
            return (total.0 + width * size / CGFloat(run.face.units), total.1 + count)
        }
    }
}

public func CTFontCreateWithName(
    _ name: CFString, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?
) -> CTFont {
    precondition(size.isFinite && size >= 0)
    let transform = matrix?.pointee ?? .identity
    guard transform == .identity else { nashiUnimplemented("CTFontCreateWithName(_:_:_:)") }
    let face = fontRegistry.lookup(name)
    return CTFont(face: face ?? SystemFontFaces.regular, size: size == 0 ? 12 : size,
                  matrix: transform, isSystem: face == nil)
}

public func CTFontGetSize(_ font: CTFont) -> CGFloat { font.size }
public func CTFontGetAscent(_ font: CTFont) -> CGFloat {
    font.face.ascender * font.scale
}
public func CTFontGetDescent(_ font: CTFont) -> CGFloat {
    -font.face.descender * font.scale
}
public func CTFontGetLeading(_ font: CTFont) -> CGFloat {
    font.face.leading * font.scale
}
public func CTFontGetUnitsPerEm(_ font: CTFont) -> UInt32 { font.face.units }
public func CTFontGetCapHeight(_ font: CTFont) -> CGFloat {
    font.face.capHeight * font.scale
}
public func CTFontGetXHeight(_ font: CTFont) -> CGFloat {
    font.face.xHeight * font.scale
}
public func CTFontCopyPostScriptName(_ font: CTFont) -> CFString { font.isSystem ? "NashiSystemFont-Regular" : font.face.postScript }
public func CTFontCopyFamilyName(_ font: CTFont) -> CFString { font.isSystem ? "NashiSystemFont" : font.face.family }
public let kCTFontAttributeName: CFString = "NSFont"

public func CTFontGetBoundingBox(_ font: CTFont) -> CGRect {
    nashiUnimplemented("CTFontGetBoundingBox(_:)")
}
public func CTFontGetUnderlinePosition(_ font: CTFont) -> CGFloat {
    nashiUnimplemented("CTFontGetUnderlinePosition(_:)")
}
public func CTFontGetUnderlineThickness(_ font: CTFont) -> CGFloat {
    nashiUnimplemented("CTFontGetUnderlineThickness(_:)")
}
public func CTFontGetSlantAngle(_ font: CTFont) -> CGFloat {
    nashiUnimplemented("CTFontGetSlantAngle(_:)")
}
public func CTFontCopyFullName(_ font: CTFont) -> CFString {
    nashiUnimplemented("CTFontCopyFullName(_:)")
}
public func CTFontCopyDisplayName(_ font: CTFont) -> CFString {
    nashiUnimplemented("CTFontCopyDisplayName(_:)")
}
public func CTFontCopyName(_ font: CTFont, _ nameKey: CFString) -> CFString? {
    nashiUnimplemented("CTFontCopyName(_:_:)")
}
public func CTFontGetGlyphsForCharacters(
    _ font: CTFont, _ characters: UnsafePointer<UniChar>, _ glyphs: UnsafeMutablePointer<CGGlyph>, _ count: CFIndex
) -> Bool {
    nashiUnimplemented("CTFontGetGlyphsForCharacters(_:_:_:_:)")
}
public func CTFontGetAdvancesForGlyphs(
    _ font: CTFont, _ orientation: CTFontOrientation, _ glyphs: UnsafePointer<CGGlyph>,
    _ advances: UnsafeMutablePointer<CGSize>?, _ count: CFIndex
) -> Double {
    nashiUnimplemented("CTFontGetAdvancesForGlyphs(_:_:_:_:_:)")
}
public func CTFontGetBoundingRectsForGlyphs(
    _ font: CTFont, _ orientation: CTFontOrientation, _ glyphs: UnsafePointer<CGGlyph>,
    _ boundingRects: UnsafeMutablePointer<CGRect>?, _ count: CFIndex
) -> CGRect {
    nashiUnimplemented("CTFontGetBoundingRectsForGlyphs(_:_:_:_:_:)")
}
public func CTFontCreateCopyWithAttributes(
    _ font: CTFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ attributes: CTFontDescriptor?
) -> CTFont {
    nashiUnimplemented("CTFontCreateCopyWithAttributes(_:_:_:_:)")
}
public var kCTFontCopyrightNameKey: CFString { nashiUnimplemented("kCTFontCopyrightNameKey") }
public var kCTFontFamilyNameKey: CFString { nashiUnimplemented("kCTFontFamilyNameKey") }
public var kCTFontSubFamilyNameKey: CFString { nashiUnimplemented("kCTFontSubFamilyNameKey") }
public var kCTFontStyleNameKey: CFString { nashiUnimplemented("kCTFontStyleNameKey") }
public var kCTFontUniqueNameKey: CFString { nashiUnimplemented("kCTFontUniqueNameKey") }
public var kCTFontFullNameKey: CFString { nashiUnimplemented("kCTFontFullNameKey") }
public var kCTFontVersionNameKey: CFString { nashiUnimplemented("kCTFontVersionNameKey") }
public var kCTFontPostScriptNameKey: CFString { nashiUnimplemented("kCTFontPostScriptNameKey") }
public var kCTFontTrademarkNameKey: CFString { nashiUnimplemented("kCTFontTrademarkNameKey") }
public var kCTFontManufacturerNameKey: CFString { nashiUnimplemented("kCTFontManufacturerNameKey") }
public var kCTFontDesignerNameKey: CFString { nashiUnimplemented("kCTFontDesignerNameKey") }
public var kCTFontDescriptionNameKey: CFString { nashiUnimplemented("kCTFontDescriptionNameKey") }
public var kCTFontVendorURLNameKey: CFString { nashiUnimplemented("kCTFontVendorURLNameKey") }
public var kCTFontDesignerURLNameKey: CFString { nashiUnimplemented("kCTFontDesignerURLNameKey") }
public var kCTFontLicenseNameKey: CFString { nashiUnimplemented("kCTFontLicenseNameKey") }
public var kCTFontLicenseURLNameKey: CFString { nashiUnimplemented("kCTFontLicenseURLNameKey") }
public var kCTFontSampleTextNameKey: CFString { nashiUnimplemented("kCTFontSampleTextNameKey") }
public var kCTFontPostScriptCIDNameKey: CFString { nashiUnimplemented("kCTFontPostScriptCIDNameKey") }
