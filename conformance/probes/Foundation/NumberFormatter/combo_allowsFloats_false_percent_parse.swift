// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_allowsFloats_false_percent_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.allowsFloats = false
    r.record("whole", f.number(from: "5%")?.doubleValue)
    r.record("fraction", f.number(from: "2.5%")?.doubleValue)
    r.record("exponent", f.number(from: "3E1%")?.doubleValue)
    r.record("grouped", f.number(from: "2,000%")?.doubleValue)
}
