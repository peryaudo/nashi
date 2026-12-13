// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_locale_thai_digits_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "th_TH@numbers=thai")
    f.numberStyle = .decimal
    r.record("thai", f.number(from: "\u{0E52}\u{0E53},\u{0E54}\u{0E55}\u{0E56}")?.doubleValue)
    r.record("ascii", f.number(from: "23,456")?.doubleValue)
}
