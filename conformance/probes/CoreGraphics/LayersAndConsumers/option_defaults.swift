// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

@available(iOS 26.0, macOS 26.0, *)
private func levelName(_ level: CGContentToneMappingInfo.LightLevel) -> String {
    switch level {
    case .relative(let value): return "relative \(value)"
    case .nits(let value): return "nits \(value)"
    default: return "other"
    }
}

func probe_CoreGraphics_LayersAndConsumers_option_defaults(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        typealias Info = CGContentToneMappingInfo
        func range(_ value: Info.DynamicRange) -> String {
            value == .standard ? "standard" : value == .constrained ? "constrained" : value == .high ? "high" : "other"
        }
        func level(_ name: String, _ o: Info.DefaultOptions) {
            r.record(name, [levelName(o.contentAverageLightLevel), range(o.preferredDynamicRange)])
        }
        level("empty", Info.DefaultOptions())
        level("rangeGiven", Info.DefaultOptions(preferredDynamicRange: .high))
        level("levelGiven", Info.DefaultOptions(contentAverageLightLevel: .nits(400)))
        func gamma(_ name: String, _ o: Info.EXRGammaOptions) {
            r.record(name, [o.defog, o.exposure, o.kneeHigh, o.kneeLow])
        }
        gamma("exrEmpty", Info.EXRGammaOptions())
        gamma("exrDefogGiven", Info.EXRGammaOptions(defog: 0.25))
        gamma("exrKneeGiven", Info.EXRGammaOptions(kneeLow: -1.5))
        func itu(_ name: String, _ o: Info.ITURecommendedOptions) {
            r.record(name, [o.skipBoostToHDR, o.use100nitsHLGOOTF, o.useBT1886ForCoreVideoGamma, o.useLegacyHDREcosystem])
        }
        itu("ituEmpty", Info.ITURecommendedOptions())
        itu("ituFirstGiven", Info.ITURecommendedOptions(skipBoostToHDR: false))
        itu("ituLastGiven", Info.ITURecommendedOptions(useLegacyHDREcosystem: false))
    }
}
