// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForNil_set_get(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForNil = ["color": "red", "weight": 2]
    r.record("keys", f.textAttributesForNil?.keys.sorted())
    r.record("color", f.textAttributesForNil?["color"] as? String)
    r.record("weight", f.textAttributesForNil?["weight"] as? Int)
}
