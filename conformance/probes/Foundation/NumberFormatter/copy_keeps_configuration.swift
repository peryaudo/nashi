// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_copy_keeps_configuration(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.maximumFractionDigits = 3
    f.positivePrefix = "<"
    let copy = f.copy() as? NumberFormatter
    r.record("isNumberFormatter", copy != nil)
    r.record("maximumFractionDigits", copy?.maximumFractionDigits)
    r.record("string", copy?.string(from: 1234.5678))
}
