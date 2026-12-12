// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_nonfinite_parse(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.multiplier = NSNumber(value: Double.infinity)
    r.record("parsed", f.number(from: "5")?.doubleValue)
    f.multiplier = NSNumber(value: Double.nan)
    r.record("parsedNaN", f.number(from: "5")?.doubleValue)
}
