// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForNegativeInfinity_set_get_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.textAttributesForNegativeInfinity = ["style": "bold"]
    r.record("keys", f.textAttributesForNegativeInfinity?.keys.sorted())
    r.record("style", f.textAttributesForNegativeInfinity?["style"] as? String)
    f.numberStyle = .decimal
    r.record("countAfterStyleChange", f.textAttributesForNegativeInfinity?.count)
}
