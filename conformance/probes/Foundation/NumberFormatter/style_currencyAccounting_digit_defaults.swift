// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_currencyAccounting_digit_defaults(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyAccounting
    r.record("minimumIntegerDigits", f.minimumIntegerDigits)
    r.record("maximumIntegerDigits", f.maximumIntegerDigits)
    r.record("minimumFractionDigits", f.minimumFractionDigits)
    r.record("maximumFractionDigits", f.maximumFractionDigits)
    r.record("usesGroupingSeparator", f.usesGroupingSeparator)
    r.record("groupingSize", f.groupingSize)
}
