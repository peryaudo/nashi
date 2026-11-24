// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencyCode_before_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.currencyCode = "GBP"
    f.numberStyle = .currency
    r.record("readBack", f.currencyCode)
    r.record("string", f.string(from: 12.5))
}
