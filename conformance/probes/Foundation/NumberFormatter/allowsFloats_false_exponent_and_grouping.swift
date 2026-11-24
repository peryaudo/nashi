// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_allowsFloats_false_exponent_and_grouping(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.allowsFloats = false
    r.record("exponent", f.number(from: "2E1")?.doubleValue)
    r.record("negativeExponent", f.number(from: "2E-1")?.doubleValue)
    r.record("grouped", f.number(from: "2,000")?.doubleValue)
}
