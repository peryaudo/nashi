// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_per_mille_pattern(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positiveFormat = "#0\u{2030}"
    r.record("value", f.multiplier?.doubleValue)
    r.record("string", f.string(from: 0.025))
}
