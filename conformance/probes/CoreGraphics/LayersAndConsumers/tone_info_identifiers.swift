// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_tone_info_identifiers(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        typealias Info = CGContentToneMappingInfo
        let plain = Info.DefaultOptions()
        let bright = Info.DefaultOptions(contentAverageLightLevel: .nits(1000), preferredDynamicRange: .high)
        let values: [(String, Info)] = [
            ("none", .none), ("plain", .default(plain)), ("bright", .default(bright)),
            ("luma", .imageSpecificLumaScaling(plain)), ("white", .referenceWhiteBased(plain)),
            ("itu", .ituRecommended(Info.ITURecommendedOptions())), ("exr", .exrGamma(Info.EXRGammaOptions())),
        ]
        r.record("type", String(reflecting: type(of: values[0].1.id)))
        // Which cases share an id, as the index of the first case with the same one; no id is
        // written out, since it may be a value that differs from run to run.
        r.record("firstWithSameID", values.map { entry in values.firstIndex { $0.1.id == entry.1.id }! })
        r.record("idRawValue", values.map { Int($0.1.id.rawValue) })
        r.record("idIsValue", values.map { "\($0.1.id)" == "\($0.1)" })
    }
}
