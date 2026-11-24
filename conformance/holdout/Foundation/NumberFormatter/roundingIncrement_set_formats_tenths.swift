// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingIncrement_set_formats_tenths(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 1
    f.roundingIncrement = 0.2
    r.record("readBack", f.roundingIncrement?.doubleValue)
    r.record("strings", [0.29, 0.31, 5.5, -0.11].map { f.string(from: NSNumber(value: $0)) })
}
