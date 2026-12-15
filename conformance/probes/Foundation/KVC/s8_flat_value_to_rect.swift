// SPDX-License-Identifier: Apache-2.0
// S8: a CGRect setter given an NSValue with four doubles in a flat struct.
import Foundation
import ProbeKit

private struct FlatRect {
    var x: Double
    var y: Double
    var width: Double
    var height: Double
}

private final class Holder: NSObject {
    @objc var v = CGRect(x: 7, y: 9, width: 11, height: 13)
}

func probe_Foundation_KVC_s8_flat_value_to_rect(_ r: Recorder) {
    let o = Holder()
    var flat = FlatRect(x: 1.5, y: -2.5, width: 3, height: 4)
    let boxed = NSValue(bytes: &flat, objCType: "{X=dddd}")
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.origin.x))
    r.record("y", Double(o.v.origin.y))
    r.record("width", Double(o.v.size.width))
    r.record("height", Double(o.v.size.height))
}
