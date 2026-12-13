// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_multiplier_int64_min_negative_one(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.multiplier = -1
    for (i, floats) in [true, false].enumerated() {
        f.allowsFloats = floats
        let n = f.number(from: "-9223372036854775808")
        r.record("text\(i)", n?.stringValue)
        r.record("double\(i)", n?.doubleValue)
    }
}
