// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_generatesDecimalNumbers_true_parses_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.generatesDecimalNumbers = true
    let number = f.number(from: "33%")
    r.record("isDecimalNumber", number is NSDecimalNumber)
    r.record("text", number?.stringValue)
}
