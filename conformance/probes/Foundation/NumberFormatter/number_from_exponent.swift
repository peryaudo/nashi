// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_exponent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("upper", f.number(from: "1E3")?.doubleValue)
    r.record("lower", f.number(from: "1e3")?.doubleValue)
    r.record("fraction", f.number(from: "1.5E2")?.doubleValue)
}
