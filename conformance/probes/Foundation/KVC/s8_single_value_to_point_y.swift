// SPDX-License-Identifier: Apache-2.0
// S8: the y a CGPoint setter receives from an NSValue of a struct of one double.
import Foundation
import ProbeKit

private struct Single {
    var first: Double
}

private final class Holder: NSObject {
    @objc var v: CGPoint = CGPoint(x: 7, y: 9)
}

func probe_Foundation_KVC_s8_single_value_to_point_y(_ r: Recorder) {
    let o = Holder()
    var single = Single(first: -2.5)
    let boxed = NSValue(bytes: &single, objCType: "{Single=d}")
    o.setValue(boxed, forKey: "v")
    // The initial y (9), the boxed double (-2.5) and zero tell apart a kept, a
    // copied and a zeroed component. The oracle's repeated runs reject the probe
    // if the value is not stable.
    r.record("y", Double(o.v.y))
}
