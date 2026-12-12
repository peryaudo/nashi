// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_nonfinite(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    for (i, v) in [Double.nan, Double.infinity, -Double.infinity].enumerated() {
        f.multiplier = NSNumber(value: v)
        r.record("stored\(i)", f.multiplier.map { $0.doubleValue.isNaN ? "nan" : ($0.doubleValue.isInfinite ? "inf" : "finite") })
        r.record("text\(i)", f.string(from: NSNumber(value: 5)))
    }
}
