// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_isLenient_percent_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .percent
    for lenient in [true, false] {
        f.isLenient = lenient
        r.record("lenient_\(lenient)", [f.number(from: "40")?.doubleValue, f.number(from: "40 %")?.doubleValue, f.number(from: "40\u{00A0}%")?.doubleValue])
    }
}
