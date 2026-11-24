// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_negative_zero(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("string", f.string(from: NSNumber(value: -0.0)))
    r.record("roundsToZero", f.string(from: -0.0001))
}
