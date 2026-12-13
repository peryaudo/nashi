// SPDX-License-Identifier: Apache-2.0
// G8: value(forKey:) of a Bool property that is false.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_g3_bool_other(_ r: Recorder) {
    let o = Sc()
    o.b = false
    let v = o.value(forKey: "b")
    r.record("bool_value", (v as? NSNumber)?.boolValue)
    r.record("int_value", (v as? NSNumber)?.intValue)
}
