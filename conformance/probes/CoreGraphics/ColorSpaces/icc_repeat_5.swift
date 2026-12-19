// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_icc_repeat_5(_ r: Recorder) {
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
        let first = space.copyICCData() as Data?
        r.record(key + ".repeat", first == (space.copyICCData() as Data?))
        r.record(key + ".deprecated", first == (space.iccData as Data?))
    }
}
