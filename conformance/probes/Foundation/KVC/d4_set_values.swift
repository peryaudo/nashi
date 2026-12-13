// SPDX-License-Identifier: Apache-2.0
// D2: setValuesForKeys sets each pair.
import Foundation
import ProbeKit

private final class Bt: NSObject {
    @objc var s: String = "x"
    @objc var o: String? = nil
    @objc var i: Int = 1
}

func probe_Foundation_KVC_d4_set_values(_ r: Recorder) {
    let o = Bt()
    o.o = "was"
    o.setValuesForKeys(["s": "v", "o": NSNull()])
    r.record("s", o.s)
    r.record("o_is_nil", o.o == nil)
}
