// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_usesGroupingSeparator_false_parse_decimal(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.usesGroupingSeparator = false
    r.record("string", f.string(from: 1234567.5))
    r.record("grouped", f.number(from: "1,234,567.5")?.doubleValue)
    r.record("plain", f.number(from: "1234567.5")?.doubleValue)
}
