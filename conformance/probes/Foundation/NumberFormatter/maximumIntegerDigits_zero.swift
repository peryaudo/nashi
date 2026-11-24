// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumIntegerDigits_zero(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumIntegerDigits = 0
    r.record("readBack", f.maximumIntegerDigits)
    r.record("minimum", f.minimumIntegerDigits)
    r.record("strings", [12.5, 7.0, 0.25].map { f.string(from: NSNumber(value: $0)) })
}
