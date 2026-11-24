// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingMode_halfEven_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 0
    f.roundingMode = .halfEven
    r.record("strings", [-0.5, -1.5, -2.5, -2.1, -2.9].map { f.string(from: NSNumber(value: $0)) })
}
