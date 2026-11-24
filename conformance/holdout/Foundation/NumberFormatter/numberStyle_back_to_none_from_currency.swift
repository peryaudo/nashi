// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_numberStyle_back_to_none_from_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.numberStyle = .none
    r.record("string", f.string(from: 98765.4321))
    r.record("usesGroupingSeparator", f.usesGroupingSeparator)
    r.record("maximumFractionDigits", f.maximumFractionDigits)
}
