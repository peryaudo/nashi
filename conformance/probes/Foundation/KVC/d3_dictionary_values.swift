// SPDX-License-Identifier: Apache-2.0
// D1: dictionaryWithValues(forKeys:) with a nil value.
import Foundation
import ProbeKit

private final class Bt: NSObject {
    @objc var s: String = "x"
    @objc var o: String? = nil
    @objc var i: Int = 1
}

func probe_Foundation_KVC_d3_dictionary_values(_ r: Recorder) {
    let d = Bt().dictionaryWithValues(forKeys: ["s", "o"])
    r.record("count", d.count)
    r.record("s", d["s"] as? String)
    r.record("o_is_null", d["o"] is NSNull)
}
