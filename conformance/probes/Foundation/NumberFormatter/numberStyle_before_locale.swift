// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_numberStyle_before_locale(_ r: Recorder) {
    let f = NumberFormatter()
    f.numberStyle = .currency
    f.locale = Locale(identifier: "ja_JP")
    r.record("string", f.string(from: 1234.5))
    r.record("maximumFractionDigits", f.maximumFractionDigits)
}
