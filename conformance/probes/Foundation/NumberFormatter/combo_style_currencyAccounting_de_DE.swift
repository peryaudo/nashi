// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_currencyAccounting_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .currencyAccounting
    r.record("strings", [-1234.567, 1234.567].map { f.string(from: NSNumber(value: $0)) })
}
