// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingIncrement_set_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 2
    f.roundingIncrement = 0.05
    r.record("readBack", f.roundingIncrement?.doubleValue)
    r.record("strings", [1.02, 1.03, 1.07, -1.08, 1.125].map { f.string(from: NSNumber(value: $0)) })
}
