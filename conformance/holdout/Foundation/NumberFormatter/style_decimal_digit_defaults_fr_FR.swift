// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_decimal_digit_defaults_fr_FR(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .decimal
    r.record("minimumIntegerDigits", f.minimumIntegerDigits)
    r.record("maximumIntegerDigits", f.maximumIntegerDigits)
    r.record("minimumFractionDigits", f.minimumFractionDigits)
    r.record("maximumFractionDigits", f.maximumFractionDigits)
    r.record("usesGroupingSeparator", f.usesGroupingSeparator)
    r.record("groupingSize", f.groupingSize)
}
