// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_named_creation_6(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("genericGrayGamma2_2", CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)),
        ("extendedGray", CGColorSpace(name: CGColorSpace.extendedGray)),
        ("genericRGB", CGColorSpace(name: "kCGColorSpaceGenericRGB" as CFString)),
        ("genericGray", CGColorSpace(name: "kCGColorSpaceGenericGray" as CFString)),
        ("deviceRGB", CGColorSpaceCreateDeviceRGB()),
        ("deviceGray", CGColorSpaceCreateDeviceGray()),
        ("deviceCMYK", CGColorSpaceCreateDeviceCMYK()),
    ]
    for (key, space) in inputs {
        r.record(key, space != nil)
    }
}
