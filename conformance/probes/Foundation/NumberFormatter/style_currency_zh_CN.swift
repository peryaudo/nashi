// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_currency_zh_CN(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "zh_CN")
    f.numberStyle = .currency
    r.record("string", f.string(from: 1234.5678))
}
