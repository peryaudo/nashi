// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_LayersAndConsumers_tone_mapping_raw_values(_ r: Recorder) {
    if #available(iOS 18.0, macOS 15.0, *) {
        let cases: [(String, CGToneMapping)] = [("default", CGToneMapping.`default`), ("imageSpecificLumaScaling", CGToneMapping.imageSpecificLumaScaling), ("referenceWhiteBased", CGToneMapping.referenceWhiteBased), ("ituRecommended", CGToneMapping.ituRecommended), ("exrGamma", CGToneMapping.exrGamma), ("none", CGToneMapping.none)]
        for (name, value) in cases {
            r.record(name, Int(value.rawValue))
        }
        r.record("fromRaw", (0...7).map { raw -> String? in
            guard let value = CGToneMapping(rawValue: UInt32(raw)) else { return nil }
            return cases.first { $0.1 == value }?.0 ?? "other"
        })
    }
}
