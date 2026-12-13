// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_currencyCode_set_then_style_changed(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.currencyCode = "SEK"
    f.numberStyle = .currencyPlural
    r.record("plural", f.string(from: 2))
    f.numberStyle = .currencyAccounting
    r.record("accounting", f.string(from: -3.5))
}
