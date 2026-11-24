// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumFractionDigits_zero(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.minimumFractionDigits = 0
    r.record("readBack", f.minimumFractionDigits)
    r.record("strings", [5.0, 5.5, 5.25].map { f.string(from: NSNumber(value: $0)) })
}
