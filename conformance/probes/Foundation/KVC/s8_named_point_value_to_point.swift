// SPDX-License-Identifier: Apache-2.0
// S8: a CGPoint setter given the CGPoint encoding with field names added.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v: CGPoint = CGPoint(x: 7, y: 9)
}

func probe_Foundation_KVC_s8_named_point_value_to_point(_ r: Recorder) {
    let o = Holder()
    var point = CGPoint(x: 1.5, y: -2)
    let boxed = NSValue(bytes: &point, objCType: "{CGPoint=\"x\"d\"y\"d}")
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.x))
    r.record("y", Double(o.v.y))
}
