// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_exponent_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("negativeExponent", f.number(from: "5E-1")?.doubleValue)
    r.record("signedMantissa", f.number(from: "-2.5E1")?.doubleValue)
}
