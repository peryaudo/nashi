// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_nonfinite_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.multiplier = NSNumber(value: Double.infinity)
    r.record("kind0", f.multiplier.map { $0.doubleValue.isInfinite ? "inf" : "other" })
    f.multiplier = NSNumber(value: Double.nan)
    r.record("kind1", f.multiplier.map { $0.doubleValue.isNaN ? "nan" : "other" })
}
