// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_negativeFormat_parse_brackets(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.negativeFormat = "[#,##0.###]"
    r.record("bracketed", f.number(from: "[250.5]")?.doubleValue)
    r.record("minus", f.number(from: "-250.5")?.doubleValue)
}
