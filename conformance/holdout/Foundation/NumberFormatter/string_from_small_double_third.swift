// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_small_double_third(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 20
    r.record("third", f.string(from: NSNumber(value: 1.0 / 3.0)))
    r.record("tiny", f.string(from: 2.5e-12))
}
