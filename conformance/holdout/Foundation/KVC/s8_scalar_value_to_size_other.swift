// SPDX-License-Identifier: Apache-2.0
// S8: a bare-double box on a CGSize setter, other inputs.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var v: CGSize = CGSize(width: 2, height: 3)
}

func probe_Foundation_KVC_s8_scalar_value_to_size_other(_ r: Recorder) {
    let o = Holder()
    var scalar = -6.25 as Double
    let boxed = NSValue(bytes: &scalar, objCType: "d")
    o.setValue(boxed, forKey: "v")
    r.record("width", Double(o.v.width))
    // The box holds no second component, so only whether the other one kept
    // its old value is recorded; bytes past the box may not be stable.
    r.record("height_kept", o.v.height == 3)
}
