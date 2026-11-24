// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumIntegerDigits_below_minimum(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.minimumIntegerDigits = 4
    f.maximumIntegerDigits = 2
    r.record("minimum", f.minimumIntegerDigits)
    r.record("maximum", f.maximumIntegerDigits)
    r.record("string", f.string(from: 5))
}
