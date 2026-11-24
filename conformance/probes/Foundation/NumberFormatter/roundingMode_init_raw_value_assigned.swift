// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingMode_init_raw_value_assigned(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 0
    if let mode = NumberFormatter.RoundingMode(rawValue: NumberFormatter.RoundingMode.up.rawValue) {
        f.roundingMode = mode
    }
    r.record("string", f.string(from: 4.1))
}
