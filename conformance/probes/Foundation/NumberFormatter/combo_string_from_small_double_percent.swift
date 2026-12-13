// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_string_from_small_double_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.maximumFractionDigits = 15
    r.record("strings", [NSNumber(value: 0.1), NSNumber(value: 2.0 / 3.0), NSNumber(value: 1e-9)].map { f.string(from: $0) })
}
