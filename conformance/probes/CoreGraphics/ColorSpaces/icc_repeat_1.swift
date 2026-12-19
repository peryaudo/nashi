// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_icc_repeat_1(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("displayP3", CGColorSpace(name: CGColorSpace.displayP3)),
        ("displayP3_HLG", CGColorSpace(name: CGColorSpace.displayP3_HLG)),
        ("displayP3_PQ_EOTF", CGColorSpace(name: CGColorSpace.displayP3_PQ_EOTF)),
        ("extendedLinearDisplayP3", CGColorSpace(name: CGColorSpace.extendedLinearDisplayP3)),
        ("linearSRGB", CGColorSpace(name: CGColorSpace.linearSRGB)),
        ("extendedLinearSRGB", CGColorSpace(name: CGColorSpace.extendedLinearSRGB)),
        ("linearGray", CGColorSpace(name: CGColorSpace.linearGray)),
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
