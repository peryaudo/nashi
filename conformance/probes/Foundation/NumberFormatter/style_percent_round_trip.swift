// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_style_percent_round_trip(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    let text = f.string(from: 0.123)
    r.record("string", text)
    r.record("number", text.flatMap { f.number(from: $0) }?.doubleValue)
}
