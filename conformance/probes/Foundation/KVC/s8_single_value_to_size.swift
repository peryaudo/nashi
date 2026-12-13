// SPDX-License-Identifier: Apache-2.0
// S8: a CGSize setter given an NSValue of a struct of one double, half the size's size.
import Foundation
import ProbeKit

private struct Single {
    var first: Double
}

private final class Holder: NSObject {
    @objc var v: CGSize = CGSize(width: 11, height: 13)
}

func probe_Foundation_KVC_s8_single_value_to_size(_ r: Recorder) {
    let o = Holder()
    var single = Single(first: 1.5)
    let boxed = NSValue(bytes: &single, objCType: "{Single=d}")
    o.setValue(boxed, forKey: "v")
    r.record("width", Double(o.v.width))
    r.record("height", Double(o.v.height))
}
