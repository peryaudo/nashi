// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForNotANumber_set_get_other(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.textAttributesForNotANumber = ["style": "bold"]
    r.record("keys", f.textAttributesForNotANumber?.keys.sorted())
    r.record("style", f.textAttributesForNotANumber?["style"] as? String)
    f.numberStyle = .decimal
    r.record("countAfterStyleChange", f.textAttributesForNotANumber?.count)
}
