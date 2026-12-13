// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_isLenient_zeroSymbol_spacing(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.isLenient = true
    f.zeroSymbol = "no - value"
    r.record("tight", f.number(from: "no- value")?.doubleValue)
    r.record("exact", f.number(from: "no - value")?.doubleValue)
    r.record("none", f.number(from: "no-value")?.doubleValue)
}
