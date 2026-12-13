// SPDX-License-Identifier: Apache-2.0
// S8: a CGSize setter given an NSValue of a two-double struct whose
// encoding names its fields.
import Foundation
import ProbeKit

private struct Pair {
    var first: Double
    var second: Double
}

private final class Holder: NSObject {
    @objc var v: CGSize = CGSize(width: 2, height: 3)
}

func probe_Foundation_KVC_s8_named_pair_value_to_size(_ r: Recorder) {
    let o = Holder()
    var pair = Pair(first: 1.5, second: -2)
    let boxed = NSValue(bytes: &pair, objCType: "{Pair=\"first\"d\"second\"d}")
    o.setValue(boxed, forKey: "v")
    r.record("width", Double(o.v.width))
    r.record("height", Double(o.v.height))
}
