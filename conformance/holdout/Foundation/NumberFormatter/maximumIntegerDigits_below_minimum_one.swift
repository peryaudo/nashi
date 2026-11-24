// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumIntegerDigits_below_minimum_one(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.minimumIntegerDigits = 3
    f.maximumIntegerDigits = 1
    r.record("minimum", f.minimumIntegerDigits)
    r.record("maximum", f.maximumIntegerDigits)
    r.record("string", f.string(from: 86))
}
