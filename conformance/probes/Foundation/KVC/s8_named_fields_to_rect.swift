// SPDX-License-Identifier: Apache-2.0
// S8: a CGRect setter given a same-size foreign struct box with named fields.
import Foundation
import ProbeKit

private struct Pair {
    var first: Double
    var second: Double
}

private struct Quad {
    var first: Pair
    var second: Pair
}

private final class Holder: NSObject {
    @objc var v = CGRect(x: 7, y: 9, width: 11, height: 13)
}

func probe_Foundation_KVC_s8_named_fields_to_rect(_ r: Recorder) {
    let o = Holder()
    var quad = Quad(first: Pair(first: 1.5, second: -2.5), second: Pair(first: 3, second: 4))
    let encoding = "{Quad=\"first\"{Pair=\"first\"d\"second\"d}\"second\"{Pair=\"first\"d\"second\"d}}"
    let boxed = NSValue(bytes: &quad, objCType: encoding)
    o.setValue(boxed, forKey: "v")
    r.record("x", Double(o.v.origin.x))
    r.record("y", Double(o.v.origin.y))
    r.record("width", Double(o.v.size.width))
    r.record("height", Double(o.v.size.height))
}
