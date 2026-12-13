// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_locale_arabic_digits_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "ar_EG@numbers=arab")
    f.numberStyle = .percent
    r.record("string", f.string(from: 0.375))
}
