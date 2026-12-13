// SPDX-License-Identifier: Apache-2.0
// S8: a CGPoint setter given an NSValue with the encoding its getter reports.
import Foundation
import ProbeKit

private final class CGPointBox: NSObject {
    @objc var v: CGPoint = CGPoint(x: 7, y: 9)
}

func probe_Foundation_KVC_s8_value_to_point(_ r: Recorder) {
    let o = CGPointBox()
    guard let current = o.value(forKey: "v") as? NSValue else {
        r.record("is_value", false)
        return
    }
    var new = CGPoint(x: 1.5, y: -2)
    let boxed = NSValue(bytes: &new, objCType: current.objCType)
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.x))
    r.record("y", Double(o.v.y))
}
