// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_other_digits(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("arabicIndic", f.number(from: "\u{0661}\u{0662}\u{0663}")?.doubleValue)
    r.record("fullwidth", f.number(from: "\u{FF11}\u{FF12}")?.doubleValue)
}
