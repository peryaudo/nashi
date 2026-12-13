// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_infinite_double(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.multiplier = NSNumber(value: Double.infinity)
    for (i, v) in [2.5, -2.5, 0.0, 1e300].enumerated() {
        r.record("text\(i)", f.string(from: NSNumber(value: v)))
    }
}
