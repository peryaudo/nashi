// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumFractionDigits_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.maximumFractionDigits = 0
    r.record("minimum", f.minimumFractionDigits)
    r.record("strings", [12.5, 13.5, 0.49].map { f.string(from: NSNumber(value: $0)) })
}
