// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_repeated_calls(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    let first = f.string(from: 1234.5)
    f.maximumFractionDigits = 0
    let second = f.string(from: 1234.5)
    f.maximumFractionDigits = 3
    let third = f.string(from: 1234.5)
    r.record("strings", [first, second, third])
}
