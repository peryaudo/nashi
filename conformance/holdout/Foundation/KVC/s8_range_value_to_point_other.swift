// SPDX-License-Identifier: Apache-2.0
// S8: a CGPoint setter given an NSValue of an NSRange, with other components.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v: CGPoint = CGPoint(x: 11, y: 13)
}

func probe_Foundation_KVC_s8_range_value_to_point_other(_ r: Recorder) {
    let o = Holder()
    let range = NSRange(
        location: Int(Double(6.25).bitPattern),
        length: Int(Double(0.125).bitPattern))
    o.setValue(NSValue(range: range), forKey: "v")
    r.record("x", Double(o.v.x))
    r.record("y", Double(o.v.y))
}
