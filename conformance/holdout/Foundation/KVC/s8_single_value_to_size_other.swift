// SPDX-License-Identifier: Apache-2.0
// S8: a one-double box on a CGSize setter, other inputs.
import Foundation
import ProbeKit

private struct Single {
    var first: Double
}

private final class Holder: NSObject {
    @objc var v: CGSize = CGSize(width: 2, height: 3)
}

func probe_Foundation_KVC_s8_single_value_to_size_other(_ r: Recorder) {
    let o = Holder()
    var single = Single(first: -6.25)
    let boxed = NSValue(bytes: &single, objCType: "{Single=d}")
    o.setValue(boxed, forKey: "v")
    r.record("width", Double(o.v.width))
    r.record("height", Double(o.v.height))
}
