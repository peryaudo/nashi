// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_currencySymbol_iso_style_unaffected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyISOCode
    f.currencySymbol = "Fr."
    r.record("string", f.string(from: 12.5))
}
