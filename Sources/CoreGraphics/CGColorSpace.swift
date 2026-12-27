// SPDX-License-Identifier: Apache-2.0

// Color spaces (docs/spec/CoreGraphics/ColorSpaces.md).
internal import CNashiPixman
internal import FoundationEssentials
internal import NashiRuntime

// As in Foundation's NSNumber, a convenience initializer can return a shared instance.
private protocol SharedInstanceInitializable {}

extension SharedInstanceInitializable {
    fileprivate init(shared instance: Self) {
        self = instance
    }
}

private enum Transfer { case pq, hlg }

/// What CGColor converts a space by (memo, "Wide spaces").
struct Colorimetry: Equatable {
    enum Primaries { case sRGB, displayP3, itur2020, xyz }
    var primaries = Primaries.sRGB
    var linear = false
    /// The exponent of a pure power curve; nil is the sRGB curve, or a generic space's own.
    var gamma: Double?
}

// The named spaces that share their linearized and extended variants (memo, V1).
private enum Family {
    case sRGB, displayP3, itur2020, gray
    case unshared  // the variants are unnamed
    case none      // there are no variants

    private var suffix: String {
        switch self {
        case .sRGB: return "SRGB"
        case .displayP3: return "DisplayP3"
        case .itur2020: return "ITUR_2020"
        case .gray: return "Gray"
        case .unshared, .none: preconditionFailure("a family without named variants")
        }
    }

    var linear: String { "kCGColorSpaceLinear" + suffix }
    var extended: String { "kCGColorSpaceExtended" + suffix }
    var extendedLinear: String { "kCGColorSpaceExtendedLinear" + suffix }
}

private struct Definition {
    let name: String
    let model: CGColorSpaceModel
    var family: Family
    var wide = false
    var linear = false
    var extended = false
    var unnamedExtended = false
    var transfer: Transfer?
    var profileVersion: UInt8 = 4
    var standard: String?
    var device = false
    var converts = false
    var primaries = Colorimetry.Primaries.sRGB
    var gamma: Double?
    var convertsVariants = false

    var colorimetry: Colorimetry? {
        converts ? Colorimetry(primaries: primaries, linear: linear, gamma: gamma) : nil
    }

    // ICC recreation of these gives a new unnamed space (memo, I4).
    var recreatedAsCopy: Bool {
        model == .lab || linear && !extended && family != .unshared && family != .none
    }

