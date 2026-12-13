// SPDX-License-Identifier: Apache-2.0
// S8: a CGPoint setter given an NSNumber, a scalar NSValue subclass.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v: CGPoint = CGPoint(x: 7, y: 9)
}

func probe_Foundation_KVC_s8_number_value_to_point(_ r: Recorder) {
    let o = Holder()
    o.setValue(NSNumber(value: 1.5), forKey: "v")
    r.record("x", Double(o.v.x))
    // The box holds no second component, so only whether the other one kept
    // its old value is recorded; bytes past the box may not be stable.
    r.record("y_kept", o.v.y == 9)
}
