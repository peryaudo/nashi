// SPDX-License-Identifier: Apache-2.0
// S8: a CGRect setter given a scalar double box.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v = CGRect(x: 7, y: 9, width: 11, height: 13)
}

func probe_Foundation_KVC_s8_scalar_value_to_rect(_ r: Recorder) {
    let o = Holder()
    var scalar = 1.5
    let boxed = NSValue(bytes: &scalar, objCType: "d")
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.origin.x))
    r.record("y", Double(o.v.origin.y))
    r.record("width", Double(o.v.size.width))
    r.record("height", Double(o.v.size.height))
}
