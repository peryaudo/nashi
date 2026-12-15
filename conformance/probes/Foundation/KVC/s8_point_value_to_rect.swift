// SPDX-License-Identifier: Apache-2.0
// S8: a CGRect setter given a CGPoint box.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v = CGRect(x: 7, y: 9, width: 11, height: 13)
    @objc var point = CGPoint(x: 1.5, y: -2.5)
}

func probe_Foundation_KVC_s8_point_value_to_rect(_ r: Recorder) {
    let o = Holder()
    guard let boxed = o.value(forKey: "point") as? NSValue else {
        r.record("is_value", false)
        return
    }
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.origin.x))
    r.record("y", Double(o.v.origin.y))
    r.record("width", Double(o.v.size.width))
    r.record("height", Double(o.v.size.height))
}
