// SPDX-License-Identifier: Apache-2.0
// S8: a two-double box with field names on a CGPoint setter, other inputs.
import Foundation
import ProbeKit

private struct Pair {
    var first: Double
    var second: Double
}

private final class Holder: NSObject {
    @objc var v: CGPoint = CGPoint(x: 11, y: 13)
}

func probe_Foundation_KVC_s8_named_pair_value_to_point_other(_ r: Recorder) {
    let o = Holder()
    var pair = Pair(first: -6.25, second: 0.125)
    let boxed = NSValue(bytes: &pair, objCType: "{Pair=\"first\"d\"second\"d}")
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.x))
    r.record("y", Double(o.v.y))
}
