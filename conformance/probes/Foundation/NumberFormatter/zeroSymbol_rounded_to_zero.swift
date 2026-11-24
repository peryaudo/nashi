// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_zeroSymbol_rounded_to_zero(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 2
    f.zeroSymbol = "zero"
    r.record("small", f.string(from: 0.0001))
    r.record("negativeZero", f.string(from: NSNumber(value: -0.0)))
    r.record("integerZero", f.string(from: NSNumber(value: 0)))
}
