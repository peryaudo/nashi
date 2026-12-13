// SPDX-License-Identifier: Apache-2.0
// G8: value(forKey:) of a Double property.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_g2_double(_ r: Recorder) {
    let v = Sc().value(forKey: "d")
    r.record("is_number", v is NSNumber)
    r.record("as_double", v as? Double)
}
