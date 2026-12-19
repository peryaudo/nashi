// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_repeated_lookup_4(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("coreMedia709", CGColorSpace(name: CGColorSpace.coreMedia709)),
        ("displayP3_PQ", CGColorSpace(name: CGColorSpace.displayP3_PQ)),
        ("extendedDisplayP3", CGColorSpace(name: CGColorSpace.extendedDisplayP3)),
        ("extendedITUR_2020", CGColorSpace(name: CGColorSpace.extendedITUR_2020)),
        ("itur_2020_PQ", CGColorSpace(name: CGColorSpace.itur_2020_PQ)),
        ("itur_2020_sRGBGamma", CGColorSpace(name: CGColorSpace.itur_2020_sRGBGamma)),
        ("itur_2100_HLG", CGColorSpace(name: CGColorSpace.itur_2100_HLG)),
    ]
    let repeated: [(String, CGColorSpace?)] = [
        ("coreMedia709", CGColorSpace(name: CGColorSpace.coreMedia709)),
        ("displayP3_PQ", CGColorSpace(name: CGColorSpace.displayP3_PQ)),
        ("extendedDisplayP3", CGColorSpace(name: CGColorSpace.extendedDisplayP3)),
        ("extendedITUR_2020", CGColorSpace(name: CGColorSpace.extendedITUR_2020)),
        ("itur_2020_PQ", CGColorSpace(name: CGColorSpace.itur_2020_PQ)),
        ("itur_2020_sRGBGamma", CGColorSpace(name: CGColorSpace.itur_2020_sRGBGamma)),
        ("itur_2100_HLG", CGColorSpace(name: CGColorSpace.itur_2100_HLG)),
    ]
    for ((key, candidate), (_, repeatCandidate)) in zip(inputs, repeated) {
        guard let space = candidate else {
            r.record(key, nil)
            continue
        }
        guard let again = repeatCandidate else {
            r.record(key + ".lookup", false)
            continue
        }
        r.record(key + ".identity", space === again)
        r.record(key + ".equality", space == again)
        r.record(key + ".hash", space.hashValue == again.hashValue)
    }
}
