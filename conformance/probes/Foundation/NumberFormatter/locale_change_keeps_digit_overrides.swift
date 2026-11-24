// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_locale_change_keeps_digit_overrides(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 1
    f.locale = Locale(identifier: "fr_FR")
    r.record("maximumFractionDigits", f.maximumFractionDigits)
    r.record("string", f.string(from: 2.3456))
}
