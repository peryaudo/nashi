// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForPositiveInfinity_set_get(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForPositiveInfinity = ["color": "red", "weight": 2]
    r.record("keys", f.textAttributesForPositiveInfinity?.keys.sorted())
    r.record("color", f.textAttributesForPositiveInfinity?["color"] as? String)
    r.record("weight", f.textAttributesForPositiveInfinity?["weight"] as? Int)
}
