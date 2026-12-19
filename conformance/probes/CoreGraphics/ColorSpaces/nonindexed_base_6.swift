// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_nonindexed_base_6(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("genericGrayGamma2_2", CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)),
        ("extendedGray", CGColorSpace(name: CGColorSpace.extendedGray)),
        ("genericRGB", CGColorSpace(name: "kCGColorSpaceGenericRGB" as CFString)),
        ("genericGray", CGColorSpace(name: "kCGColorSpaceGenericGray" as CFString)),
        ("deviceRGB", CGColorSpaceCreateDeviceRGB()),
        ("deviceGray", CGColorSpaceCreateDeviceGray()),
        ("deviceCMYK", CGColorSpaceCreateDeviceCMYK()),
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
