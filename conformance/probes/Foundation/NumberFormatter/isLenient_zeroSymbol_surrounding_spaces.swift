// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_isLenient_zeroSymbol_surrounding_spaces(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.isLenient = true
    f.zeroSymbol = "zero"
    r.record("spaced", f.number(from: " zero ")?.doubleValue)
    r.record("plain", f.number(from: "zero")?.doubleValue)
}
