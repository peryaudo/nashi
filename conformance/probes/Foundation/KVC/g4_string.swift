// SPDX-License-Identifier: Apache-2.0
// G8: value(forKey:) of a String property.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_g4_string(_ r: Recorder) {
    let v = Sc().value(forKey: "s")
    r.record("as_string", v as? String)
    r.record("is_nsstring", v is NSString)
}
