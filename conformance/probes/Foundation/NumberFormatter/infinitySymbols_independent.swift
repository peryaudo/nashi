// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_infinitySymbols_independent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveInfinitySymbol = "inf"
    r.record("negativeSymbol", f.negativeInfinitySymbol)
    r.record("negative", f.string(from: NSNumber(value: -Double.infinity)))
}
