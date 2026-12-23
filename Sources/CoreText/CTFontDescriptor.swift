// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime
internal import NashiFontBackend

public typealias CFSet = NSSet
public typealias CFCharacterSet = NSCharacterSet

public class CTFontDescriptor: Hashable {
    // The attributes as given: docs/spec/CoreText/FontDescriptors.md U7.
    internal let attributes: NSDictionary

    internal init(_ attributes: NSDictionary) {
        self.attributes = attributes.copy() as! NSDictionary
    }

    internal convenience init(name: String, size: Any? = nil) {
        var attributes: [String: Any] = [kCTFontNameAttribute: name]
        attributes[kCTFontSizeAttribute] = size
        self.init(attributes as NSDictionary)
    }

    public static func == (lhs: CTFontDescriptor, rhs: CTFontDescriptor) -> Bool {
        lhs.attributes.isEqual(rhs.attributes)
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(attributes.count)
        hasher.combine(string(kCTFontNameAttribute))
        hasher.combine(pointSize)
    }

    internal subscript(key: String) -> Any? { attributes[key] }
    internal func string(_ key: String) -> String? { self[key] as? String }

    /// The size attribute, when it is a positive number (U8).
    internal var pointSize: CGFloat? {
        guard let number = self[kCTFontSizeAttribute] as? NSNumber, number.doubleValue > 0 else { return nil }
        return CGFloat(number.doubleValue)
    }

    internal func holdsOnly(_ keys: [String]) -> Bool {
        attributes.allKeys.allSatisfy { ($0 as? String).map(keys.contains) == true }
    }

    internal func adding(_ other: NSDictionary) -> CTFontDescriptor {
        let merged = NSMutableDictionary(dictionary: attributes as! [AnyHashable: Any])
        merged.addEntries(from: other as! [AnyHashable: Any])
        return CTFontDescriptor(merged)
    }
}

// The attributes that choose a face.
private let faceKeys = [kCTFontNameAttribute, kCTFontFamilyNameAttribute, kCTFontStyleNameAttribute, kCTFontTraitsAttribute]
private let matchingKeys = faceKeys + [kCTFontSizeAttribute]

/// What the registered faces offer a descriptor.
internal enum FaceMatch {
    /// The descriptor names no face, family, style or trait.
    case unconstrained
    case faces([FontFace])
    /// The family has faces, but none with the style or traits under this key.
    case unmatched(key: String)
}

extension CTFontDescriptor {
    // A trait dictionary states symbolic bold and italic, or a weight.
    private func accepts(_ face: FontFace, _ member: String) -> Bool {
        guard let value = self[kCTFontTraitsAttribute] else { return true }
        guard let traits = value as? NSDictionary else { nashiUnimplemented(member) }
        return traits.allKeys.allSatisfy { key in
            guard let key = key as? String, let number = traits[key] as? NSNumber else { nashiUnimplemented(member) }
            switch key {
            case kCTFontSymbolicTrait:
                let asked = CTFontSymbolicTraits(rawValue: number.uint32Value)
                guard asked.isSubset(of: [.traitBold, .traitItalic]) else { nashiUnimplemented(member) }
                return face.symbolicTraits(member).isSuperset(of: asked)
            case kCTFontWeightTrait:
                return face.weightTrait(member) == number.doubleValue
            default:
                nashiUnimplemented(member)
            }
        }
    }

