// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_nonfinite_text(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("nan", f.number(from: "NaN")?.doubleValue)
    r.record("positiveInfinity", f.number(from: "+\u{221E}")?.doubleValue)
    r.record("bareInfinity", f.number(from: "\u{221E}")?.doubleValue)
    r.record("negativeInfinity", f.number(from: "-\u{221E}")?.doubleValue)
}
