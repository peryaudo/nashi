// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_copy_changed_after_copy_symbols(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .currency
    f.currencySymbol = "E"
    let copy = f.copy() as? NumberFormatter
    f.currencySymbol = "F"
    f.locale = Locale(identifier: "en_US")
    r.record("original", f.string(from: 1.5))
    r.record("copy", copy?.string(from: 1.5))
}
