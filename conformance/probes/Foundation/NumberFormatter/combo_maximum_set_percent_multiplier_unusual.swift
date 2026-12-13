// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_maximum_set_percent_multiplier_unusual(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.multiplier = 10
    f.maximum = 8
    r.record("string", f.string(from: 0.5))
    r.record("inside", f.number(from: "70%")?.doubleValue)
    r.record("outside", f.number(from: "90%")?.doubleValue)
}
