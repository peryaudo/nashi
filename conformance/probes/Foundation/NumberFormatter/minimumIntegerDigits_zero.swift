// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimumIntegerDigits_zero(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimumIntegerDigits = 0
    r.record("readBack", f.minimumIntegerDigits)
    r.record("strings", [0.5, 0.0, -0.25].map { f.string(from: NSNumber(value: $0)) })
}
