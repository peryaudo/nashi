// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencyCode_empty(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyISOCode
    f.currencyCode = ""
    r.record("readBack", f.currencyCode)
    r.record("string", f.string(from: 1234.5))
}
