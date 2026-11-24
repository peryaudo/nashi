// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimum_with_multiplier_fifth(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.minimum = 0.2
    r.record("equal", f.number(from: "20%")?.doubleValue)
    r.record("below", f.number(from: "19%")?.doubleValue)
    r.record("above", f.number(from: "21%")?.doubleValue)
}
