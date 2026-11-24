// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributes_survive_style_change(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.textAttributesForNegativeValues = ["color": "red"]
    f.textAttributesForZero = ["color": "gray"]
    f.numberStyle = .decimal
    r.record("negativeCount", f.textAttributesForNegativeValues?.count)
    r.record("zeroColor", f.textAttributesForZero?["color"] as? String)
}
