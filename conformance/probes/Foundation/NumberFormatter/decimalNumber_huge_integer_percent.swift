// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalNumber_huge_integer_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.maximumFractionDigits = 6
    r.record("text", f.string(from: NSDecimalNumber(string: "123456789012345678901234567890123456")))
}
