// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_zeroSymbol_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.zeroSymbol = "free"
    r.record("zero", f.string(from: 0))
    r.record("cent", f.string(from: 0.01))
}
