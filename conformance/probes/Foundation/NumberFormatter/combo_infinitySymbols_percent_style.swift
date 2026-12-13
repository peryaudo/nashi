// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_infinitySymbols_percent_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.positiveInfinitySymbol = "+big"
    f.negativeInfinitySymbol = "-big"
    r.record("strings", [Double.infinity, -Double.infinity].map { f.string(from: NSNumber(value: $0)) })
}