    static let all: [String: Definition] = {
        func space(_ name: String, _ model: CGColorSpaceModel = .rgb, _ family: Family = .unshared,
                   _ change: (inout Definition) -> Void = { _ in }) -> Definition {
            var result = Definition(name: "kCGColorSpace" + name, model: model, family: family)
            change(&result)
            result.wide = result.wide || family == .displayP3 || family == .itur2020
                || result.extended && model == .rgb
            if family == .displayP3 { result.primaries = .displayP3 }
            if family == .itur2020 { result.primaries = .itur2020 }
            result.converts = result.converts || family != .unshared && family != .none
                && result.transfer == nil
            return result
        }
        func extended(_ name: String, of standard: Definition, linear: Bool = false) -> Definition {
            Definition(name: "kCGColorSpace" + name, model: standard.model, family: standard.family,
                                wide: standard.wide || standard.model == .rgb, linear: linear, extended: true,
                                profileVersion: standard.profileVersion, standard: standard.name,
                                converts: standard.converts, primaries: standard.primaries, gamma: standard.gamma)
        }
        let sRGB = space("SRGB", .rgb, .sRGB) { $0.profileVersion = 2 }
        let gray = space("GenericGrayGamma2_2", .monochrome, .gray) { $0.profileVersion = 2 }
        let linearSRGB = space("LinearSRGB", .rgb, .sRGB) { $0.linear = true }
        let linearGray = space("LinearGray", .monochrome, .gray) { $0.linear = true; $0.profileVersion = 2 }
        let displayP3 = space("DisplayP3", .rgb, .displayP3)
        let linearDisplayP3 = space("LinearDisplayP3", .rgb, .displayP3) { $0.linear = true }
        let itur2020 = space("ITUR_2020", .rgb, .itur2020) { $0.gamma = 2.4 }
        let linearITUR2020 = space("LinearITUR_2020", .rgb, .itur2020) { $0.linear = true }
        let spaces = [
            sRGB, gray, linearSRGB, linearGray, displayP3, linearDisplayP3, itur2020, linearITUR2020,
            extended("ExtendedSRGB", of: sRGB),
            extended("ExtendedGray", of: gray),
            extended("ExtendedLinearSRGB", of: linearSRGB, linear: true),
            extended("ExtendedLinearGray", of: linearGray, linear: true),
            extended("ExtendedDisplayP3", of: displayP3),
            extended("ExtendedLinearDisplayP3", of: linearDisplayP3, linear: true),
            extended("ExtendedITUR_2020", of: itur2020),
            extended("ExtendedLinearITUR_2020", of: linearITUR2020, linear: true),
            space("DisplayP3_HLG", .rgb, .displayP3) { $0.transfer = .hlg },
            space("DisplayP3_PQ", .rgb, .displayP3) { $0.transfer = .pq },
            space("ITUR_2100_HLG", .rgb, .itur2020) { $0.transfer = .hlg },
            space("ITUR_2100_PQ", .rgb, .itur2020) { $0.transfer = .pq },
            space("ITUR_2020_sRGBGamma", .rgb, .itur2020) { $0.unnamedExtended = true; $0.convertsVariants = true },
            space("ITUR_709", .rgb, .sRGB) { $0.unnamedExtended = true; $0.gamma = 2.4; $0.convertsVariants = true },
            space("ITUR_709_HLG", .rgb, .sRGB) { $0.transfer = .hlg },
            space("ITUR_709_PQ", .rgb, .sRGB) { $0.transfer = .pq },
            space("CoreMedia709") {
                $0.profileVersion = 2; $0.converts = true; $0.gamma = 502.0 / 256; $0.convertsVariants = true
            },
            space("ACESCGLinear") { $0.wide = true },
            space("AdobeRGB1998") { $0.wide = true; $0.profileVersion = 2 },
            space("DCIP3") { $0.wide = true },
            space("ROMMRGB") { $0.wide = true },
            space("GenericRGB") { $0.profileVersion = 2; $0.converts = true },
            space("GenericRGBLinear") { $0.linear = true; $0.profileVersion = 2; $0.converts = true },
            space("GenericGray", .monochrome) { $0.profileVersion = 2; $0.converts = true },
            space("GenericCMYK", .cmyk, .none) { $0.profileVersion = 2 },
            space("GenericXYZ", .XYZ, .none) {
                $0.extended = true; $0.linear = true; $0.profileVersion = 2; $0.converts = true; $0.primaries = .xyz
            },
            space("GenericLab", .lab, .none) { $0.profileVersion = 2 },
            space("DeviceRGB", .rgb, .none) { $0.device = true; $0.converts = true },
            space("DeviceGray", .monochrome, .none) { $0.device = true; $0.converts = true },
            space("DeviceCMYK", .cmyk, .none) { $0.device = true },
        ]
        return Dictionary(uniqueKeysWithValues: spaces.map { ($0.name, $0) })
    }()
}

public final class CGColorSpace: @unchecked Sendable, Hashable, SharedInstanceInitializable {
    fileprivate enum Variant { case linearized, extended, extendedLinearized }

    private enum Kind {
        case system(Definition)
        case recreated(Definition)          // from the profile of a system space
        case derived(Definition, Variant)   // an unnamed variant of a system space
        case indexed(base: CGColorSpace, table: [UInt8])
        case profile([UInt8], matrix: Colorimetry.Primaries?)
        case pattern(base: CGColorSpace?)
    }

    private enum Identity: Hashable {
        case system(String), recreatedLab(String), derived(String, Variant)
        case indexed(CGColorSpace, [UInt8]), profile([UInt8])
        case pattern(CGColorSpace?)
    }

