// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_generatesDecimalNumbers_percent_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.generatesDecimalNumbers = true
    let n = f.number(from: "-12.5%")
    r.record("isDecimal", n is NSDecimalNumber)
    r.record("text", n?.stringValue)
}
