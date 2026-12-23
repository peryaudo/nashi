// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime
internal import NashiFontBackend

/// What a descriptor's attributes change in a font beyond its face, size and matrix.
internal struct FontOptions: Equatable {
    var characterSet: NSCharacterSet?
    var fixedAdvance: CGFloat?
    var cascadeList: NSArray?
    var isVertical = false

    static func == (lhs: FontOptions, rhs: FontOptions) -> Bool {
        lhs.characterSet == rhs.characterSet && lhs.fixedAdvance == rhs.fixedAdvance && lhs.cascadeList == rhs.cascadeList
            && lhs.isVertical == rhs.isVertical
    }
}

// Tab, the line breaks and the separators: the font answers them with its space glyph.
internal let spaceGlyphScalars: [UInt32] = [0x09, 0x0A, 0x0D, 0x2028, 0x2029]

internal func tableTag(_ name: String) -> UInt32 {
    name.utf8.reduce(0) { $0 << 8 | UInt32($1) }
}

extension FontFace {
    internal func symbolicTraits(_ member: String) -> CTFontSymbolicTraits {
        // Width classes but the normal one and color glyphs are not established.
        guard let fields = styleFields, fields.width == 5, let fixedPitch = isFixedPitch,
              !["COLR", "CBDT", "sbix"].contains(where: { hasTable(tableTag($0)) }) else {
            nashiUnimplemented(member)
        }
        var traits: CTFontSymbolicTraits = []
        if fields.selection & 0x20 != 0 { traits.insert(.traitBold) }
        if fields.selection & 0x01 != 0 { traits.insert(.traitItalic) }
        if fixedPitch { traits.insert(.traitMonoSpace) }
        // The high byte of sFamilyClass is the stylistic class; 6, 11, 13 and 14 are reserved.
        let familyClass = UInt32(fields.familyClass >> 8)
        guard familyClass <= 12, familyClass != 6, familyClass != 11 else { nashiUnimplemented(member) }
        return traits.union(CTFontSymbolicTraits(rawValue: familyClass << UInt32(kCTFontClassMaskShift)))
    }

    internal func weightTrait(_ member: String) -> Double {
        switch styleFields?.weight {
        case 400: return 0
        case 700: return 0.4
        default: nashiUnimplemented(member)
        }
    }

    internal func traits(_ member: String) -> NSDictionary {
        guard italicAngle == 0 else { nashiUnimplemented(member) }
        let traits: [String: Any] = [
            kCTFontSymbolicTrait: NSNumber(value: symbolicTraits(member).rawValue),
            kCTFontWeightTrait: NSNumber(value: weightTrait(member)),
            kCTFontWidthTrait: NSNumber(value: 0.0),
            kCTFontSlantTrait: NSNumber(value: 0.0),
        ]
        return traits as NSDictionary
    }

    internal func characterSet(restrictedTo only: NSCharacterSet?) -> NSCharacterSet {
        let set = NSMutableCharacterSet()
        for range in scalarRanges {
            set.addCharacters(in: NSRange(location: Int(range.lowerBound), length: range.count))
        }
        var others = variationSelectors
        if nominalGlyph(0x20) != nil { others += spaceGlyphScalars }
        // Unmapped characters the set holds beside a mapped relative (U23).
        for (mapped, added) in [(0x2D, [0x2010, 0x2011]), (0x3A, [0xA789]), (0x200B, [0x2060, 0xFEFF])] as [(UInt32, [UInt32])]
        where nominalGlyph(mapped) != nil {
            others += added
        }
        for scalar in others {
            set.addCharacters(in: NSRange(location: Int(scalar), length: 1))
        }
        if let only { set.formIntersection(with: only as CharacterSet) }
        return set.copy() as! NSCharacterSet
    }

    /// The face of `family` with this face's bold and italic.
    internal func counterpart(family: String, _ member: String) -> FontFace? {
        let style: CTFontSymbolicTraits = [.traitBold, .traitItalic]
        let own = symbolicTraits(member).intersection(style)
        return fontRegistry.faces(family: family).first { $0.symbolicTraits(member).intersection(style) == own }
    }

    /// The face of this family with the bits of `mask` taken from `value`.
    internal func counterpart(_ value: CTFontSymbolicTraits, _ mask: CTFontSymbolicTraits, _ member: String) -> FontFace? {
        let style: CTFontSymbolicTraits = [.traitBold, .traitItalic]
        guard mask.isSubset(of: style) else { nashiUnimplemented(member) }
        let wanted = symbolicTraits(member).intersection(style).subtracting(mask).union(value.intersection(mask))
        return fontRegistry.faces(family: family).first { $0.symbolicTraits(member).intersection(style) == wanted }
    }
}

// The substitute for a system font answers for itself, not for the system font.
private func own(_ font: CTFont, _ member: String) -> FontFace {
    guard !font.isSystem else { nashiUnimplemented(member) }
    return font.face
}

// The matrix attribute is the bytes of a CGAffineTransform.
private func matrixAttribute(_ descriptor: CTFontDescriptor, _ member: String) -> CGAffineTransform? {
    guard let value = descriptor[kCTFontMatrixAttribute] else { return nil }
    guard let data = value as? Data, data.count == MemoryLayout<CGAffineTransform>.size else {
        nashiUnimplemented(member)
    }
    return data.withUnsafeBytes { $0.loadUnaligned(as: CGAffineTransform.self) }
}

