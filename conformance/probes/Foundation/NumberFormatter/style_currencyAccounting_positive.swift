// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_currencyAccounting_positive(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyAccounting
    r.record("string", f.string(from: 1234.5678))
    r.record("zero", f.string(from: 0))
}