    // How CGColor treats components outside the unit range.
    enum ComponentRange { case unit, unbounded, unknown }

    private let kind: Kind
    public let model: CGColorSpaceModel

    private init(_ kind: Kind, model: CGColorSpaceModel) {
        self.kind = kind
        self.model = model
    }

    private static let systemSpaces = Definition.all.mapValues { CGColorSpace(.system($0), model: $0.model) }

    fileprivate static func system(_ name: String) -> CGColorSpace { systemSpaces[name]! }

    static let deviceRGB = system("kCGColorSpaceDeviceRGB")
    static let deviceGray = system("kCGColorSpaceDeviceGray")
    fileprivate static let deviceCMYK = system("kCGColorSpaceDeviceCMYK")
    static let genericRGB = system("kCGColorSpaceGenericRGB")
    static let genericGray = system("kCGColorSpaceGenericGray")
    static let linearGenericRGB = system("kCGColorSpaceGenericRGBLinear")

    public convenience init?(name: CFString) {
        guard let space = Self.systemSpaces[name] else { return nil }
        self.init(shared: space)
    }

    public convenience init?(indexedBaseSpace baseSpace: CGColorSpace, last lastIndex: Int, colorTable: UnsafePointer<UInt8>) {
        guard baseSpace.model != .indexed, (0...255).contains(lastIndex) else { return nil }
        if baseSpace.model == .pattern { nashiUnimplemented("CGColorSpace.init(indexedBaseSpace:last:colorTable:)") }
        let table = Array(UnsafeBufferPointer(start: colorTable, count: (lastIndex + 1) * baseSpace.numberOfComponents))
        self.init(.indexed(base: baseSpace, table: table), model: .indexed)
    }

    public convenience init?(iccData data: Any) {
        guard let bytes = data as? Data, let profile = ICCProfile(bytes) else { return nil }
        let known = Definition.all.values.first {
            !$0.device && $0.standard == nil && ICCProfile.bytes(of: $0) == profile.bytes
        }
        guard let known else {
            self.init(.profile(profile.bytes, matrix: profile.matrix), model: profile.model)
            return
        }
        if known.recreatedAsCopy {
            self.init(.recreated(known), model: known.model)
        } else {
            self.init(shared: Self.system(known.name))
        }
    }

    public convenience init?(iccProfileData data: CFData) {
        self.init(iccData: data.nashiData)
    }

    // U56: a pattern space cannot be the base of another.
    public convenience init?(patternBaseSpace baseSpace: CGColorSpace?) {
        guard baseSpace?.model != .pattern else { return nil }
        self.init(.pattern(base: baseSpace), model: .pattern)
    }

    public var name: CFString? {
        switch kind {
        case .system(let definition): return definition.name
        case .pattern(nil): return "kCGColorSpaceColoredPattern"
        default: return nil
        }
    }

    public var numberOfComponents: Int {
        if case .pattern(let base) = kind { return base?.numberOfComponents ?? 0 }
        switch model {
        case .rgb, .lab, .XYZ: return 3
        case .cmyk: return 4
        default: return 1
        }
    }

    public var baseColorSpace: CGColorSpace? {
        switch kind {
        case .indexed(let base, _): return base
        case .pattern(let base): return base
        default: return nil
        }
    }

    public var colorTable: [UInt8]? {
        if case .indexed(_, let table) = kind { return table }
        return nil
    }

    public func copyICCData() -> CFData? {
        let bytes: [UInt8]
        switch kind {
        case .system(let definition):
            if definition.device { return nil }
            bytes = ICCProfile.bytes(of: definition)
        case .recreated(let definition): bytes = ICCProfile.bytes(of: definition)
        case .derived: nashiUnimplemented("CGColorSpace.copyICCData()")
        case .indexed, .pattern: return nil
        case .profile(let profile, _): bytes = profile
        }
        return CFData.nashiCopy(of: Data(bytes: bytes, count: bytes.count))
    }

    public var iccData: CFData? { copyICCData() }

