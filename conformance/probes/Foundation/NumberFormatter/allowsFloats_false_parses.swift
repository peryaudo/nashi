// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_allowsFloats_false_parses(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.allowsFloats = false
    r.record("readBack", f.allowsFloats)
    r.record("fraction", f.number(from: "1.5")?.doubleValue)
    r.record("integer", f.number(from: "15")?.doubleValue)
    r.record("zeroFraction", f.number(from: "15.0")?.doubleValue)
}
