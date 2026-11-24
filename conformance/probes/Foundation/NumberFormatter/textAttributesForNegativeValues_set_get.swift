// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForNegativeValues_set_get(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForNegativeValues = ["color": "red", "weight": 2]
    r.record("keys", f.textAttributesForNegativeValues?.keys.sorted())
    r.record("color", f.textAttributesForNegativeValues?["color"] as? String)
    r.record("weight", f.textAttributesForNegativeValues?["weight"] as? Int)
}
