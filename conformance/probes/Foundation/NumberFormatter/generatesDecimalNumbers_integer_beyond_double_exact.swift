// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_generatesDecimalNumbers_integer_beyond_double_exact(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.generatesDecimalNumbers = true
    let n = f.number(from: "9007199254740993")
    r.record("isDecimal", n is NSDecimalNumber)
    r.record("text", n?.stringValue)
    r.record("matches", n?.stringValue == "9007199254740993")
}
