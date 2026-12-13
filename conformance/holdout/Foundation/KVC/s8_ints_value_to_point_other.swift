// SPDX-License-Identifier: Apache-2.0
// S8: a two-integer box on a CGPoint setter, other inputs.
import Foundation
import ProbeKit

private struct Ints {
    var first: Int
    var second: Int
}

private final class Holder: NSObject {
    @objc var v: CGPoint = CGPoint(x: 11, y: 13)
}

func probe_Foundation_KVC_s8_ints_value_to_point_other(_ r: Recorder) {
    let o = Holder()
    // The fields are the bit patterns of two doubles, so a byte copy and a
    // numeric conversion give different results.
    var ints = Ints(
        first: Int(Double(6.25).bitPattern),
        second: Int(Double(0.125).bitPattern))
    let boxed = NSValue(bytes: &ints, objCType: "{Ints=qq}")
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.x))
    r.record("y", Double(o.v.y))
}
