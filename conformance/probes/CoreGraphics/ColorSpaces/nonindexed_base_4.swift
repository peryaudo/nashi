// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_nonindexed_base_4(_ r: Recorder) {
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
        let base = space.baseColorSpace
        r.record(key + ".present", base != nil)
        r.record(key, base?.name as String?)
    }
}
