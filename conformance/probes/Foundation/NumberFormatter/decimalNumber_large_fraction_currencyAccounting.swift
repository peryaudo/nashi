// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalNumber_large_fraction_currencyAccounting(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyAccounting
    f.maximumFractionDigits = 6
    let d = NSDecimalNumber(string: "12345678901234567.123456")
    r.record("text", f.string(from: d))
    r.record("negative", f.string(from: d.multiplying(by: NSDecimalNumber(value: -1))))
}
