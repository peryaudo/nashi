// SPDX-License-Identifier: Apache-2.0
// S8: a CGSize setter given an NSValue with the encoding its getter reports.
import Foundation
import ProbeKit

private final class CGSizeBox: NSObject {
    @objc var v: CGSize = CGSize(width: 7, height: 9)
}

func probe_Foundation_KVC_s8_value_to_size(_ r: Recorder) {
    let o = CGSizeBox()
    guard let current = o.value(forKey: "v") as? NSValue else {
        r.record("is_value", false)
        return
    }
    var new = CGSize(width: 1.5, height: -2)
    let boxed = NSValue(bytes: &new, objCType: current.objCType)
    o.setValue(boxed, forKey: "v")
    r.record("width", Double(o.v.width))
    r.record("height", Double(o.v.height))
}
