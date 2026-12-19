// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_icc_header_1(_ r: Recorder) {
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
        guard let data = space.copyICCData() as Data?, data.count >= 128 else {
            r.record(key + ".header", false)
            continue
        }
        let bytes = Array(data.prefix(128))
        let declared = bytes.prefix(4).reduce(0) { $0 * 256 + Int($1) }
        r.record(key + ".lengthMatches", declared == data.count)
        r.record(key + ".signature", String(decoding: bytes[36..<40], as: UTF8.self))
        r.record(key + ".color", String(decoding: bytes[16..<20], as: UTF8.self))
        r.record(key + ".connection", String(decoding: bytes[20..<24], as: UTF8.self))
        r.record(key + ".version", Int(bytes[8]))
    }
}
