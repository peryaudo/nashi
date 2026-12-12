// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_integerDigits_beyond_int32(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    let big = Int(Int32.max) + 1
    f.maximumIntegerDigits = big
    r.record("max", f.maximumIntegerDigits == big ? "kept" : "\(f.maximumIntegerDigits)")
    r.record("text", f.string(from: NSNumber(value: 1234)))
    f.minimumIntegerDigits = 3
    r.record("min", f.minimumIntegerDigits)
    r.record("textMin", f.string(from: NSNumber(value: 5)))
}
