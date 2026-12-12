// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_fractionDigits_beyond_int32(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    let big = Int(Int32.max) + 1
    f.maximumFractionDigits = big
    r.record("max", f.maximumFractionDigits == big ? "kept" : "\(f.maximumFractionDigits)")
    r.record("text", f.string(from: NSNumber(value: 1.5)))
    f.minimumFractionDigits = 2
    r.record("min", f.minimumFractionDigits)
}
