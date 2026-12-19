// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_icc_color_roundtrip_4(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("coreMedia709", CGColorSpace(name: CGColorSpace.coreMedia709)),
        ("displayP3_PQ", CGColorSpace(name: CGColorSpace.displayP3_PQ)),
        ("extendedDisplayP3", CGColorSpace(name: CGColorSpace.extendedDisplayP3)),
        ("extendedITUR_2020", CGColorSpace(name: CGColorSpace.extendedITUR_2020)),
        ("itur_2020_PQ", CGColorSpace(name: CGColorSpace.itur_2020_PQ)),
        ("itur_2020_sRGBGamma", CGColorSpace(name: CGColorSpace.itur_2020_sRGBGamma)),
        ("itur_2100_HLG", CGColorSpace(name: CGColorSpace.itur_2100_HLG)),
    ]
    for (key, candidate) in inputs {
        guard let space = candidate else {
            r.record(key, nil)
            continue
        }
        guard space.model == .rgb, let data = space.copyICCData(),
              let restored = CGColorSpace(iccData: data), restored.model == .rgb,
              let destination = CGColorSpace(name: CGColorSpace.sRGB),
              let originalColor = CGColor(colorSpace: space, components: [0.2, 0.4, 0.6, 1]),
              let restoredColor = CGColor(colorSpace: restored, components: [0.2, 0.4, 0.6, 1]) else {
            r.record(key + ".available", false)
            continue
        }
        let original = originalColor.converted(to: destination, intent: .defaultIntent, options: nil)?.components
        let copy = restoredColor.converted(to: destination, intent: .defaultIntent, options: nil)?.components
        r.record(key + ".original", original?.map { Double($0) }, as: .color)
        r.record(key + ".restored", copy?.map { Double($0) }, as: .color)
    }
}
