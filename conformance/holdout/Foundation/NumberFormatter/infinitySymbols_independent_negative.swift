// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_infinitySymbols_independent_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativeInfinitySymbol = "minus inf"
    r.record("positiveSymbol", f.positiveInfinitySymbol)
    r.record("positive", f.string(from: NSNumber(value: Double.infinity)))
}
