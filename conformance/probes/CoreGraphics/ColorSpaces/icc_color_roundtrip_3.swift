// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_icc_color_roundtrip_3(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("dcip3", CGColorSpace(name: CGColorSpace.dcip3)),
        ("itur_709", CGColorSpace(name: CGColorSpace.itur_709)),
        ("rommrgb", CGColorSpace(name: CGColorSpace.rommrgb)),
        ("itur_2020", CGColorSpace(name: CGColorSpace.itur_2020)),
        ("itur_2020_HLG", CGColorSpace(name: CGColorSpace.itur_2020_HLG)),
        ("itur_2020_PQ_EOTF", CGColorSpace(name: CGColorSpace.itur_2020_PQ_EOTF)),
        ("extendedLinearITUR_2020", CGColorSpace(name: CGColorSpace.extendedLinearITUR_2020)),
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
