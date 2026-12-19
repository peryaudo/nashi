// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_repeated_lookup_6(_ r: Recorder) {
    let inputs: [(String, CGColorSpace?)] = [
        ("genericGrayGamma2_2", CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)),
        ("extendedGray", CGColorSpace(name: CGColorSpace.extendedGray)),
        ("genericRGB", CGColorSpace(name: "kCGColorSpaceGenericRGB" as CFString)),
        ("genericGray", CGColorSpace(name: "kCGColorSpaceGenericGray" as CFString)),
        ("deviceRGB", CGColorSpaceCreateDeviceRGB()),
        ("deviceGray", CGColorSpaceCreateDeviceGray()),
        ("deviceCMYK", CGColorSpaceCreateDeviceCMYK()),
    ]
    let repeated: [(String, CGColorSpace?)] = [
        ("genericGrayGamma2_2", CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)),
        ("extendedGray", CGColorSpace(name: CGColorSpace.extendedGray)),
        ("genericRGB", CGColorSpace(name: "kCGColorSpaceGenericRGB" as CFString)),
        ("genericGray", CGColorSpace(name: "kCGColorSpaceGenericGray" as CFString)),
        ("deviceRGB", CGColorSpaceCreateDeviceRGB()),
        ("deviceGray", CGColorSpaceCreateDeviceGray()),
        ("deviceCMYK", CGColorSpaceCreateDeviceCMYK()),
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
