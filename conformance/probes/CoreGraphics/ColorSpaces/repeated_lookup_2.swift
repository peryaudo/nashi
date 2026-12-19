// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_repeated_lookup_2(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("extendedLinearGray", CGColorSpace(name: CGColorSpace.extendedLinearGray)),
        ("genericCMYK", CGColorSpace(name: CGColorSpace.genericCMYK)),
        ("genericRGBLinear", CGColorSpace(name: CGColorSpace.genericRGBLinear)),
        ("genericXYZ", CGColorSpace(name: CGColorSpace.genericXYZ)),
        ("genericLab", CGColorSpace(name: CGColorSpace.genericLab)),
        ("acescgLinear", CGColorSpace(name: CGColorSpace.acescgLinear)),
        ("adobeRGB1998", CGColorSpace(name: CGColorSpace.adobeRGB1998)),
    ]
    let repeated: [(String, CGColorSpace?)] = [
        ("extendedLinearGray", CGColorSpace(name: CGColorSpace.extendedLinearGray)),
        ("genericCMYK", CGColorSpace(name: CGColorSpace.genericCMYK)),
        ("genericRGBLinear", CGColorSpace(name: CGColorSpace.genericRGBLinear)),
        ("genericXYZ", CGColorSpace(name: CGColorSpace.genericXYZ)),
        ("genericLab", CGColorSpace(name: CGColorSpace.genericLab)),
        ("acescgLinear", CGColorSpace(name: CGColorSpace.acescgLinear)),
        ("adobeRGB1998", CGColorSpace(name: CGColorSpace.adobeRGB1998)),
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
