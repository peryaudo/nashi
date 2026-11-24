// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencyCode_plural_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyPlural
    f.currencyCode = "EUR"
    r.record("strings", [1.0, 2.5].map { f.string(from: NSNumber(value: $0)) })
}
