// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_nonindexed_base_2(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("extendedLinearGray", CGColorSpace(name: CGColorSpace.extendedLinearGray)),
        ("genericCMYK", CGColorSpace(name: CGColorSpace.genericCMYK)),
        ("genericRGBLinear", CGColorSpace(name: CGColorSpace.genericRGBLinear)),
        ("genericXYZ", CGColorSpace(name: CGColorSpace.genericXYZ)),
        ("genericLab", CGColorSpace(name: CGColorSpace.genericLab)),
        ("acescgLinear", CGColorSpace(name: CGColorSpace.acescgLinear)),
        ("adobeRGB1998", CGColorSpace(name: CGColorSpace.adobeRGB1998)),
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
