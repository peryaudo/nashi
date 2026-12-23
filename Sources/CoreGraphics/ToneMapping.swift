// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/CoreGraphics/LayersAndConsumers.md. Tone mapping itself is not done.
internal import NashiRuntime

// U21: a raw value without a name is kept.
extension CGToneMapping: RawRepresentable {
    public init?(rawValue: UInt32) { self = unsafeBitCast(rawValue, to: Self.self) }
}
extension CGComponent: RawRepresentable {
    public init?(rawValue: UInt32) { self = unsafeBitCast(rawValue, to: Self.self) }
}

public enum CGContentToneMappingInfo: Hashable, Identifiable {
    case `default`(DefaultOptions)
    case imageSpecificLumaScaling(DefaultOptions)
    case referenceWhiteBased(DefaultOptions)
    case ituRecommended(ITURecommendedOptions)
    case exrGamma(EXRGammaOptions)
    case none

    // U24: the id is the tone mapping that the case selects, whatever its options.
    public var id: CGToneMapping {
        switch self {
        case .default: .default
        case .imageSpecificLumaScaling: .imageSpecificLumaScaling
        case .referenceWhiteBased: .referenceWhiteBased
        case .ituRecommended: .ituRecommended
        case .exrGamma: .exrGamma
        case .none: .none
        }
    }

    public enum DynamicRange: Hashable {
        case standard
        case constrained
        case high
    }

    public enum LightLevel: Hashable {
        case relative(Float)
        case nits(Int)
    }

    public struct DefaultOptions: Hashable {
        public var contentAverageLightLevel: CGContentToneMappingInfo.LightLevel
        public var preferredDynamicRange: CGContentToneMappingInfo.DynamicRange

        public init() { self.init(contentAverageLightLevel: .relative(0.0)) }
        public init(contentAverageLightLevel: CGContentToneMappingInfo.LightLevel = .relative(0.0),
                    preferredDynamicRange: CGContentToneMappingInfo.DynamicRange = .standard) {
            self.contentAverageLightLevel = contentAverageLightLevel
            self.preferredDynamicRange = preferredDynamicRange
        }
    }

    public struct EXRGammaOptions: Hashable {
        public var defog: Float
        public var exposure: Float
        public var kneeHigh: Float
        public var kneeLow: Float

        public init() { self.init(defog: 0.0) }
        public init(defog: Float = 0.0,
                    exposure: Float = 0.0,
                    kneeHigh: Float = 5.0,
                    kneeLow: Float = 0.0) {
            self.defog = defog
            self.exposure = exposure
            self.kneeHigh = kneeHigh
            self.kneeLow = kneeLow
        }
    }

    public struct ITURecommendedOptions: Hashable {
        public var skipBoostToHDR: Bool
        public var use100nitsHLGOOTF: Bool
        public var useBT1886ForCoreVideoGamma: Bool
        public var useLegacyHDREcosystem: Bool

        public init() { self.init(skipBoostToHDR: true) }
        public init(skipBoostToHDR: Bool = true,
                    use100nitsHLGOOTF: Bool = true,
                    useBT1886ForCoreVideoGamma: Bool = true,
                    useLegacyHDREcosystem: Bool = true) {
            self.skipBoostToHDR = skipBoostToHDR
            self.use100nitsHLGOOTF = use100nitsHLGOOTF
            self.useBT1886ForCoreVideoGamma = useBT1886ForCoreVideoGamma
            self.useLegacyHDREcosystem = useLegacyHDREcosystem
        }
    }
}

extension CGContext {
    public var contentToneMappingInfo: CGContentToneMappingInfo {
        get { nashiUnimplemented("CGContext.contentToneMappingInfo") }
        set { nashiUnimplemented("CGContext.contentToneMappingInfo") }
    }
    public func draw(_ image: CGImage, in rect: CGRect, by toneMapping: CGToneMapping = .default,
                     options: CFDictionary?) -> Bool {
        nashiUnimplemented("CGContext.draw(_:in:by:options:)")
    }
}
