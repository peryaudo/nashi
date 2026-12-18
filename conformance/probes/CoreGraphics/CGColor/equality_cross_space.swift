// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_equality_cross_space(_ r: Recorder) {
    let first = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0.2, 0.4, 0.6, 0.8])!
    let second = CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [0.2, 0.4, 0.6, 0.8])!
    r.record("equal", first == second)
    r.record("reverse", second == first)
    if first == second { r.record("hashEqual", first.hashValue == second.hashValue) }
    r.record("setCount", Set([first, second]).count)
    r.record("firstBits", first.components?.map { String(Double($0).bitPattern, radix: 16) })
    r.record("secondBits", second.components?.map { String(Double($0).bitPattern, radix: 16) })
}
