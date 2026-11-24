// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_generatesDecimalNumbers_nonfinite(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.generatesDecimalNumbers = true
    let number = f.number(from: "NaN")
    r.record("isNil", number == nil)
    r.record("isDecimalNumber", number is NSDecimalNumber)
    r.record("text", number?.stringValue)
}
