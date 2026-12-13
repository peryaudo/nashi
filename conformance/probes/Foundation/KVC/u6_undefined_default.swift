// SPDX-License-Identifier: Apache-2.0
// U6: an undefined key without an override ends the process.
import Foundation
import ProbeKit

private final class Bt: NSObject {
    @objc var s: String = "x"
    @objc var o: String? = nil
    @objc var i: Int = 1
}

func probe_Foundation_KVC_u6_undefined_default(_ r: Recorder) {
    let o = Bt()
    r.record("before", o.s)
    r.record("value", o.value(forKey: "nope") == nil)
}
