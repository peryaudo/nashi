// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_named_equality_matrix(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("displayP3", CGColorSpace(name: CGColorSpace.displayP3)),
        ("displayP3_HLG", CGColorSpace(name: CGColorSpace.displayP3_HLG)),
        ("displayP3_PQ_EOTF", CGColorSpace(name: CGColorSpace.displayP3_PQ_EOTF)),
        ("extendedLinearDisplayP3", CGColorSpace(name: CGColorSpace.extendedLinearDisplayP3)),
        ("linearSRGB", CGColorSpace(name: CGColorSpace.linearSRGB)),
        ("extendedLinearSRGB", CGColorSpace(name: CGColorSpace.extendedLinearSRGB)),
        ("linearGray", CGColorSpace(name: CGColorSpace.linearGray)),
        ("extendedLinearGray", CGColorSpace(name: CGColorSpace.extendedLinearGray)),
        ("genericCMYK", CGColorSpace(name: CGColorSpace.genericCMYK)),
        ("genericRGBLinear", CGColorSpace(name: CGColorSpace.genericRGBLinear)),
        ("genericXYZ", CGColorSpace(name: CGColorSpace.genericXYZ)),
        ("genericLab", CGColorSpace(name: CGColorSpace.genericLab)),
        ("acescgLinear", CGColorSpace(name: CGColorSpace.acescgLinear)),
        ("adobeRGB1998", CGColorSpace(name: CGColorSpace.adobeRGB1998)),
        ("dcip3", CGColorSpace(name: CGColorSpace.dcip3)),
        ("itur_709", CGColorSpace(name: CGColorSpace.itur_709)),
        ("rommrgb", CGColorSpace(name: CGColorSpace.rommrgb)),
        ("itur_2020", CGColorSpace(name: CGColorSpace.itur_2020)),
        ("itur_2020_HLG", CGColorSpace(name: CGColorSpace.itur_2020_HLG)),
        ("itur_2020_PQ_EOTF", CGColorSpace(name: CGColorSpace.itur_2020_PQ_EOTF)),
        ("extendedLinearITUR_2020", CGColorSpace(name: CGColorSpace.extendedLinearITUR_2020)),
        ("coreMedia709", CGColorSpace(name: CGColorSpace.coreMedia709)),
        ("displayP3_PQ", CGColorSpace(name: CGColorSpace.displayP3_PQ)),
        ("extendedDisplayP3", CGColorSpace(name: CGColorSpace.extendedDisplayP3)),
        ("extendedITUR_2020", CGColorSpace(name: CGColorSpace.extendedITUR_2020)),
        ("itur_2020_PQ", CGColorSpace(name: CGColorSpace.itur_2020_PQ)),
        ("itur_2020_sRGBGamma", CGColorSpace(name: CGColorSpace.itur_2020_sRGBGamma)),
        ("itur_2100_HLG", CGColorSpace(name: CGColorSpace.itur_2100_HLG)),
        ("itur_2100_PQ", CGColorSpace(name: CGColorSpace.itur_2100_PQ)),
        ("itur_709_HLG", CGColorSpace(name: CGColorSpace.itur_709_HLG)),
        ("itur_709_PQ", CGColorSpace(name: CGColorSpace.itur_709_PQ)),
        ("linearDisplayP3", CGColorSpace(name: CGColorSpace.linearDisplayP3)),
        ("linearITUR_2020", CGColorSpace(name: CGColorSpace.linearITUR_2020)),
        ("sRGB", CGColorSpace(name: CGColorSpace.sRGB)),
        ("extendedSRGB", CGColorSpace(name: CGColorSpace.extendedSRGB)),
        ("genericGrayGamma2_2", CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)),
        ("extendedGray", CGColorSpace(name: CGColorSpace.extendedGray)),
        ("genericRGB", CGColorSpace(name: "kCGColorSpaceGenericRGB" as CFString)),
        ("genericGray", CGColorSpace(name: "kCGColorSpaceGenericGray" as CFString)),
        ("deviceRGB", CGColorSpaceCreateDeviceRGB()),
        ("deviceGray", CGColorSpaceCreateDeviceGray()),
        ("deviceCMYK", CGColorSpaceCreateDeviceCMYK()),
    ]
    let spaces = inputs.compactMap { key, value in value.map { (key, $0) } }
    var equalPairs: [[String]] = []
    var hashesAgree = true
    for i in spaces.indices {
        for j in spaces.indices where j > i && spaces[i].1 == spaces[j].1 {
            equalPairs.append([spaces[i].0, spaces[j].0])
            hashesAgree = hashesAgree && spaces[i].1.hashValue == spaces[j].1.hashValue
        }
    }
    r.record("equalPairs", equalPairs)
    r.record("distinctCount", Set(spaces.map { $0.1 }).count)
    r.record("equalHashes", hashesAgree)
}
