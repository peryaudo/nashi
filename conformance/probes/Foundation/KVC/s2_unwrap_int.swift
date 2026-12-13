// SPDX-License-Identifier: Apache-2.0
// T4: values unwrapped into an Int property.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_s2_unwrap_int(_ r: Recorder) {
    let o = Sc()
    o.setValue(NSNumber(value: 3), forKey: "i")
    r.record("from_int", o.i)
    o.setValue(NSNumber(value: 3.9), forKey: "i")
    r.record("from_double", o.i)
    o.setValue(NSNumber(value: true), forKey: "i")
    r.record("from_bool", o.i)
}
