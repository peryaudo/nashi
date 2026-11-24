// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumFractionDigits_zero(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 0
    r.record("readBack", f.maximumFractionDigits)
    r.record("strings", [0.5, 1.5, 2.5, -0.5, 1234.49].map { f.string(from: NSNumber(value: $0)) })
}
