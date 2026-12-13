// SPDX-License-Identifier: Apache-2.0
// S8: a CGRect setter given an NSValue with the encoding its getter reports.
import Foundation
import ProbeKit

private final class CGRectBox: NSObject {
    @objc var v: CGRect = CGRect(x: -1, y: -3, width: 5, height: 6)
}

func probe_Foundation_KVC_s8_value_to_rect_other(_ r: Recorder) {
    let o = CGRectBox()
    guard let current = o.value(forKey: "v") as? NSValue else {
        r.record("is_value", false)
        return
    }
    var new = CGRect(x: 20, y: 30, width: 0.25, height: 0)
    let boxed = NSValue(bytes: &new, objCType: current.objCType)
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.origin.x))
    r.record("y", Double(o.v.origin.y))
    r.record("width", Double(o.v.size.width))
    r.record("height", Double(o.v.size.height))
}