    public var supportsOutput: Bool {
        switch kind {
        case .system, .recreated, .derived: return true
        case .indexed: return false
        case .profile(_, .some): return true
        case .profile, .pattern: nashiUnimplemented("CGColorSpace.supportsOutput")
        }
    }

    public var isWideGamutRGB: Bool {
        switch kind {
        case .system(let definition), .recreated(let definition):
            return definition.wide
        case .derived(let definition, let variant):
            return definition.wide || variant != .linearized && model == .rgb
        case .indexed: return false
        case .profile(_, let matrix?): return matrix == .displayP3
        case .profile, .pattern: nashiUnimplemented("CGColorSpace.isWideGamutRGB")
        }
    }

    private func transfer(_ member: String) -> Transfer? {
        switch kind {
        case .system(let definition), .recreated(let definition): return definition.transfer
        case .derived, .profile(_, .some): return nil
        case .indexed(let base, _):
            base.requireStandardBase(member)
            return nil
        case .profile, .pattern: nashiUnimplemented(member)
        }
    }

    // An indexed space's HDR and range answers are observed only over a base with neither
    // a transfer function nor extended range (memo, X6).
    private func requireStandardBase(_ member: String) {
        if transfer(member) != nil || usesExtendedRange { nashiUnimplemented(member) }
    }

    public func isHDR() -> Bool { transfer("CGColorSpace.isHDR()") != nil }

    fileprivate var usesITUR2100: Bool { transfer("CGColorSpaceUsesITUR_2100TF") != nil }
    fileprivate var isPQ: Bool { transfer("CGColorSpaceIsPQBased") == .pq }
    fileprivate var isHLG: Bool { transfer("CGColorSpaceIsHLGBased") == .hlg }

    fileprivate var usesExtendedRange: Bool {
        switch kind {
        case .system(let definition): return definition.extended
        case .recreated, .profile(_, .some): return false
        case .derived(_, let variant): return variant != .linearized
        case .indexed(let base, _):
            base.requireStandardBase("CGColorSpaceUsesExtendedRange")
            return false
        case .profile, .pattern: nashiUnimplemented("CGColorSpaceUsesExtendedRange")
        }
    }

    var componentRange: ComponentRange {
        switch kind {
        case .profile(_, nil): return .unknown
        case .profile(_, .some): return .unit
        case .system(let definition) where definition.transfer != nil: return .unknown
        case .indexed, .pattern: return .unit
        case .system, .recreated, .derived: return usesExtendedRange ? .unbounded : .unit
        }
    }

    /// L, a and b as a color of a Lab space keeps them, nil where that is not recorded
    /// (ColorSpaces memo, "Lab"). NaN is kept.
    func storedLab(_ components: [CGFloat]) -> [CGFloat]? {
        let ranges: [ClosedRange<CGFloat>] = [0...100, -128...128, -128...128]
        switch kind {
        case .system(let definition) where definition.model == .lab:
            return zip(components, ranges).map { value, range in
                value < range.lowerBound ? range.lowerBound : value > range.upperBound ? range.upperBound : value
            }
        // A recreated space has one recorded color, so only the encodable range is taken.
        case .recreated(let definition) where definition.model == .lab:
            let encodable: [ClosedRange<CGFloat>] = [0...100, -128...127, -128...127]
            return zip(components, encodable).allSatisfy { $1.contains($0) } ? components : nil
        default: return nil
        }
    }

    /// The a or b by which generic Lab converts a stored one, nil for any other space
    /// (ColorSpaces memo, "Lab").
    func convertedLabChroma(_ value: Double) -> Double? {
        switch kind {
        case .system(let definition) where definition.model == .lab: return value * 255 / 256
        case .recreated(let definition) where definition.model == .lab: return value + 0.5
        default: return nil
        }
    }

    // The colorimetry of RGB samples that image drawing converts besides device RGB
    // and sRGB: spaces with other primaries or another curve.
    var sampleColorimetry: Colorimetry? {
        if case .profile(_, let matrix?) = kind { return Colorimetry(primaries: matrix) }
        guard model == .rgb, self != CGColorSpace.linearGenericRGB, let colorimetry,
              colorimetry != Colorimetry() else { return nil }
        return colorimetry
    }

