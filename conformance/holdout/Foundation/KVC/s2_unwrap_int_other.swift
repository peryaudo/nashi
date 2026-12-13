// SPDX-License-Identifier: Apache-2.0
// T4: unwrapping into Int, other inputs.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_s2_unwrap_int_other(_ r: Recorder) {
    let o = Sc()
    o.setValue(NSNumber(value: -7.5), forKey: "i")
    r.record("from_negative_double", o.i)
    o.setValue(NSNumber(value: 0), forKey: "i")
    r.record("from_zero", o.i)
}
