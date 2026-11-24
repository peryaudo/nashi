// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingMode_halfEven_fraction_digits(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 2
    f.roundingMode = .halfEven
    r.record("strings", [0.125, 0.375, -0.625, 1.2345, 1.005].map { f.string(from: NSNumber(value: $0)) })
}
