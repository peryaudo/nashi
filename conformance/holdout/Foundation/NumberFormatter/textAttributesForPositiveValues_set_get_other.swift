// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForPositiveValues_set_get_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.textAttributesForPositiveValues = ["style": "bold"]
    r.record("keys", f.textAttributesForPositiveValues?.keys.sorted())
    r.record("style", f.textAttributesForPositiveValues?["style"] as? String)
    f.numberStyle = .decimal
    r.record("countAfterStyleChange", f.textAttributesForPositiveValues?.count)
}
