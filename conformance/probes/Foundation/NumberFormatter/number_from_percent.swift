// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    r.record("withSymbol", f.number(from: "25%")?.doubleValue)
    r.record("withoutSymbol", f.number(from: "25")?.doubleValue)
}
