// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_one_on_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.multiplier = 1
    r.record("string", f.string(from: 25))
    r.record("number", f.number(from: "25%")?.doubleValue)
}