    // nil when CGColor has no conversion arithmetic for the space.
    var colorimetry: Colorimetry? {
        switch kind {
        case .system(let definition), .recreated(let definition): return definition.colorimetry
        case .derived(let definition, let variant):
            guard definition.convertsVariants else { return nil }
            let linear = variant != .extended
            return Colorimetry(primaries: definition.primaries, linear: linear,
                               gamma: linear ? nil : definition.gamma)
        case .profile(_, let matrix?): return Colorimetry(primaries: matrix)
        case .indexed, .profile, .pattern: return nil
        }
    }

    // Storage and drawing rules shared with a named matrix space.
    package var rasterSpaceName: CFString? {
        switch kind {
        case .profile(_, .sRGB): return Self.sRGB
        case .profile(_, .displayP3): return Self.displayP3
        default: return name
        }
    }

    var hasUnsupportedRGBProfile: Bool {
        if case .profile(_, nil) = kind { return model == .rgb }
        return false
    }

    fileprivate func variant(_ variant: Variant, _ member: String) -> CGColorSpace? {
        let definition: Definition
        switch kind {
        case .system(let system): definition = system
        case .indexed: return nil
        case .recreated, .derived, .profile, .pattern: nashiUnimplemented(member)
        }
        let family = definition.family
        if family == .none { return nil }
        if variant == .extended && definition.transfer != nil { return nil }
        if family == .unshared || variant == .extended && definition.unnamedExtended {
            return CGColorSpace(.derived(definition, variant), model: model)
        }
        switch variant {
        case .linearized: return Self.system(definition.extended ? family.extendedLinear : family.linear)
        case .extended: return Self.system(definition.linear ? family.extendedLinear : family.extended)
        case .extendedLinearized: return Self.system(family.extendedLinear)
        }
    }

    fileprivate var standardRange: CGColorSpace {
        switch kind {
        case .system(let definition): return definition.standard.map(Self.system) ?? self
        case .recreated, .indexed, .derived(_, .linearized): return self
        case .derived, .profile, .pattern: nashiUnimplemented("CGColorSpaceCreateCopyWithStandardRange")
        }
    }

    private var identity: Identity {
        switch kind {
        case .system(let definition): return .system(definition.name)
        // A recreated space equals its source, except in Lab (memo, I4).
        case .recreated(let definition):
            return definition.model == .lab ? .recreatedLab(definition.name) : .system(definition.name)
        case .derived(let definition, let variant): return .derived(definition.name, variant)
        case .indexed(let base, let table): return .indexed(base, table)
        case .profile(let bytes, _): return .profile(bytes)
        case .pattern(let base): return .pattern(base)
        }
    }

    public static func == (lhs: CGColorSpace, rhs: CGColorSpace) -> Bool {
        lhs === rhs || lhs.identity == rhs.identity
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(identity)
    }

