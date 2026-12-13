// SPDX-License-Identifier: Apache-2.0
// T5: a nil for an Int property with no override; the call is last and ends the process.
import Foundation
import ProbeKit

private final class Sc: NSObject {
    @objc var i: Int = 7
    @objc var d: Double = 1.5
    @objc var b: Bool = true
    @objc var s: String = "x"
    @objc var o: String? = nil
}

func probe_Foundation_KVC_s4_nil_default(_ r: Recorder) {
    let o = Sc()
    r.record("before", o.i)
    o.setValue(nil, forKey: "i")
    r.record("after", o.i)
}
