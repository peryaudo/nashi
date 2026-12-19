// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_repeated_lookup_3(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("dcip3", CGColorSpace(name: CGColorSpace.dcip3)),
        ("itur_709", CGColorSpace(name: CGColorSpace.itur_709)),
        ("rommrgb", CGColorSpace(name: CGColorSpace.rommrgb)),
        ("itur_2020", CGColorSpace(name: CGColorSpace.itur_2020)),
        ("itur_2020_HLG", CGColorSpace(name: CGColorSpace.itur_2020_HLG)),
        ("itur_2020_PQ_EOTF", CGColorSpace(name: CGColorSpace.itur_2020_PQ_EOTF)),
        ("extendedLinearITUR_2020", CGColorSpace(name: CGColorSpace.extendedLinearITUR_2020)),
    ]
    let repeated: [(String, CGColorSpace?)] = [
        ("dcip3", CGColorSpace(name: CGColorSpace.dcip3)),
        ("itur_709", CGColorSpace(name: CGColorSpace.itur_709)),
        ("rommrgb", CGColorSpace(name: CGColorSpace.rommrgb)),
        ("itur_2020", CGColorSpace(name: CGColorSpace.itur_2020)),
        ("itur_2020_HLG", CGColorSpace(name: CGColorSpace.itur_2020_HLG)),
        ("itur_2020_PQ_EOTF", CGColorSpace(name: CGColorSpace.itur_2020_PQ_EOTF)),
        ("extendedLinearITUR_2020", CGColorSpace(name: CGColorSpace.extendedLinearITUR_2020)),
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
