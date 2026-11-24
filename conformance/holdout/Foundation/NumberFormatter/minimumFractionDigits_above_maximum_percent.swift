// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumFractionDigits_above_maximum_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.minimumFractionDigits = 2
    r.record("minimum", f.minimumFractionDigits)
    r.record("maximum", f.maximumFractionDigits)
    r.record("string", f.string(from: 0.12345))
}
