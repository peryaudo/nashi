// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime
internal import NashiFontBackend
import NashiCoreTextTypes

// The app's own fonts (docs/spec/UIKit/AppFonts.md), whose paths Foundation reads.
@_silgen_name("_NashiAppFontPaths")
private func nashiAppFontPaths() -> [String]
internal var fontRegistry: FontRegistry { .shared(appFonts: nashiAppFontPaths) }

public class CTFont: Hashable {
    internal let face: FontFace
    internal let isSystem: Bool
    internal let size: CGFloat
    internal let matrix: CGAffineTransform
    internal let options: FontOptions
    /// Whether the font stands in for Helvetica, whose vertical metrics and "fi" ligature the
    /// substitute face takes (docs/spec/CoreText/StringAttributes.md O5).
    internal let isHelvetica: Bool
    internal var scale: CGFloat { size / CGFloat(face.units) }
    // Helvetica's vertical metrics are recorded in 2048ths of the size.
    private func helvetica(_ units: CGFloat, _ face: FontFace) -> CGFloat? {
        isHelvetica && face === self.face ? units * CGFloat(face.units) / 2048 : nil
    }
    internal func ascender(_ face: FontFace) -> CGFloat { helvetica(1577, face) ?? face.ascender }
    internal func descender(_ face: FontFace) -> CGFloat { helvetica(-471, face) ?? face.descender }
    internal func leading(_ face: FontFace) -> CGFloat { helvetica(0, face) ?? face.leading }
    internal var hasIdentityMatrix: Bool { matrix == .identity }
    // Widths go by the matrix's a and vertical metrics by its d, both observed positive (LineDrawing U31).
    internal var isUpright: Bool { matrix.b == 0 && matrix.c == 0 }
    internal var hasMeasurableMatrix: Bool { matrix.a > 0 && matrix.d > 0 }
    // A quarter turn leaves neither a width nor a height (FontDescriptors U16).
    private var isFlat: Bool { matrix.a == 0 && matrix.d == 0 }
    internal var horizontalScale: CGFloat { scale * matrix.a }
    internal var verticalScale: CGFloat { scale * matrix.d }

    // Vertical metrics are negated where -b outweighs the diagonal (U45). Which of a and d it has
    // to outweigh is not observed.
    fileprivate func metricScale(_ member: String) -> CGFloat {
        guard !options.isVertical else { nashiUnimplemented(member) }
        if isFlat { return 0 }
        guard hasMeasurableMatrix else { nashiUnimplemented(member) }
        if matrix.b > -min(matrix.a, matrix.d) { return verticalScale }
        guard matrix.b < -max(matrix.a, matrix.d) else { nashiUnimplemented(member) }
        return -verticalScale
    }

    // Where -b outweighs a positive diagonal the advances are not observed.
    fileprivate var scalesAdvances: Bool {
        isFlat || hasMeasurableMatrix && matrix.b > -min(matrix.a, matrix.d)
    }

    // A vertically oriented font has half the width of the face's box on either side (U17).
    fileprivate func verticalHalfWidth(_ member: String) -> CGFloat {
        guard hasIdentityMatrix, let box = face.boundingBox else { nashiUnimplemented(member) }
        return (box.high.x - box.low.x) / 2 * scale
    }

    internal init(face: FontFace, size: CGFloat, matrix: CGAffineTransform, isSystem: Bool = false,
                  options: FontOptions = FontOptions(), isHelvetica: Bool = false) {
        self.options = options
        self.isHelvetica = isHelvetica
        self.face = face
        self.isSystem = isSystem
        self.size = size
        self.matrix = matrix
    }

    public static func == (lhs: CTFont, rhs: CTFont) -> Bool {
        lhs.isSystem == rhs.isSystem && lhs.isHelvetica == rhs.isHelvetica && lhs.face.postScript == rhs.face.postScript
            && lhs.size == rhs.size && lhs.matrix == rhs.matrix && lhs.options == rhs.options
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(isSystem)
        hasher.combine(face.postScript)
        hasher.combine(size)
    }

