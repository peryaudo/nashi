// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_space_identity_device_rgb(_ r: Recorder) {
    let original = CGColorSpaceCreateDeviceRGB()
    let name = "kCGColorSpaceDeviceRGB" as CFString
    let first = CGColorSpace(name: name)
    let second = CGColorSpace(name: name)
    r.record("accepted", first != nil && second != nil)
    guard let first, let second else { return }
    r.record("repeatedIdentity", first === second)
    r.record("factoryIdentity", first === original)
}
