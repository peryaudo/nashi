// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForNotANumber_set_get(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForNotANumber = ["color": "red", "weight": 2]
    r.record("keys", f.textAttributesForNotANumber?.keys.sorted())
    r.record("color", f.textAttributesForNotANumber?["color"] as? String)
    r.record("weight", f.textAttributesForNotANumber?["weight"] as? Int)
}
