// SPDX-License-Identifier: Apache-2.0
// T4: a string unwrapped into an Int property.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_s2_unwrap_string(_ r: Recorder) {
    let o = Sc()
    o.setValue("12" as NSString, forKey: "i")
    r.record("from_string", o.i)
}
