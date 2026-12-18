// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_space_gray_cross_equality(_ r: Recorder) {
    let first = CGColorSpaceCreateDeviceGray()
    let second = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
    r.record("equal", first == second)
    r.record("setCount", Set([first, second]).count)
}