    public static let displayP3: CFString = "kCGColorSpaceDisplayP3"
    public static let displayP3_HLG: CFString = "kCGColorSpaceDisplayP3_HLG"
    public static let displayP3_PQ_EOTF: CFString = "kCGColorSpaceDisplayP3_PQ"
    public static let displayP3_PQ: CFString = "kCGColorSpaceDisplayP3_PQ"
    public static let extendedDisplayP3: CFString = "kCGColorSpaceExtendedDisplayP3"
    public static let linearDisplayP3: CFString = "kCGColorSpaceLinearDisplayP3"
    public static let extendedLinearDisplayP3: CFString = "kCGColorSpaceExtendedLinearDisplayP3"
    public static let sRGB: CFString = "kCGColorSpaceSRGB"
    public static let linearSRGB: CFString = "kCGColorSpaceLinearSRGB"
    public static let extendedSRGB: CFString = "kCGColorSpaceExtendedSRGB"
    public static let extendedLinearSRGB: CFString = "kCGColorSpaceExtendedLinearSRGB"
    public static let genericGrayGamma2_2: CFString = "kCGColorSpaceGenericGrayGamma2_2"
    public static let linearGray: CFString = "kCGColorSpaceLinearGray"
    public static let extendedGray: CFString = "kCGColorSpaceExtendedGray"
    public static let extendedLinearGray: CFString = "kCGColorSpaceExtendedLinearGray"
    public static let genericCMYK: CFString = "kCGColorSpaceGenericCMYK"
    public static let genericRGBLinear: CFString = "kCGColorSpaceGenericRGBLinear"
    public static let genericXYZ: CFString = "kCGColorSpaceGenericXYZ"
    public static let genericLab: CFString = "kCGColorSpaceGenericLab"
    public static let acescgLinear: CFString = "kCGColorSpaceACESCGLinear"
    public static let adobeRGB1998: CFString = "kCGColorSpaceAdobeRGB1998"
    public static let dcip3: CFString = "kCGColorSpaceDCIP3"
    public static let rommrgb: CFString = "kCGColorSpaceROMMRGB"
    public static let coreMedia709: CFString = "kCGColorSpaceCoreMedia709"
    public static let itur_709: CFString = "kCGColorSpaceITUR_709"
    public static let itur_709_HLG: CFString = "kCGColorSpaceITUR_709_HLG"
    public static let itur_709_PQ: CFString = "kCGColorSpaceITUR_709_PQ"
    public static let itur_2020: CFString = "kCGColorSpaceITUR_2020"
    public static let itur_2020_sRGBGamma: CFString = "kCGColorSpaceITUR_2020_sRGBGamma"
    public static let itur_2020_HLG: CFString = "kCGColorSpaceITUR_2100_HLG"
    public static let itur_2020_PQ_EOTF: CFString = "kCGColorSpaceITUR_2100_PQ"
    public static let itur_2020_PQ: CFString = "kCGColorSpaceITUR_2100_PQ"
    public static let itur_2100_HLG: CFString = "kCGColorSpaceITUR_2100_HLG"
    public static let itur_2100_PQ: CFString = "kCGColorSpaceITUR_2100_PQ"
    public static let linearITUR_2020: CFString = "kCGColorSpaceLinearITUR_2020"
    public static let extendedITUR_2020: CFString = "kCGColorSpaceExtendedITUR_2020"
    public static let extendedLinearITUR_2020: CFString = "kCGColorSpaceExtendedLinearITUR_2020"
}

// The ICC.1 container: a 128-byte header, a tag table, and the tagged data
// (https://www.color.org/specification/ICC.1-2022-05.pdf). The profiles of the system
// spaces are Nashi's own and hold a description only.
private struct ICCProfile {
    let bytes: [UInt8]
    let model: CGColorSpaceModel

    private static let signatures: [(CGColorSpaceModel, String)] = [
        (.monochrome, "GRAY"), (.rgb, "RGB "), (.cmyk, "CMYK"), (.XYZ, "XYZ "), (.lab, "Lab "),
    ]

    // Fails for anything but a whole profile; bytes after the declared size are not part of it.
    init?(_ input: Data) {
        let bytes = [UInt8](input)
        func number(_ offset: Int) -> Int {
            bytes[offset..<offset + 4].reduce(0) { $0 << 8 | Int($1) }
        }
        guard bytes.count >= 132 else { return nil }
        let size = number(0), tags = number(128)
        guard size >= 132, size <= bytes.count, bytes[36..<40].elementsEqual("acsp".utf8),
              tags <= (size - 132) / 12,
              (0..<tags).allSatisfy({ number(136 + 12 * $0) + number(140 + 12 * $0) <= size }),
              let model = Self.signatures.first(where: { bytes[16..<20].elementsEqual($0.1.utf8) })?.0
        else { return nil }
        self.bytes = Array(bytes[0..<size])
        self.model = model
    }

