// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_currencyISOCode_en_GB(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_GB")
    f.numberStyle = .currencyISOCode
    r.record("strings", [1234.567, -1.5].map { f.string(from: NSNumber(value: $0)) })
}
