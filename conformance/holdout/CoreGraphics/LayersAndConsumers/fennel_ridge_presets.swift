// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_fennel_ridge_presets(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        typealias Info = CGContentToneMappingInfo
        var options = Info.DefaultOptions(contentAverageLightLevel: .relative(1.5), preferredDynamicRange: .constrained)
        var same = Info.DefaultOptions(preferredDynamicRange: .constrained)
        r.record("differs", options == same)
        same.contentAverageLightLevel = .relative(1.5)
        r.record("matches", options == same)
        r.record("cases", Info.imageSpecificLumaScaling(options) == Info.imageSpecificLumaScaling(same))
        r.record("acrossCases", Info.imageSpecificLumaScaling(options) == Info.referenceWhiteBased(same))
        options.preferredDynamicRange = .high
        r.record("afterChange", options == same)
        let gamma = Info.EXRGammaOptions(exposure: 2, kneeHigh: 3)
        r.record("gamma", [gamma.defog, gamma.exposure, gamma.kneeHigh, gamma.kneeLow])
        let flags = Info.ITURecommendedOptions(use100nitsHLGOOTF: false, useBT1886ForCoreVideoGamma: false)
        r.record("flags", [flags.skipBoostToHDR, flags.use100nitsHLGOOTF, flags.useBT1886ForCoreVideoGamma, flags.useLegacyHDREcosystem])
    }
}