    /// `nameDecides` leaves the traits beside a name unread, as making a font does (U8).
    internal func match(nameDecides: Bool, _ member: String) -> FaceMatch {
        let family = string(kCTFontFamilyNameAttribute)?.lowercased()
        let style = string(kCTFontStyleNameAttribute)?.lowercased()
        for key in [kCTFontNameAttribute, kCTFontFamilyNameAttribute, kCTFontStyleNameAttribute]
        where self[key] != nil && string(key) == nil {
            nashiUnimplemented(member)
        }
        if let name = string(kCTFontNameAttribute) {
            guard let face = fontRegistry.lookup(name) else { return .faces([]) }
            // Full and family names under the name attribute are not established.
            if !nameDecides && face.postScript.lowercased() != name.lowercased() { nashiUnimplemented(member) }
            guard family == nil || face.family.lowercased() == family,
                  style == nil || face.subfamily.lowercased() == style else {
                if nameDecides { nashiUnimplemented(member) }
                return .faces([])
            }
            if !nameDecides && !accepts(face, member) { nashiUnimplemented(member) }
            return .faces([face])
        }
        guard let family else {
            if style != nil || self[kCTFontTraitsAttribute] != nil { nashiUnimplemented(member) }
            return .unconstrained
        }
        var faces = fontRegistry.faces(family: family)
        guard !faces.isEmpty else { return .faces([]) }
        if let style {
            faces = faces.filter { $0.subfamily.lowercased() == style }
            if faces.isEmpty { return .unmatched(key: kCTFontStyleNameAttribute) }
        }
        faces = faces.filter { accepts($0, member) }
        return faces.isEmpty ? .unmatched(key: kCTFontTraitsAttribute) : .faces(faces)
    }

    /// The registered face the descriptor stands for; a name decides it, as for a font (U5).
    fileprivate func face(_ member: String) -> FontFace? {
        guard case .faces(let faces) = match(nameDecides: true, member) else { nashiUnimplemented(member) }
        return faces.first
    }

    // Matching drops the size; what it does with other attributes is not established.
    fileprivate func matches(_ mandatory: CFSet?, _ member: String) -> [CTFontDescriptor]? {
        guard holdsOnly(matchingKeys) else { nashiUnimplemented(member) }
        switch match(nameDecides: false, member) {
        case .unconstrained:
            nashiUnimplemented(member)
        case .faces(let faces):
            return faces.isEmpty ? nil : faces.map { CTFontDescriptor(name: $0.postScript) }
        case .unmatched(let key):
            guard mandatory?.contains(key) == true else { nashiUnimplemented(member) }
            return nil
        }
    }

    // The values a descriptor gets from the face it stands for (U5).
    private func derived(_ key: String) -> Any? {
        let member = "CTFontDescriptorCopyAttribute(_:_:)"
        let keys = [
            kCTFontNameAttribute, kCTFontDisplayNameAttribute, kCTFontFamilyNameAttribute, kCTFontStyleNameAttribute,
            kCTFontURLAttribute, kCTFontTraitsAttribute, kCTFontCharacterSetAttribute, kCTFontFormatAttribute,
            kCTFontRegistrationScopeAttribute, kCTFontPriorityAttribute, kCTFontEnabledAttribute,
            kCTFontDownloadableAttribute, kCTFontDownloadedAttribute,
        ]
        if key == kCTFontLanguagesAttribute { nashiUnimplemented("\(member) kCTFontLanguagesAttribute") }
        if key == kCTFontFeaturesAttribute { nashiUnimplemented("\(member) kCTFontFeaturesAttribute") }
        guard keys.contains(key) else { return nil }
        guard let face = face(member) else { nashiUnimplemented(member) }
        switch key {
        case kCTFontNameAttribute: return face.postScript
        case kCTFontDisplayNameAttribute: return face.fullName
        case kCTFontFamilyNameAttribute: return face.family
        case kCTFontStyleNameAttribute: return face.subfamily
        case kCTFontURLAttribute: return URL(fileURLWithPath: face.path)
        case kCTFontTraitsAttribute: return face.traits(member)
        case kCTFontCharacterSetAttribute: return face.characterSet(restrictedTo: nil)
        case kCTFontFormatAttribute:
            // kCTFontFormatOpenTypeTrueType: TrueType outlines with OpenType layout.
            guard face.hasTable(tableTag("glyf")), face.hasTable(tableTag("GSUB")) || face.hasTable(tableTag("GPOS"))
            else { nashiUnimplemented(member) }
            return NSNumber(value: 2)
        case kCTFontRegistrationScopeAttribute: return NSNumber(value: 0)
        case kCTFontPriorityAttribute: return NSNumber(value: 60000)
        case kCTFontEnabledAttribute: return NSNumber(value: true)
        default: return NSNumber(value: false)
        }
    }

