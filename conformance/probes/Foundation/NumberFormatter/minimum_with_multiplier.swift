// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimum_with_multiplier(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.minimum = 0.5
    r.record("half", f.number(from: "50%")?.doubleValue)
    r.record("tenth", f.number(from: "10%")?.doubleValue)
    r.record("sixty", f.number(from: "60%")?.doubleValue)
}
