// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_textAttributes_nil_currency_style_change(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyISOCode
    f.textAttributesForNil = ["k": 1]
    f.textAttributesForZero = ["k": 2]
    f.textAttributesForNegativeValues = ["k": 3]
    f.numberStyle = .decimal
    r.record("nil", f.textAttributesForNil?["k"] as? Int)
    r.record("zero", f.textAttributesForZero?["k"] as? Int)
    r.record("negative", f.textAttributesForNegativeValues?["k"] as? Int)
}
