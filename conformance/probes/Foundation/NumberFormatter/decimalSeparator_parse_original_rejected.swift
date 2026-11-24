// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalSeparator_parse_original_rejected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.decimalSeparator = ";"
    r.record("custom", f.number(from: "2;5")?.doubleValue)
    r.record("original", f.number(from: "2.5")?.doubleValue)
}
