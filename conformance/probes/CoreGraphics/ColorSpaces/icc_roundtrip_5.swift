// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_icc_roundtrip_5(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("itur_2100_PQ", CGColorSpace(name: CGColorSpace.itur_2100_PQ)),
        ("itur_709_HLG", CGColorSpace(name: CGColorSpace.itur_709_HLG)),
        ("itur_709_PQ", CGColorSpace(name: CGColorSpace.itur_709_PQ)),
        ("linearDisplayP3", CGColorSpace(name: CGColorSpace.linearDisplayP3)),
        ("linearITUR_2020", CGColorSpace(name: CGColorSpace.linearITUR_2020)),
        ("sRGB", CGColorSpace(name: CGColorSpace.sRGB)),
        ("extendedSRGB", CGColorSpace(name: CGColorSpace.extendedSRGB)),
    ]
    for (key, candidate) in inputs {
        guard let space = candidate else {
            r.record(key, nil)
            continue
        }
        guard let data = space.copyICCData() else {
            r.record(key + ".profile", false)
            continue
        }
        let result = CGColorSpace(iccData: data)
        r.record(key + ".present", result != nil)
        if let result = result {
            r.record(key + ".name", result.name as String?)
            r.record(key + ".model", result.model.rawValue)
            r.record(key + ".count", result.numberOfComponents)
            r.record(key + ".wide", result.isWideGamutRGB)
            r.record(key + ".output", result.supportsOutput)
            r.record(key + ".hdr", result.isHDR())
            r.record(key + ".extended", CGColorSpaceUsesExtendedRange(result))
            r.record(key + ".itur", CGColorSpaceUsesITUR_2100TF(result))
            r.record(key + ".pq", CGColorSpaceIsPQBased(result))
            r.record(key + ".hlg", CGColorSpaceIsHLGBased(result))
            r.record(key + ".equalInput", result == space)
            r.record(key + ".identicalInput", result === space)
            if let name = result.name, let named = CGColorSpace(name: name) {
                r.record(key + ".equalNamed", result == named)
                r.record(key + ".identicalNamed", result === named)
            }
        }
        if let result {
            r.record(key + ".bytesEqual", (result.copyICCData() as Data?) == (data as Data))
        }
    }
}
