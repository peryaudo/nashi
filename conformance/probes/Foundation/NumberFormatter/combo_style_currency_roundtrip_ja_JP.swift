// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_style_currency_roundtrip_ja_JP(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "ja_JP")
    f.numberStyle = .currency
    let text = f.string(from: 4321)
    r.record("string", text)
    r.record("number", text.flatMap { f.number(from: $0) }?.doubleValue)
}
