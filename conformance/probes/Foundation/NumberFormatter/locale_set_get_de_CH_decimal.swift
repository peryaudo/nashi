// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_locale_set_get_de_CH_decimal(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_CH")
    f.numberStyle = .decimal
    r.record("id", f.locale?.identifier)
    r.record("decimal", f.decimalSeparator)
    r.record("grouping", f.groupingSeparator)
    r.record("text", f.string(from: NSNumber(value: 7654321.25)))
}
