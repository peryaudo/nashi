// SPDX-License-Identifier: Apache-2.0
// D3: dictionaryWithValues(forKeys:) holds a number for an Int property.
import Foundation
import ProbeKit

private final class Bt: NSObject {
    @objc var i: Int = -6
    @objc var s: String = "k"
}

func probe_Foundation_KVC_d3_dictionary_values_int(_ r: Recorder) {
    let d = Bt().dictionaryWithValues(forKeys: ["i"])
    r.record("i", d["i"] as? Int)
    r.record("keys", d.keys.sorted())
}
