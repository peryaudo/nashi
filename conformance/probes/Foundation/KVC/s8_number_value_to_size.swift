// SPDX-License-Identifier: Apache-2.0
// S8: a CGSize setter given an NSNumber, a scalar NSValue subclass.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v: CGSize = CGSize(width: 2, height: 3)
}

func probe_Foundation_KVC_s8_number_value_to_size(_ r: Recorder) {
    let o = Holder()
    o.setValue(NSNumber(value: 1.5), forKey: "v")
    r.record("width", Double(o.v.width))
    // The box holds no second component, so only whether the other one kept
    // its old value is recorded; bytes past the box may not be stable.
    r.record("height_kept", o.v.height == 3)
}
