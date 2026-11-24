// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_currencyPlural_singular(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currencyPlural
    r.record("one", f.string(from: 1))
    r.record("two", f.string(from: 2))
    r.record("fraction", f.string(from: 1.5))
}
