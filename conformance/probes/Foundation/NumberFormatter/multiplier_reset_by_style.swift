// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_reset_by_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.multiplier = 1000
    f.numberStyle = .decimal
    r.record("readBack", f.multiplier?.doubleValue)
    r.record("string", f.string(from: 1.5))
}
