// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_currencyCode_bhd_fr_FR_digits(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .currencyISOCode
    f.currencyCode = "BHD"
    r.record("max", f.maximumFractionDigits)
    r.record("min", f.minimumFractionDigits)
    r.record("string", f.string(from: 3.5))
}
