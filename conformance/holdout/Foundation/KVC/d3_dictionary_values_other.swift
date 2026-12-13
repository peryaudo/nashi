// SPDX-License-Identifier: Apache-2.0
// D1: dictionaryWithValues(forKeys:) with numbers.
import Foundation
import ProbeKit

private final class Bt: NSObject {
    @objc var s: String = "x"
    @objc var o: String? = nil
    @objc var i: Int = 1
}

func probe_Foundation_KVC_d3_dictionary_values_other(_ r: Recorder) {
    let o = Bt()
    o.i = 42
    let d = o.dictionaryWithValues(forKeys: ["i", "s"])
    r.record("i", d["i"] as? Int)
    r.record("keys", d.keys.sorted())
}
