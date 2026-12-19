// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_icc_header_5(_ r: Recorder) {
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
