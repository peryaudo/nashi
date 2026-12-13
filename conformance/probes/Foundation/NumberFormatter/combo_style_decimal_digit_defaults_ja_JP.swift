// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_decimal_digit_defaults_ja_JP(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "ja_JP")
    f.numberStyle = .currency
    r.record("digits", [f.minimumIntegerDigits, f.maximumIntegerDigits, f.minimumFractionDigits, f.maximumFractionDigits])
    r.record("grouping", [f.usesGroupingSeparator, f.groupingSize])
}
