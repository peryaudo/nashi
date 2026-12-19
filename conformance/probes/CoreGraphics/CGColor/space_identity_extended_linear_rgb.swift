// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_space_identity_extended_linear_rgb(_ r: Recorder) {
    let name = "kCGColorSpaceExtendedLinearSRGB" as CFString
    let first = CGColorSpace(name: name)
    let second = CGColorSpace(name: name)
    let color = CGColor(red: 0.3, green: 0.6, blue: 0.2, alpha: 0.8)
    r.record("accepted", first != nil && second != nil)
    guard let first, let second, let original = color.colorSpace else { return }
    r.record("repeatedIdentity", first === second)
    r.record("initializerIdentity", first === original)
}
