// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_isLenient_false_same_inputs_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.isLenient = false
    r.record("withoutSymbol", f.number(from: "25")?.doubleValue)
    r.record("spaced", f.number(from: "25 %")?.doubleValue)
    r.record("leadingSymbol", f.number(from: "%25")?.doubleValue)
}
