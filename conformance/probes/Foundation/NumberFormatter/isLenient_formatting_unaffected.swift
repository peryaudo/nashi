// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_isLenient_formatting_unaffected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    let before = f.string(from: 1234.5)
    f.isLenient = true
    r.record("same", f.string(from: 1234.5) == before)
}
