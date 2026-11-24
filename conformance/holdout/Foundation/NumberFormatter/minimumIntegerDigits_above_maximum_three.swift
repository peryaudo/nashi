// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumIntegerDigits_above_maximum_three(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.maximumIntegerDigits = 1
    f.minimumIntegerDigits = 3
    r.record("minimum", f.minimumIntegerDigits)
    r.record("maximum", f.maximumIntegerDigits)
    r.record("string", f.string(from: 67))
}
