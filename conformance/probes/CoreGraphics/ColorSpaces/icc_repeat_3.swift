// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_icc_repeat_3(_ r: Recorder) {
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
        let first = space.copyICCData() as Data?
        r.record(key + ".repeat", first == (space.copyICCData() as Data?))
        r.record(key + ".deprecated", first == (space.iccData as Data?))
    }
}
