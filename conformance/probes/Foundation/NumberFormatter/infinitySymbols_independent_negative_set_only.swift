// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_infinitySymbols_independent_negative_set_only(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativeInfinitySymbol = "NEGINF"
    r.record("pos", f.positiveInfinitySymbol)
    r.record("neg", f.negativeInfinitySymbol)
    r.record("textPos", f.string(from: NSNumber(value: Double.infinity)))
    r.record("textNeg", f.string(from: NSNumber(value: -Double.infinity)))
}
