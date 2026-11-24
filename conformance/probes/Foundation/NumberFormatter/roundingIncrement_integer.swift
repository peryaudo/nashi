// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingIncrement_integer(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.roundingIncrement = 50
    r.record("strings", [1234, 1275, 24, 25, -1226].map { f.string(from: NSNumber(value: $0)) })
}