    // Only the system font cascades: docs/spec/UIKit/system-font-fallback.md.
    internal func runs(_ text: String) -> [(face: FontFace, text: String)]? {
        // Layout with a restricted set, a fixed advance or a cascade list is not established.
        guard options == FontOptions() else { return nil }
        return face.runs(text, then: isSystem || face.isStandIn ? SystemFontFaces.cascade(bold: false) : []) {
            [$0.precomposedStringWithCanonicalMapping, $0.decomposedStringWithCanonicalMapping]
        }
    }

    /// The advance of the glyph that stands for what the font cannot show.
    internal var missingAdvance: CGFloat { face.missingAdvance * size / CGFloat(face.units) * matrix.a }

    internal func measure(_ text: String, following: String = "", member: String) -> (CGFloat, Int) {
        guard let runs = runs(text) else { nashiUnimplemented(member) }
        // The text that follows is context for the last run only, and only as far as the same face draws it.
        let next = self.runs(following)?.first
        return runs.enumerated().reduce((0, 0)) { total, item in
            let (index, run) = item
            let joins = index == runs.count - 1 && next?.face.postScript == run.face.postScript
            let (width, count) = run.face.measure(run.text, following: joins ? next?.text ?? "" : "", member: member)
            return (total.0 + width * size / CGFloat(run.face.units) * matrix.a, total.1 + count)
        }
    }
}

public func CTFontCreateWithName(
    _ name: CFString, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?
) -> CTFont {
    precondition(size.isFinite)
    let transform = fontMatrix(matrix?.pointee ?? .identity, "CTFontCreateWithName(_:_:_:)")
    let face = fontRegistry.lookup(name)
    return CTFont(face: face ?? SystemFontFaces.regular, size: size > 0 ? size : 12,
                  matrix: transform, isSystem: face == nil,
                  isHelvetica: face == nil && isUnknownName(name))
}

// A name no font has gives Helvetica (UIKit/SystemFont/named_font_name_lookup). Names with a
// leading dot are the system font's, as is the one Nashi reports for it.
private func isUnknownName(_ name: String) -> Bool { !name.hasPrefix(".") && !name.hasPrefix("NashiSystem") }

// Glyph paths show that the matrix's translation does not move them (LineDrawing U10).
internal func fontMatrix(_ matrix: CGAffineTransform, _ member: String) -> CGAffineTransform {
    var transform = matrix
    transform.tx = 0
    transform.ty = 0
    guard [transform.a, transform.b, transform.c, transform.d].allSatisfy({ $0.isFinite }) else {
        nashiUnimplemented(member)
    }
    return transform
}

public func CTFontGetSize(_ font: CTFont) -> CGFloat { font.size }
public func CTFontGetAscent(_ font: CTFont) -> CGFloat {
    if font.options.isVertical { return font.verticalHalfWidth("CTFontGetAscent(_:)") }
    let scale = font.metricScale("CTFontGetAscent(_:)")
    return font.ascender(font.face) * scale
}
public func CTFontGetDescent(_ font: CTFont) -> CGFloat {
    if font.options.isVertical { return font.verticalHalfWidth("CTFontGetDescent(_:)") }
    let scale = font.metricScale("CTFontGetDescent(_:)")
    return -font.descender(font.face) * scale
}
public func CTFontGetLeading(_ font: CTFont) -> CGFloat {
    if font.options.isVertical && font.hasIdentityMatrix { return 0 }
    let scale = font.metricScale("CTFontGetLeading(_:)")
    return font.leading(font.face) * scale
}
public func CTFontGetUnitsPerEm(_ font: CTFont) -> UInt32 { font.face.units }
public func CTFontGetCapHeight(_ font: CTFont) -> CGFloat {
    let scale = font.metricScale("CTFontGetCapHeight(_:)")
    return font.face.capHeight * scale
}
public func CTFontGetXHeight(_ font: CTFont) -> CGFloat {
    guard font.hasIdentityMatrix, !font.options.isVertical else { nashiUnimplemented("CTFontGetXHeight(_:)") }
    return font.face.xHeight * font.scale
}
public func CTFontCopyPostScriptName(_ font: CTFont) -> CFString {
    guard font.isSystem else { return font.face.postScript }
    if font.isHelvetica && font.face === SystemFontFaces.regular { return "Helvetica" }
    let selection = font.face.styleFields?.selection ?? 0
    let style = (selection & 0x20 != 0 ? "Bold" : "") + (selection & 0x01 != 0 ? "Italic" : "")
    return "NashiSystemFont-" + (style.isEmpty ? "Regular" : style)
}
public func CTFontCopyFamilyName(_ font: CTFont) -> CFString {
    font.isHelvetica ? "Helvetica" : font.isSystem ? "NashiSystemFont" : font.face.family
}
public let kCTFontAttributeName: CFString = "NSFont"