    fileprivate func value(_ key: String) -> Any? { self[key] ?? derived(key) }
}

public func CTFontDescriptorCreateWithNameAndSize(_ name: CFString, _ size: CGFloat) -> CTFontDescriptor {
    guard size.isFinite else { nashiUnimplemented("CTFontDescriptorCreateWithNameAndSize(_:_:)") }
    return CTFontDescriptor(name: name, size: size > 0 ? NSNumber(value: Double(size)) : nil)
}

public func CTFontDescriptorCreateWithAttributes(_ attributes: CFDictionary) -> CTFontDescriptor {
    CTFontDescriptor(attributes as NSDictionary)
}

public func CTFontDescriptorCreateCopyWithAttributes(
    _ original: CTFontDescriptor, _ attributes: CFDictionary
) -> CTFontDescriptor {
    original.adding(attributes as NSDictionary)
}

public func CTFontDescriptorCreateCopyWithFamily(
    _ original: CTFontDescriptor, _ family: CFString
) -> CTFontDescriptor? {
    let member = "CTFontDescriptorCreateCopyWithFamily(_:_:)"
    guard original.holdsOnly(matchingKeys), let face = original.face(member) else { nashiUnimplemented(member) }
    return face.counterpart(family: family, member).map { CTFontDescriptor(name: $0.postScript) }
}

public func CTFontDescriptorCreateCopyWithSymbolicTraits(
    _ original: CTFontDescriptor, _ symTraitValue: CTFontSymbolicTraits, _ symTraitMask: CTFontSymbolicTraits
) -> CTFontDescriptor? {
    let member = "CTFontDescriptorCreateCopyWithSymbolicTraits(_:_:_:)"
    // With no mask the value is kept as a trait and no face is chosen (U11).
    if symTraitMask.isEmpty {
        let traits: [String: Any] = [kCTFontSymbolicTrait: NSNumber(value: symTraitValue.rawValue)]
        return original.adding([kCTFontTraitsAttribute: traits] as NSDictionary)
    }
    guard original.holdsOnly(matchingKeys), let face = original.face(member) else { nashiUnimplemented(member) }
    return face.counterpart(symTraitValue, symTraitMask, member).map {
        CTFontDescriptor(name: $0.postScript, size: original[kCTFontSizeAttribute])
    }
}

public func CTFontDescriptorCreateMatchingFontDescriptors(
    _ descriptor: CTFontDescriptor, _ mandatoryAttributes: CFSet?
) -> CFArray? {
    descriptor.matches(mandatoryAttributes, "CTFontDescriptorCreateMatchingFontDescriptors(_:_:)")
        .map { $0 as NSArray }
}

public func CTFontDescriptorCreateMatchingFontDescriptor(
    _ descriptor: CTFontDescriptor, _ mandatoryAttributes: CFSet?
) -> CTFontDescriptor? {
    // An empty descriptor is matched by the default font (U12).
    if descriptor.attributes.count == 0 {
        return CTFontDescriptor(name: CTFontCopyPostScriptName(CTFontCreateWithFontDescriptor(descriptor, 0, nil)))
    }
    return descriptor.matches(mandatoryAttributes, "CTFontDescriptorCreateMatchingFontDescriptor(_:_:)")?.first
}

public func CTFontDescriptorCopyAttributes(_ descriptor: CTFontDescriptor) -> CFDictionary {
    descriptor.attributes as CFDictionary
}

public func CTFontDescriptorCopyAttribute(
    _ descriptor: CTFontDescriptor, _ attribute: CFString
) -> CFTypeRef? {
    descriptor.value(attribute).map { $0 as AnyObject }
}

public func CTFontDescriptorGetTypeID() -> CFTypeID {
    UInt(bitPattern: ObjectIdentifier(CTFontDescriptor.self))
}
