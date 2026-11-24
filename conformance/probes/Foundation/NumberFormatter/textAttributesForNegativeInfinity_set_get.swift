// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForNegativeInfinity_set_get(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForNegativeInfinity = ["color": "red", "weight": 2]
    r.record("keys", f.textAttributesForNegativeInfinity?.keys.sorted())
    r.record("color", f.textAttributesForNegativeInfinity?["color"] as? String)
    r.record("weight", f.textAttributesForNegativeInfinity?["weight"] as? Int)
}
