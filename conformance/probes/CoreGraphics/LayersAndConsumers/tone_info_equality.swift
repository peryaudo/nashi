// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_tone_info_equality(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        typealias Info = CGContentToneMappingInfo
        let plain = Info.DefaultOptions()
        let bright = Info.DefaultOptions(contentAverageLightLevel: .nits(1000), preferredDynamicRange: .high)
        r.record("none", Info.none == Info.none)
        r.record("samePayload", Info.default(plain) == Info.default(Info.DefaultOptions()))
        r.record("otherPayload", Info.default(plain) == Info.default(bright))
        r.record("otherCase", Info.default(plain) == Info.referenceWhiteBased(plain))
        r.record("levels", Set<Info.LightLevel>([.relative(0), .nits(0), .relative(0), .nits(1)]).count)
        r.record("ranges", Set<Info.DynamicRange>([.standard, .constrained, .high, .standard]).count)
        r.record("options", Set([plain, bright, Info.DefaultOptions()]).count)
        r.record("exr", Info.EXRGammaOptions() == Info.EXRGammaOptions(exposure: 1))
        r.record("itu", Info.ITURecommendedOptions() == Info.ITURecommendedOptions(use100nitsHLGOOTF: true))
        r.record("infos", Set<Info>([.none, .default(plain), .default(bright), .imageSpecificLumaScaling(plain), .exrGamma(Info.EXRGammaOptions()), .ituRecommended(Info.ITURecommendedOptions()), .none]).count)
    }
}
