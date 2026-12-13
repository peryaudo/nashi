// SPDX-License-Identifier: Apache-2.0
// S8: a CGPoint setter given an NSValue of a struct of one double, half the point's size.
import Foundation
import ProbeKit

private struct Single {
    var first: Double
}

private final class Holder: NSObject {
    @objc var v: CGPoint = CGPoint(x: 7, y: 9)
}

func probe_Foundation_KVC_s8_single_value_to_point(_ r: Recorder) {
    let o = Holder()
    var single = Single(first: 1.5)
    let boxed = NSValue(bytes: &single, objCType: "{Single=d}")
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.x))
    // The box holds no second component, so only whether y kept its old value
    // is recorded; bytes past the box are not a stable value.
    r.record("y_kept", o.v.y == 9)
}