private func tableValue<Value>(_ value: Value?, _ member: String) -> Value {
    guard let value else { nashiUnimplemented(member) }
    return value
}

private func cgRect(_ box: FontBox?) -> CGRect? {
    box.map { CGRect(x: $0.low.x, y: $0.low.y, width: $0.high.x - $0.low.x, height: $0.high.y - $0.low.y) }
}

private func scaled(_ rect: CGRect, by scale: CGFloat) -> CGRect {
    CGRect(x: rect.origin.x * scale, y: rect.origin.y * scale,
           width: rect.size.width * scale, height: rect.size.height * scale)
}

public func CTFontGetBoundingBox(_ font: CTFont) -> CGRect {
    guard font.hasIdentityMatrix else { nashiUnimplemented("CTFontGetBoundingBox(_:)") }
    return scaled(tableValue(cgRect(font.face.boundingBox), "CTFontGetBoundingBox(_:)"), by: font.scale)
}
public func CTFontGetUnderlinePosition(_ font: CTFont) -> CGFloat {
    guard font.hasIdentityMatrix, !font.options.isVertical else { nashiUnimplemented("CTFontGetUnderlinePosition(_:)") }
    return tableValue(font.face.underlinePosition, "CTFontGetUnderlinePosition(_:)") * font.scale
}
public func CTFontGetUnderlineThickness(_ font: CTFont) -> CGFloat {
    guard font.hasIdentityMatrix, !font.options.isVertical else { nashiUnimplemented("CTFontGetUnderlineThickness(_:)") }
    return tableValue(font.face.underlineThickness, "CTFontGetUnderlineThickness(_:)") * font.scale
}
public func CTFontGetSlantAngle(_ font: CTFont) -> CGFloat {
    guard font.hasIdentityMatrix, !font.options.isVertical else { nashiUnimplemented("CTFontGetSlantAngle(_:)") }
    return tableValue(font.face.italicAngle, "CTFontGetSlantAngle(_:)")
}

// The names of the substitute for a system font are not the system font's.
private func name(_ id: UInt32, of font: CTFont, _ member: String) -> String? {
    guard !font.isSystem else { nashiUnimplemented(member) }
    return font.face.nameEntry(id)
}

public func CTFontCopyFullName(_ font: CTFont) -> CFString {
    let member = "CTFontCopyFullName(_:)"
    return tableValue(name(4, of: font, member), member)
}
public func CTFontCopyDisplayName(_ font: CTFont) -> CFString {
    let member = "CTFontCopyDisplayName(_:)"
    return tableValue(name(4, of: font, member), member)
}