    var matrix: Colorimetry.Primaries? {
        switch bytes.withUnsafeBufferPointer({ nashi_icc_matrix($0.baseAddress, $0.count) }) {
        case NashiICCMatrixSRGB: return .sRGB
        case NashiICCMatrixDisplayP3: return .displayP3
        default: return nil
        }
    }

    static func bytes(of definition: Definition) -> [UInt8] {
        func number(_ value: Int, _ count: Int = 4) -> [UInt8] {
            (0..<count).reversed().map { UInt8(truncatingIfNeeded: value >> ($0 * 8)) }
        }
        let version = definition.profileVersion
        // Extended spaces share the profile of their standard-range space.
        let text = "Nashi " + (definition.standard ?? definition.name)
        var description: [UInt8]
        if version == 2 {
            description = Array("desc".utf8) + number(0) + number(text.utf8.count + 1) + Array(text.utf8)
            description += [UInt8](repeating: 0, count: 1 + 4 + 4 + 2 + 1 + 67)
        } else {
            description = Array("mluc".utf8) + number(0) + number(1) + number(12) + Array("enUS".utf8)
            description += number(2 * text.utf16.count) + number(28) + text.utf16.flatMap { number(Int($0), 2) }
        }
        let length = description.count
        description += [UInt8](repeating: 0, count: (4 - length % 4) % 4)

        let color = signatures.first { $0.0 == definition.model }!.1
        let connection = definition.model == .cmyk || definition.model == .lab ? "Lab " : "XYZ "
        let deviceClass = definition.model == .cmyk ? "prtr"
            : definition.model == .lab || definition.model == .XYZ ? "spac" : "mntr"
        var profile = number(144 + description.count) + number(0) + [version, 0, 0, 0]
        profile += Array((deviceClass + color + connection).utf8)
        profile += [UInt8](repeating: 0, count: 12) + Array("acsp".utf8)
        profile += [UInt8](repeating: 0, count: 28)
        profile += number(0xF6D6) + number(0x10000) + number(0xD32D)  // the D50 illuminant
        profile += [UInt8](repeating: 0, count: 128 - profile.count)
        profile += number(1) + Array("desc".utf8) + number(144) + number(length)
        return profile + description
    }
}

public func CGColorSpaceCreateDeviceRGB() -> CGColorSpace { CGColorSpace.deviceRGB }
public func CGColorSpaceCreateDeviceGray() -> CGColorSpace { CGColorSpace.deviceGray }
public func CGColorSpaceCreateDeviceCMYK() -> CGColorSpace { CGColorSpace.deviceCMYK }

public func CGColorSpaceUsesExtendedRange(_ space: CGColorSpace) -> Bool { space.usesExtendedRange }
public func CGColorSpaceUsesITUR_2100TF(_ space: CGColorSpace) -> Bool { space.usesITUR2100 }
public func CGColorSpaceIsPQBased(_ s: CGColorSpace) -> Bool { s.isPQ }
public func CGColorSpaceIsHLGBased(_ s: CGColorSpace) -> Bool { s.isHLG }

public func CGColorSpaceCreateLinearized(_ space: CGColorSpace) -> CGColorSpace? {
    space.variant(.linearized, "CGColorSpaceCreateLinearized")
}

public func CGColorSpaceCreateExtended(_ space: CGColorSpace) -> CGColorSpace? {
    space.variant(.extended, "CGColorSpaceCreateExtended")
}

public func CGColorSpaceCreateExtendedLinearized(_ space: CGColorSpace) -> CGColorSpace? {
    space.variant(.extendedLinearized, "CGColorSpaceCreateExtendedLinearized")
}

public func CGColorSpaceCreateCopyWithStandardRange(_ space: CGColorSpace) -> CGColorSpace {
    space.standardRange
}

// The simulator returns null for a space without a base, despite the declared type, and
// using that result ends the process (memo, "Ended the process").
public func CGColorSpaceCopyBaseColorSpace(_ space: CGColorSpace) -> CGColorSpace {
    unsafeBitCast(space.baseColorSpace, to: CGColorSpace.self)
}
