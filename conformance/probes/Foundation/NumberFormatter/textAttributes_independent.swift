// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributes_independent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.textAttributesForNegativeValues = ["color": "red"]
    r.record("positiveIsNil", f.textAttributesForPositiveValues == nil)
    r.record("zeroIsNil", f.textAttributesForZero == nil)
    r.record("negativeCount", f.textAttributesForNegativeValues?.count)
}
