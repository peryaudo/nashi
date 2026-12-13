// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalNumber_large_fraction_decimal_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 6
    r.record("text", f.string(from: NSDecimalNumber(string: "12345678901234567.123456")))
}
