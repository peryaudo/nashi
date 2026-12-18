// SPDX-License-Identifier: Apache-2.0
// The iOS compiler rejects CGColor.clear. Exercise the equivalent device RGB values.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_clear(_ r: Recorder) {
    let space = CGColorSpaceCreateDeviceRGB()
    let color = CGColor(colorSpace: space, components: [0, 0, 0, 0])
    r.record("present", color != nil)
    r.record("components", color?.components?.map { Double($0) })
    r.record("bits", color?.components?.map { String(Double($0).bitPattern, radix: 16) })
    r.record("alpha", color.map { Double($0.alpha) })
}
