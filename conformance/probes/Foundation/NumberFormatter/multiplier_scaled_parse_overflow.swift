// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_scaled_parse_overflow(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.multiplier = NSNumber(value: 1e-300)
    r.record("parsed", f.number(from: "1000000000")?.doubleValue)
    r.record("small", f.number(from: "1")?.doubleValue)
}
