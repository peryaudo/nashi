// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingIncrement_integer_five(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.roundingIncrement = 5
    r.record("strings", [12, 13, 17.5, -2.4].map { f.string(from: NSNumber(value: $0)) })
}
