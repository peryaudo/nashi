// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumFractionDigits_below_minimum_three(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimumFractionDigits = 3
    f.maximumFractionDigits = 1
    r.record("minimum", f.minimumFractionDigits)
    r.record("maximum", f.maximumFractionDigits)
    r.record("string", f.string(from: 8.0625))
}
