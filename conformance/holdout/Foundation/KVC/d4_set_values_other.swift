// SPDX-License-Identifier: Apache-2.0
// D2: setValuesForKeys with numbers and an empty dictionary.
import Foundation
import ProbeKit

private final class Bt: NSObject {
    @objc var s: String = "x"
    @objc var o: String? = nil
    @objc var i: Int = 1
}

func probe_Foundation_KVC_d4_set_values_other(_ r: Recorder) {
    let o = Bt()
    o.setValuesForKeys([:])
    r.record("i_unchanged", o.i)
    o.setValuesForKeys(["i": 9, "s": "q"])
    r.record("i", o.i)
    r.record("s", o.s)
}
