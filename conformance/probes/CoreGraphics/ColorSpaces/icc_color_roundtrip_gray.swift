// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_icc_color_roundtrip_gray(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("genericGrayGamma2_2", CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)),
        ("linearGray", CGColorSpace(name: CGColorSpace.linearGray)),
        ("extendedGray", CGColorSpace(name: CGColorSpace.extendedGray)),
        ("extendedLinearGray", CGColorSpace(name: CGColorSpace.extendedLinearGray)),
    ]
    let components: [CGFloat] = [0.4, 1]
    guard let destination = CGColorSpace(name: CGColorSpace.sRGB) else {
        r.record("destinationAvailable", false)
        return
    }
    for (key, candidate) in inputs {
        guard let source = candidate else {
            r.record(key + ".sourceAvailable", false)
            continue
        }
        r.record(key + ".sourceModel", source.model.rawValue)
        r.record(key + ".sourceCount", source.numberOfComponents)
        guard source.numberOfComponents == components.count - 1 else { continue }
        let original = CGColor(colorSpace: source, components: components)
        let originalConverted = original?.converted(to: destination, intent: .defaultIntent, options: nil)
        r.record(key + ".original", originalConverted?.components?.map { Double($0) }, as: .color)
        guard let data = source.copyICCData(), let restored = CGColorSpace(iccData: data) else {
            r.record(key + ".restoredAvailable", false)
            continue
        }
        r.record(key + ".restoredModel", restored.model.rawValue)
        r.record(key + ".restoredCount", restored.numberOfComponents)
        guard restored.numberOfComponents == components.count - 1 else { continue }
        let restoredColor = CGColor(colorSpace: restored, components: components)
        let restoredConverted = restoredColor?.converted(to: destination, intent: .defaultIntent, options: nil)
        r.record(key + ".restored", restoredConverted?.components?.map { Double($0) }, as: .color)
    }
}
