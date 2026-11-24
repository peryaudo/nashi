// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_perMillSymbol_custom_round_trip(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "#0\u{2030}"
    f.perMillSymbol = "pm"
    let text = f.string(from: 0.025)
    r.record("string", text)
    r.record("number", text.flatMap { f.number(from: $0) }?.doubleValue)
}
