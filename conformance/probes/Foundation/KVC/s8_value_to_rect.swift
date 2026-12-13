// SPDX-License-Identifier: Apache-2.0
// S8: a CGRect setter given an NSValue with the encoding its getter reports.
import Foundation
import ProbeKit

private final class CGRectBox: NSObject {
    @objc var v: CGRect = CGRect(x: 7, y: 9, width: 11, height: 13)
}

func probe_Foundation_KVC_s8_value_to_rect(_ r: Recorder) {
    let o = CGRectBox()
    guard let current = o.value(forKey: "v") as? NSValue else {
        r.record("is_value", false)
        return
    }
    var new = CGRect(x: 1.5, y: -2, width: 3, height: 4)
    let boxed = NSValue(bytes: &new, objCType: current.objCType)
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.origin.x))
    r.record("y", Double(o.v.origin.y))
    r.record("width", Double(o.v.size.width))
    r.record("height", Double(o.v.size.height))
}
