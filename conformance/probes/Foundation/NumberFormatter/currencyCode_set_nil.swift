// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencyCode_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyISOCode
    f.currencyCode = "EUR"
    f.currencyCode = nil
    r.record("readBack", f.currencyCode)
    r.record("string", f.string(from: 1234.5))
}
