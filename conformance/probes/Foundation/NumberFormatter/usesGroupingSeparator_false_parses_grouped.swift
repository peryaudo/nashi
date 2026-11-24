// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesGroupingSeparator_false_parses_grouped(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.usesGroupingSeparator = false
    r.record("grouped", f.number(from: "1,234")?.doubleValue)
    r.record("plain", f.number(from: "1234")?.doubleValue)
}
