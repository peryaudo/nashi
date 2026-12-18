// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalNumber_long_fraction_percent_max6(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.maximumFractionDigits = 6
    r.record("text", f.string(from: NSDecimalNumber(string: "0.1234567890123456789012345")))
}
