// SPDX-License-Identifier: Apache-2.0
// S8: a CGRect setter given a CGSize box.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v = CGRect(x: 7, y: 9, width: 11, height: 13)
    @objc var size = CGSize(width: 3, height: 4)
}

func probe_Foundation_KVC_s8_size_value_to_rect(_ r: Recorder) {
    let o = Holder()
    guard let boxed = o.value(forKey: "size") as? NSValue else {
        r.record("is_value", false)
        return
    }
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.origin.x))
    r.record("y", Double(o.v.origin.y))
    r.record("width", Double(o.v.size.width))
    r.record("height", Double(o.v.size.height))
}