// Name table IDs by key (spec memo U6). The style and subfamily keys are one string.
private let nameIDs: [CFString: UInt32] = [
    kCTFontCopyrightNameKey: 0, kCTFontFamilyNameKey: 1, kCTFontSubFamilyNameKey: 2,
    kCTFontUniqueNameKey: 3, kCTFontFullNameKey: 4, kCTFontVersionNameKey: 5, kCTFontPostScriptNameKey: 6,
    kCTFontTrademarkNameKey: 7, kCTFontManufacturerNameKey: 8, kCTFontDesignerNameKey: 9,
    kCTFontDescriptionNameKey: 10, kCTFontVendorURLNameKey: 11, kCTFontDesignerURLNameKey: 12,
    kCTFontLicenseNameKey: 13, kCTFontLicenseURLNameKey: 14, kCTFontSampleTextNameKey: 19,
    kCTFontPostScriptCIDNameKey: 20,
]

public func CTFontCopyName(_ font: CTFont, _ nameKey: CFString) -> CFString? {
    guard let id = nameIDs[nameKey] else { return nil }
    return name(id, of: font, "CTFontCopyName(_:_:)")
}

public func CTFontGetGlyphsForCharacters(
    _ font: CTFont, _ characters: UnsafePointer<UniChar>, _ glyphs: UnsafeMutablePointer<CGGlyph>, _ count: CFIndex
) -> Bool {
    precondition(count >= 0)
    let units = UnsafeBufferPointer(start: characters, count: count)
    var complete = true
    var index = 0
    while index < count {
        var scalar = UInt32(units[index])
        var width = 1
        if UTF16.isLeadSurrogate(units[index]), index + 1 < count, UTF16.isTrailSurrogate(units[index + 1]) {
            scalar = 0x10000 + (scalar - 0xD800) << 10 + (UInt32(units[index + 1]) - 0xDC00)
            width = 2
        }
        var glyph: UInt16?
        if font.options.characterSet?.longCharacterIsMember(scalar) != false {
            glyph = font.face.nominalGlyph(scalar)
            // Tab, the line breaks and the separators take the space glyph where the font maps none.
            if glyph == nil, spaceGlyphScalars.contains(scalar) { glyph = font.face.nominalGlyph(0x20) }
        }
        // A pair's glyph takes the first of its two slots.
        glyphs[index] = glyph ?? 0
        if width == 2 { glyphs[index + 1] = 0 }
        if glyph == nil { complete = false }
        index += width
    }
    return complete
}

// Every orientation but the vertical one measures as the horizontal one. A vertically
// oriented font measures vertically unless the horizontal one is asked for (U17).
public func CTFontGetAdvancesForGlyphs(
    _ font: CTFont, _ orientation: CTFontOrientation, _ glyphs: UnsafePointer<CGGlyph>,
    _ advances: UnsafeMutablePointer<CGSize>?, _ count: CFIndex
) -> Double {
    let member = "CTFontGetAdvancesForGlyphs(_:_:_:_:_:)"
    precondition(count >= 0)
    let vertical = orientation == .vertical || font.options.isVertical && orientation != .horizontal
    // A matrix's a widens the advances, slanted and turned ones too (FontDescriptors U16).
    guard font.hasIdentityMatrix || (!vertical && font.scalesAdvances) else {
        nashiUnimplemented(member)
    }
    if font.options.fixedAdvance != nil, vertical || !font.hasIdentityMatrix {
        nashiUnimplemented(member)
    }
    var sum: CGFloat = 0
    for index in 0..<count {
        let glyph = glyphs[index]
        var units: CGFloat = 0
        if Int(glyph) < font.face.glyphCount {
            units = font.face.horizontalAdvance(glyph)
            // A glyph without an outline keeps its horizontal advance.
            if vertical, tableValue(cgRect(font.face.glyphBox(glyph)), member) != .zero {
                units = tableValue(font.face.verticalAdvance(glyph), member)
            }
        }
        let advance = font.options.fixedAdvance ?? units * font.horizontalScale
        advances?[index] = CGSize(width: advance, height: 0)
        sum += advance
    }
    return Double(sum)
}

