// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencyCode_lowercase(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.currencyCode = "gbp"
    r.record("readBack", f.currencyCode)
    r.record("string", f.string(from: 12.5))
}
