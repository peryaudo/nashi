// SPDX-License-Identifier: Apache-2.0
// T4: a number unwrapped into a Double property.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_s2_unwrap_double(_ r: Recorder) {
    let o = Sc()
    o.setValue(NSNumber(value: 4), forKey: "d")
    r.record("from_int", o.d)
    o.setValue(NSNumber(value: 2.25), forKey: "d")
    r.record("from_double", o.d)
}
