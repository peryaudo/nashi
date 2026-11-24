// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForPositiveValues_set_get(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForPositiveValues = ["color": "red", "weight": 2]
    r.record("keys", f.textAttributesForPositiveValues?.keys.sorted())
    r.record("color", f.textAttributesForPositiveValues?["color"] as? String)
    r.record("weight", f.textAttributesForPositiveValues?["weight"] as? Int)
}
