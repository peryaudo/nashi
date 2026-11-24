// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_allowsFloats_false_parses_exponent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.allowsFloats = false
    r.record("fraction", f.number(from: "0.25")?.doubleValue)
    r.record("exponent", f.number(from: "1E2")?.doubleValue)
    r.record("grouped", f.number(from: "1,000")?.doubleValue)
}
