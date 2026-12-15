// SPDX-License-Identifier: Apache-2.0
// S8: a CGRect setter given an NSRange box.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v = CGRect(x: 7, y: 9, width: 11, height: 13)
}

func probe_Foundation_KVC_s8_range_value_to_rect(_ r: Recorder) {
    let o = Holder()
    let boxed = NSValue(range: NSRange(location: 3, length: 4))
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.origin.x))
    r.record("y", Double(o.v.origin.y))
    r.record("width", Double(o.v.size.width))
    r.record("height", Double(o.v.size.height))
}
