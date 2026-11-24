// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_scientific_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .scientific
    r.record("upper", f.number(from: "1.5E3")?.doubleValue)
    r.record("negativeExponent", f.number(from: "2.5E-2")?.doubleValue)
    r.record("plain", f.number(from: "42")?.doubleValue)
}
