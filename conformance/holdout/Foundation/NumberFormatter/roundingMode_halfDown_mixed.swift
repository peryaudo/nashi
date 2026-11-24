// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingMode_halfDown_mixed(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 1
    f.roundingMode = .halfDown
    r.record("strings", [3.25, 4.75, -3.25, 7.01, -7.99].map { f.string(from: NSNumber(value: $0)) })
}
