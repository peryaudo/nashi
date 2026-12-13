// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_groupingSeparator_set_percent_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.groupingSeparator = "."
    f.decimalSeparator = ","
    r.record("string", f.string(from: 123.456))
    r.record("parsed", f.number(from: "1.500%")?.doubleValue)
}
