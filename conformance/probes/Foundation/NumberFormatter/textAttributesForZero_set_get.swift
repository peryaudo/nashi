// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForZero_set_get(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForZero = ["color": "red", "weight": 2]
    r.record("keys", f.textAttributesForZero?.keys.sorted())
    r.record("color", f.textAttributesForZero?["color"] as? String)
    r.record("weight", f.textAttributesForZero?["weight"] as? Int)
}
