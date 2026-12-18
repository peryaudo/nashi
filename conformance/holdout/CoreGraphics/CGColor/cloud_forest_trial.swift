// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_cloud_forest_trial(_ r: Recorder) {
    let first = CGColor(red: 0.3, green: 0.5, blue: 0.7, alpha: 0.9)
    let second = CGColor(red: 0.3, green: 0.5, blue: 0.7, alpha: 0.9)
    r.record("equal", first == second)
    r.record("reverse", second == first)
    if first == second { r.record("hashEqual", first.hashValue == second.hashValue) }
    r.record("setCount", Set([first, second]).count)
    r.record("firstBits", first.components?.map { String(Double($0).bitPattern, radix: 16) })
    r.record("secondBits", second.components?.map { String(Double($0).bitPattern, radix: 16) })
}