private func options(_ descriptor: CTFontDescriptor, _ member: String) -> FontOptions {
    var options = FontOptions()
    if let value = descriptor[kCTFontOrientationAttribute] {
        guard let number = value as? NSNumber,
              let orientation = [CTFontOrientation.default, .horizontal, .vertical].first(where: {
                  Double($0.rawValue) == number.doubleValue
              }) else {
            nashiUnimplemented(member)
        }
        options.isVertical = orientation == .vertical
    }
    if let value = descriptor[kCTFontCharacterSetAttribute] {
        guard let set = value as? NSCharacterSet else { nashiUnimplemented(member) }
        options.characterSet = (set.copy() as! NSCharacterSet)
    }
    if let value = descriptor[kCTFontFixedAdvanceAttribute] {
        guard let number = value as? NSNumber, number.doubleValue.isFinite, number.doubleValue > 0 else {
            nashiUnimplemented(member)
        }
        options.fixedAdvance = CGFloat(number.doubleValue)
    }
    if let value = descriptor[kCTFontCascadeListAttribute] {
        guard let list = value as? NSArray else { nashiUnimplemented(member) }
        options.cascadeList = (list.copy() as! NSArray)
    }
    return options
}

public func CTFontCreateWithFontDescriptor(
    _ descriptor: CTFontDescriptor, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?
) -> CTFont {
    let member = "CTFontCreateWithFontDescriptor(_:_:_:)"
    precondition(size.isFinite)
    precondition(descriptor[kCTFontTraitsAttribute].map { $0 is NSDictionary } != false,
                 "\(member): the traits attribute is not a dictionary")
    if size < 0 && descriptor.pointSize != nil { nashiUnimplemented(member) }
    let face: FontFace?
    switch descriptor.match(nameDecides: true, member) {
    case .unconstrained: face = nil
    case .faces(let faces): face = faces.first
    case .unmatched: nashiUnimplemented(member)
    }
    let transform = matrix?.pointee ?? matrixAttribute(descriptor, member) ?? .identity
    let points = size > 0 ? size : descriptor.pointSize ?? 12
    guard points.isFinite else { nashiUnimplemented(member) }
    return CTFont(face: face ?? SystemFontFaces.regular, size: points,
                  matrix: fontMatrix(transform, member), isSystem: face == nil,
                  options: options(descriptor, member))
}

public func CTFontCopyFontDescriptor(_ font: CTFont) -> CTFontDescriptor {
    var attributes: [String: Any] = [
        kCTFontNameAttribute: CTFontCopyPostScriptName(font),
        kCTFontSizeAttribute: NSNumber(value: Double(font.size)),
    ]
    if !font.hasIdentityMatrix {
        attributes[kCTFontMatrixAttribute] = withUnsafeBytes(of: font.matrix) { Data($0) }
    }
    attributes[kCTFontCharacterSetAttribute] = font.options.characterSet
    attributes[kCTFontFixedAdvanceAttribute] = font.options.fixedAdvance.map { NSNumber(value: Double($0)) }
    attributes[kCTFontCascadeListAttribute] = font.options.cascadeList
    if font.options.isVertical {
        attributes[kCTFontOrientationAttribute] = NSNumber(value: CTFontOrientation.vertical.rawValue)
    }
    return CTFontDescriptor(attributes as NSDictionary)
}

public func CTFontGetSymbolicTraits(_ font: CTFont) -> CTFontSymbolicTraits {
    let member = "CTFontGetSymbolicTraits(_:)"
    return own(font, member).symbolicTraits(member)
}

public func CTFontCopyTraits(_ font: CTFont) -> CFDictionary {
    let member = "CTFontCopyTraits(_:)"
    return own(font, member).traits(member) as CFDictionary
}

private func copy(_ font: CTFont, face: FontFace, size: CGFloat, matrix: CGAffineTransform, _ member: String) -> CTFont {
    precondition(size.isFinite)
    guard font.options == FontOptions() else { nashiUnimplemented(member) }
    return CTFont(face: face, size: size > 0 ? size : font.size, matrix: fontMatrix(matrix, member))
}

public func CTFontCreateCopyWithSymbolicTraits(
    _ font: CTFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ symTraitValue: CTFontSymbolicTraits, _ symTraitMask: CTFontSymbolicTraits
) -> CTFont? {
    let member = "CTFontCreateCopyWithSymbolicTraits(_:_:_:_:_:)"
    let face = own(font, member)
    let found = symTraitMask.isEmpty ? face : face.counterpart(symTraitValue, symTraitMask, member)
    return found.map { copy(font, face: $0, size: size, matrix: matrix?.pointee ?? font.matrix, member) }
}

public func CTFontCreateCopyWithFamily(
    _ font: CTFont, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ family: CFString
) -> CTFont? {
    let member = "CTFontCreateCopyWithFamily(_:_:_:_:)"
    // Without a matrix the copy has none, not the original's (U21).
    return own(font, member).counterpart(family: family, member).map {
        copy(font, face: $0, size: size, matrix: matrix?.pointee ?? .identity, member)
    }
}

public func CTFontGetGlyphCount(_ font: CTFont) -> CFIndex {
    own(font, "CTFontGetGlyphCount(_:)").glyphCount
}

public func CTFontCopyCharacterSet(_ font: CTFont) -> CFCharacterSet {
    own(font, "CTFontCopyCharacterSet(_:)").characterSet(restrictedTo: font.options.characterSet)
}

public func CTFontCopyTable(
    _ font: CTFont, _ table: CTFontTableTag, _ options: CTFontTableOptions
) -> CFData? {
    own(font, "CTFontCopyTable(_:_:_:)").tableBytes(table).map { Data($0) as CFData }
}