public func CTFontGetBoundingRectsForGlyphs(
    _ font: CTFont, _ orientation: CTFontOrientation, _ glyphs: UnsafePointer<CGGlyph>,
    _ boundingRects: UnsafeMutablePointer<CGRect>?, _ count: CFIndex
) -> CGRect {
    let member = "CTFontGetBoundingRectsForGlyphs(_:_:_:_:_:)"
    precondition(count >= 0)
    guard font.hasIdentityMatrix, !font.options.isVertical else { nashiUnimplemented(member) }
    let vertical = orientation == .vertical
    var overall = count == 0 ? CGRect.null : CGRect.zero
    for index in 0..<count {
        let glyph = glyphs[index]
        var rect = CGRect.zero
        if Int(glyph) < font.face.glyphCount {
            rect = tableValue(cgRect(font.face.glyphBox(glyph)), member)
            if vertical, rect != .zero {
                // The glyph lies on its side, hung from the ascender and centred on its advance.
                let half = (font.face.horizontalAdvance(glyph) / 2).rounded(.down)
                let ascender = tableValue(font.face.typographicAscender, member)
                rect = CGRect(x: ascender - rect.maxY, y: rect.minX - half, width: rect.height, height: rect.width)
            } else if vertical, tableValue(font.face.hasOutlineRecord(glyph), member) {
                // A glyph without a record has the zero rectangle; where a composite without an outline lies is not established.
                nashiUnimplemented(member)
            }
            rect = scaled(rect, by: font.scale)
        }
        boundingRects?[index] = rect
        if rect != .zero { overall = overall == .zero ? rect : overall.union(rect) }
    }
    return overall
}

public func CTFontCreateCopyWithAttributes(
    _ font: CTFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ attributes: CTFontDescriptor?
) -> CTFont {
    let member = "CTFontCreateCopyWithAttributes(_:_:_:_:)"
    precondition(size.isFinite)
    let transform = matrix?.pointee ?? font.matrix
    guard transform == .identity else { nashiUnimplemented(member) }
    guard let attributes else {
        return CTFont(face: font.face, size: size > 0 ? size : font.size, matrix: transform,
                      isSystem: font.isSystem, options: font.options, isHelvetica: font.isHelvetica)
    }
    // Only another face by name, with or without a size, is established.
    guard font.matrix == .identity, font.options == FontOptions(), attributes.string(kCTFontNameAttribute) != nil,
          attributes.holdsOnly([kCTFontNameAttribute, kCTFontSizeAttribute]) else {
        nashiUnimplemented(member)
    }
    return CTFontCreateWithFontDescriptor(attributes, size > 0 ? size : attributes.pointSize ?? font.size, nil)
}

public let kCTFontCopyrightNameKey: CFString = "CTFontCopyrightName"
public let kCTFontFamilyNameKey: CFString = "CTFontFamilyName"
public let kCTFontSubFamilyNameKey: CFString = "CTFontSubFamilyName"
public let kCTFontStyleNameKey: CFString = "CTFontSubFamilyName"
public let kCTFontUniqueNameKey: CFString = "CTFontUniqueName"
public let kCTFontFullNameKey: CFString = "CTFontFullName"
public let kCTFontVersionNameKey: CFString = "CTFontVersionName"
public let kCTFontPostScriptNameKey: CFString = "CTFontPostScriptName"
public let kCTFontTrademarkNameKey: CFString = "CTFontTrademarkName"
public let kCTFontManufacturerNameKey: CFString = "CTFontManufacturerName"
public let kCTFontDesignerNameKey: CFString = "CTFontDesignerName"
public let kCTFontDescriptionNameKey: CFString = "CTFontDescriptionName"
public let kCTFontVendorURLNameKey: CFString = "CTFontVendorURLName"
public let kCTFontDesignerURLNameKey: CFString = "CTFontDesignerURLName"
public let kCTFontLicenseNameKey: CFString = "CTFontLicenseNameName"
public let kCTFontLicenseURLNameKey: CFString = "CTFontLicenseURLName"
public let kCTFontSampleTextNameKey: CFString = "CTFontSampleTextName"
public let kCTFontPostScriptCIDNameKey: CFString = "CTFontPostScriptCIDName"
