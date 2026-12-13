// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_infinite_int64(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.multiplier = NSNumber(value: Double.infinity)
    for (i, v) in [Int64(7), -7, 0, Int64.max].enumerated() {
        r.record("text\(i)", f.string(from: NSNumber(value: v)))
    }
}
