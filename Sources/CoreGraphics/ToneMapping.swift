// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/CoreGraphics/LayersAndConsumers.md. Tone mapping itself is not done.
public import FoundationEssentials
internal import NashiRuntime

public enum CGToneMapping: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case `default`
    case imageSpecificLumaScaling
    case referenceWhiteBased
    case ituRecommended
    case exrGamma
    case none

    public init?(rawValue: UInt32) { nashiUnimplemented("CGToneMapping.init(rawValue:)") }
    public var rawValue: UInt32 { nashiUnimplemented("CGToneMapping.rawValue") }

    // Written out so that comparing and hashing the cases never reads rawValue.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.default, .default): true
        case (.imageSpecificLumaScaling, .imageSpecificLumaScaling): true
        case (.referenceWhiteBased, .referenceWhiteBased): true
        case (.ituRecommended, .ituRecommended): true
        case (.exrGamma, .exrGamma): true
        case (.none, .none): true
        default: false
        }
    }
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .default: hasher.combine(0)
        case .imageSpecificLumaScaling: hasher.combine(1)
        case .referenceWhiteBased: hasher.combine(2)
        case .ituRecommended: hasher.combine(3)
        case .exrGamma: hasher.combine(4)
        case .none: hasher.combine(5)
        }
    }
}

public enum CGComponent: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case unknown
    case integer8Bit
    case integer10Bit
    case integer16Bit
    case integer32Bit
    case float16Bit
    case float32Bit

    public init?(rawValue: UInt32) { nashiUnimplemented("CGComponent.init(rawValue:)") }
    public var rawValue: UInt32 { nashiUnimplemented("CGComponent.rawValue") }

    // Written out so that comparing and hashing the cases never reads rawValue.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.unknown, .unknown): true
        case (.integer8Bit, .integer8Bit): true
        case (.integer10Bit, .integer10Bit): true
        case (.integer16Bit, .integer16Bit): true
        case (.integer32Bit, .integer32Bit): true
        case (.float16Bit, .float16Bit): true
        case (.float32Bit, .float32Bit): true
        default: false
        }
    }
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .unknown: hasher.combine(0)
        case .integer8Bit: hasher.combine(1)
        case .integer10Bit: hasher.combine(2)
        case .integer16Bit: hasher.combine(3)
        case .integer32Bit: hasher.combine(4)
        case .float16Bit: hasher.combine(5)
        case .float32Bit: hasher.combine(6)
        }
    }
}

public enum CGContentToneMappingInfo: Hashable {
    case `default`(DefaultOptions)
    case imageSpecificLumaScaling(DefaultOptions)
    case referenceWhiteBased(DefaultOptions)
    case ituRecommended(ITURecommendedOptions)
    case exrGamma(EXRGammaOptions)
    case none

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
        public var contentAverageLightLevel: CGContentToneMappingInfo.LightLevel {
            get { nashiUnimplemented("CGContentToneMappingInfo.DefaultOptions.contentAverageLightLevel") }
            set { nashiUnimplemented("CGContentToneMappingInfo.DefaultOptions.contentAverageLightLevel") }
        }
        public var preferredDynamicRange: CGContentToneMappingInfo.DynamicRange {
            get { nashiUnimplemented("CGContentToneMappingInfo.DefaultOptions.preferredDynamicRange") }
            set { nashiUnimplemented("CGContentToneMappingInfo.DefaultOptions.preferredDynamicRange") }
        }

        public init() { nashiUnimplemented("CGContentToneMappingInfo.DefaultOptions.init()") }
        public init(contentAverageLightLevel: CGContentToneMappingInfo.LightLevel = .relative(0.0),
                    preferredDynamicRange: CGContentToneMappingInfo.DynamicRange = .standard) {
            nashiUnimplemented("CGContentToneMappingInfo.DefaultOptions.init(contentAverageLightLevel:preferredDynamicRange:)")
        }
    }

    public struct EXRGammaOptions: Hashable {
        public var defog: Float {
            get { nashiUnimplemented("CGContentToneMappingInfo.EXRGammaOptions.defog") }
            set { nashiUnimplemented("CGContentToneMappingInfo.EXRGammaOptions.defog") }
        }
        public var exposure: Float {
            get { nashiUnimplemented("CGContentToneMappingInfo.EXRGammaOptions.exposure") }
            set { nashiUnimplemented("CGContentToneMappingInfo.EXRGammaOptions.exposure") }
        }
        public var kneeHigh: Float {
            get { nashiUnimplemented("CGContentToneMappingInfo.EXRGammaOptions.kneeHigh") }
            set { nashiUnimplemented("CGContentToneMappingInfo.EXRGammaOptions.kneeHigh") }
        }
        public var kneeLow: Float {
            get { nashiUnimplemented("CGContentToneMappingInfo.EXRGammaOptions.kneeLow") }
            set { nashiUnimplemented("CGContentToneMappingInfo.EXRGammaOptions.kneeLow") }
        }

        public init() { nashiUnimplemented("CGContentToneMappingInfo.EXRGammaOptions.init()") }
        public init(defog: Float = 0.0,
                    exposure: Float = 0.0,
                    kneeHigh: Float = 5.0,
                    kneeLow: Float = 0.0) {
            nashiUnimplemented("CGContentToneMappingInfo.EXRGammaOptions.init(defog:exposure:kneeHigh:kneeLow:)")
        }
    }

    public struct ITURecommendedOptions: Hashable {
        public var skipBoostToHDR: Bool {
            get { nashiUnimplemented("CGContentToneMappingInfo.ITURecommendedOptions.skipBoostToHDR") }
            set { nashiUnimplemented("CGContentToneMappingInfo.ITURecommendedOptions.skipBoostToHDR") }
        }
        public var use100nitsHLGOOTF: Bool {
            get { nashiUnimplemented("CGContentToneMappingInfo.ITURecommendedOptions.use100nitsHLGOOTF") }
            set { nashiUnimplemented("CGContentToneMappingInfo.ITURecommendedOptions.use100nitsHLGOOTF") }
        }
        public var useBT1886ForCoreVideoGamma: Bool {
            get { nashiUnimplemented("CGContentToneMappingInfo.ITURecommendedOptions.useBT1886ForCoreVideoGamma") }
            set { nashiUnimplemented("CGContentToneMappingInfo.ITURecommendedOptions.useBT1886ForCoreVideoGamma") }
        }
        public var useLegacyHDREcosystem: Bool {
            get { nashiUnimplemented("CGContentToneMappingInfo.ITURecommendedOptions.useLegacyHDREcosystem") }
            set { nashiUnimplemented("CGContentToneMappingInfo.ITURecommendedOptions.useLegacyHDREcosystem") }
        }

        public init() { nashiUnimplemented("CGContentToneMappingInfo.ITURecommendedOptions.init()") }
        public init(skipBoostToHDR: Bool = true,
                    use100nitsHLGOOTF: Bool = true,
                    useBT1886ForCoreVideoGamma: Bool = true,
                    useLegacyHDREcosystem: Bool = true) {
            nashiUnimplemented("CGContentToneMappingInfo.ITURecommendedOptions.init(skipBoostToHDR:use100nitsHLGOOTF:useBT1886ForCoreVideoGamma:useLegacyHDREcosystem:)")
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
