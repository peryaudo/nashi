// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_generatesDecimalNumbers_false_precision(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.generatesDecimalNumbers = false
    let number = f.number(from: "12345678901234567890.123456789")
    r.record("isDecimalNumber", number is NSDecimalNumber)
    r.record("doubleValue", number?.doubleValue)
}
