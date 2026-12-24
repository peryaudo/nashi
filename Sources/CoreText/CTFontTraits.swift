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

// Attributes that would change the font and are not applied.
private let unappliedKeys = [
    kCTFontFeaturesAttribute, kCTFontFeatureSettingsAttribute, kCTFontVariationAttribute,
    kCTFontBaselineAdjustAttribute, kCTFontLanguagesAttribute,
]

// The best match among the faces of a family: the fewest asked-for symbolic traits missing, then
// the nearest weight, then the family's order. A style no face has gives the default font (U15).
private func best(_ family: [FontFace], _ descriptor: CTFontDescriptor, _ member: String) -> FontFace? {
    let style = descriptor.string(kCTFontStyleNameAttribute)?.lowercased()
    let faces = family.filter { style == nil || $0.subfamily.lowercased() == style }
    var symbolic: CTFontSymbolicTraits = []
    var weight: Double?
    if let value = descriptor[kCTFontTraitsAttribute] as? NSDictionary {
        for case let key as String in value.allKeys {
            guard [kCTFontSymbolicTrait, kCTFontWeightTrait, kCTFontWidthTrait, kCTFontSlantTrait].contains(key) else {
                continue
            }
            guard let number = value[key] as? NSNumber, number.doubleValue.isFinite else { nashiUnimplemented(member) }
            switch key {
            case kCTFontSymbolicTrait: symbolic = CTFontSymbolicTraits(rawValue: number.uint32Value)
            case kCTFontWeightTrait: weight = number.doubleValue
            // A width or slant chooses nothing where no face has one.
            case kCTFontWidthTrait:
                if number.doubleValue != 0 && !faces.allSatisfy({ $0.styleFields?.width == 5 }) { nashiUnimplemented(member) }
            default:
                if number.doubleValue != 0 && !faces.allSatisfy({ $0.italicAngle == 0 }) { nashiUnimplemented(member) }
            }
        }
    }
    // The vertical trait asks for another orientation, not for another face.
    if symbolic.contains(.traitVertical) { nashiUnimplemented(member) }
    func distance(_ face: FontFace) -> (Int, Double) {
        let missing = symbolic.isEmpty ? 0 : symbolic.subtracting(face.symbolicTraits(member)).rawValue.nonzeroBitCount
        return (missing, weight.map { abs(face.weightTrait(member) - $0) } ?? 0)
    }
    return faces.min { distance($0) < distance($1) }
}

// With no name or family, symbolic traits still choose among the registered faces: one that has
// them all and the fewest others besides its class. A weight or a style alone chooses nothing (U15).
private func traitFace(_ descriptor: CTFontDescriptor, _ member: String) -> FontFace? {
    guard let traits = descriptor[kCTFontTraitsAttribute] as? NSDictionary,
          let value = traits[kCTFontSymbolicTrait] else { return nil }
    guard let number = value as? NSNumber else { nashiUnimplemented(member) }
    let asked = CTFontSymbolicTraits(rawValue: number.uint32Value)
    if asked.contains(.traitVertical) { nashiUnimplemented(member) }
    guard !asked.isEmpty else { return nil }
    let matches = fontRegistry.registeredFaces().compactMap { face -> (others: Int, face: FontFace)? in
        let own = face.symbolicTraits(member)
        guard own.isSuperset(of: asked) else { return nil }
        return (own.subtracting(asked.union(.traitClassMask)).rawValue.nonzeroBitCount, face)
    }
    return matches.min { ($0.others, $0.face.postScript) < ($1.others, $1.face.postScript) }?.face
}

// The face a font is made of, or nil for the default font. A name decides it (U8).
private func creationFace(_ descriptor: CTFontDescriptor, _ member: String) -> FontFace? {
    for key in [kCTFontNameAttribute, kCTFontFamilyNameAttribute, kCTFontStyleNameAttribute]
    where descriptor[key] != nil && descriptor.string(key) == nil {
        nashiUnimplemented(member)
    }
    if let name = descriptor.string(kCTFontNameAttribute) { return fontRegistry.lookup(name) }
    if let family = descriptor.string(kCTFontFamilyNameAttribute) {
        return best(fontRegistry.faces(family: family), descriptor, member)
    }
    // A URL or a display name alone picks a face, which is not implemented.
    if descriptor[kCTFontURLAttribute] != nil || descriptor[kCTFontDisplayNameAttribute] != nil {
        nashiUnimplemented(member)
    }
    return traitFace(descriptor, member)
}

// The default font, in the bold and italic that symbolic traits without a name or family ask for.
private func defaultFace(_ descriptor: CTFontDescriptor) -> FontFace {
    var asked: CTFontSymbolicTraits = []
    if descriptor[kCTFontNameAttribute] == nil, descriptor[kCTFontFamilyNameAttribute] == nil,
       let traits = descriptor[kCTFontTraitsAttribute] as? NSDictionary,
       let number = traits[kCTFontSymbolicTrait] as? NSNumber {
        asked = CTFontSymbolicTraits(rawValue: number.uint32Value)
    }
    switch (asked.contains(.traitBold), asked.contains(.traitItalic)) {
    case (false, false): return SystemFontFaces.regular
    case (true, false): return SystemFontFaces.bold
    case (false, true): return SystemFontFaces.italic
    case (true, true): return SystemFontFaces.boldItalic
    }
}

private func options(_ descriptor: CTFontDescriptor, _ member: String) -> FontOptions {
    if unappliedKeys.contains(where: { descriptor[$0] != nil }) { nashiUnimplemented(member) }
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
    let face = creationFace(descriptor, member)
    let transform = matrix?.pointee ?? matrixAttribute(descriptor, member) ?? .identity
    let points = size > 0 ? size : descriptor.pointSize ?? 12
    guard points.isFinite else { nashiUnimplemented(member) }
    return CTFont(face: face ?? defaultFace(descriptor), size: points,
                  matrix: fontMatrix(transform, member), isSystem: face == nil,
                  options: options(descriptor, member),
                  isHelvetica: face == nil && nashiGivesHelvetica(descriptor.string(kCTFontNameAttribute)))
}

public func CTFontCopyFontDescriptor(_ font: CTFont) -> CTFontDescriptor {
    // A name does not bring the default font's bold or italic back.
    if font.isSystem && !font.nashiNameRestoresDefaultFace {
        nashiUnimplemented("CTFontCopyFontDescriptor(_:)")
    }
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
    // The default font answers with its substitute's traits (U15).
    return font.face.symbolicTraits(member)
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
