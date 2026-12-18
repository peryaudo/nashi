// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_space_cross_equality(_ r: Recorder) {
    let device = CGColorSpaceCreateDeviceRGB()
    let standard = CGColorSpace(name: CGColorSpace.sRGB)!
    let extended = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    r.record("deviceStandard", device == standard)
    r.record("standardExtended", standard == extended)
    r.record("deviceExtended", device == extended)
    r.record("setCount", Set([device, standard, extended]).count)
}
