// SPDX-License-Identifier: Apache-2.0
// G8: value(forKey:) of an Int property answers a number.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_g1_int(_ r: Recorder) {
    let v = Sc().value(forKey: "i")
    r.record("is_nil", v == nil)
    r.record("is_number", v is NSNumber)
    r.record("as_int", v as? Int)
    r.record("as_double", v as? Double)
}
